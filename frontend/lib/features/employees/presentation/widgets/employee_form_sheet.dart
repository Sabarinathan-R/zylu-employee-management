import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/zylu_date_picker_field.dart';
import '../../../../core/widgets/zylu_dropdown_field.dart';
import '../../../../core/widgets/zylu_logo_loader.dart';
import '../../../../core/widgets/zylu_primary_button.dart';
import '../../../../core/widgets/zylu_text_field.dart';
import '../../domain/entities/employee.dart';

typedef EmployeeSubmitCallback =
    Future<Failure?> Function(EmployeeUpsertInput input);

typedef FetchNextCodeCallback = Future<String?> Function();

typedef CheckEmailAvailableCallback =
    Future<bool?> Function(String email, {int? ignoreId});

class EmployeeFormDialog extends StatefulWidget {
  const EmployeeFormDialog({
    super.key,
    this.initialEmployee,
    this.departments = const [],
    required this.onSubmit,
    this.onFetchNextCode,
    this.onCheckEmailAvailable,
  });

  final Employee? initialEmployee;
  final List<String> departments;
  final EmployeeSubmitCallback onSubmit;
  final FetchNextCodeCallback? onFetchNextCode;
  final CheckEmailAvailableCallback? onCheckEmailAvailable;

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();

  static const List<String> _defaultDepartments = [
    'AI Systems',
    'Design',
    'Engineering',
    'Mobile',
    'People Ops',
    'Platform',
    'Product',
    'QA',
  ];

  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _designationController;

  late final List<String> _departmentOptions;
  String? _selectedDepartment;
  late DateTime _joinedAt;
  late EmployeeStatus _status;
  bool _submitting = false;
  bool _fetchingCode = false;
  bool _checkingEmail = false;
  bool? _emailAvailable;
  String? _emailDuplicateError;
  String? _serverError;
  Timer? _emailDebounce;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get _isEdit => widget.initialEmployee != null;

  @override
  void initState() {
    super.initState();
    final emp = widget.initialEmployee;
    _codeController = TextEditingController(text: emp?.employeeCode ?? '');
    _nameController = TextEditingController(text: emp?.fullName ?? '');
    _emailController = TextEditingController(text: emp?.email ?? '');
    _designationController = TextEditingController(
      text: emp?.designation ?? '',
    );
    _departmentOptions = _buildDepartmentOptions(
      widget.departments,
      emp?.department,
    );
    _selectedDepartment = _resolveInitialDepartment(emp?.department);
    _joinedAt =
        emp?.joinedAt ?? DateTime.now().subtract(const Duration(days: 365 * 6));
    _status = emp?.status ?? EmployeeStatus.active;

    if (!_isEdit && widget.onFetchNextCode != null) {
      _loadNextEmployeeCode();
    }
  }

  List<String> _buildDepartmentOptions(
    List<String> provided,
    String? initialDepartment,
  ) {
    final deduped = <String, String>{};
    for (final candidate in [
      ...provided,
      ..._defaultDepartments,
      if (initialDepartment != null) initialDepartment,
    ]) {
      final trimmed = candidate.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      deduped.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
    }
    final list = deduped.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  String? _resolveInitialDepartment(String? initialDepartment) {
    if (initialDepartment == null || initialDepartment.trim().isEmpty) {
      return null;
    }
    final normalized = initialDepartment.trim().toLowerCase();
    for (final option in _departmentOptions) {
      if (option.toLowerCase() == normalized) {
        return option;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _emailDebounce?.cancel();
    _codeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _loadNextEmployeeCode() async {
    final fetcher = widget.onFetchNextCode;
    if (fetcher == null) {
      return;
    }

    setState(() => _fetchingCode = true);
    final nextCode = await fetcher();
    if (!mounted) {
      return;
    }

    setState(() {
      _fetchingCode = false;
      if (nextCode != null &&
          nextCode.isNotEmpty &&
          _codeController.text.trim().isEmpty) {
        _codeController.text = nextCode;
      } else if (nextCode != null && nextCode.isNotEmpty && !_isEdit) {
        _codeController.text = nextCode;
      }
    });
  }

  void _onEmailChanged(String rawValue) {
    _emailDebounce?.cancel();
    final trimmed = rawValue.trim().toLowerCase();

    if (_emailDuplicateError != null || _emailAvailable != null) {
      setState(() {
        _emailDuplicateError = null;
        _emailAvailable = null;
      });
    }

    if (widget.onCheckEmailAvailable == null ||
        !_emailPattern.hasMatch(trimmed)) {
      setState(() => _checkingEmail = false);
      return;
    }

    // Skip network check when editing and the email hasn't changed.
    if (_isEdit &&
        trimmed == widget.initialEmployee!.email.trim().toLowerCase()) {
      setState(() {
        _checkingEmail = false;
        _emailAvailable = true;
      });
      return;
    }

    setState(() => _checkingEmail = true);
    _emailDebounce = Timer(const Duration(milliseconds: 350), () async {
      final available = await widget.onCheckEmailAvailable!(
        trimmed,
        ignoreId: widget.initialEmployee?.id,
      );
      if (!mounted) {
        return;
      }
      // Guard against stale async responses if the user continued typing.
      if (_emailController.text.trim().toLowerCase() != trimmed) {
        return;
      }

      setState(() {
        _checkingEmail = false;
        _emailAvailable = available;
        _emailDuplicateError = available == false
            ? 'This email is already registered.'
            : null;
      });
    });
  }

  Future<void> _pickJoinDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joinedAt.isAfter(now) ? now : _joinedAt,
      firstDate: DateTime(1980),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _joinedAt = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_emailDuplicateError != null) {
      return;
    }

    // Perform a final synchronous availability check on submit if configured.
    final trimmedEmail = _emailController.text.trim().toLowerCase();
    if (widget.onCheckEmailAvailable != null &&
        _emailAvailable == null &&
        _emailPattern.hasMatch(trimmedEmail)) {
      setState(() => _checkingEmail = true);
      final available = await widget.onCheckEmailAvailable!(
        trimmedEmail,
        ignoreId: widget.initialEmployee?.id,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _checkingEmail = false;
        _emailAvailable = available;
        _emailDuplicateError = available == false
            ? 'This email is already registered.'
            : null;
      });
      if (available == false) {
        return;
      }
    }

    setState(() {
      _submitting = true;
      _serverError = null;
    });

    final failure = await widget.onSubmit(
      EmployeeUpsertInput(
        employeeCode: _codeController.text.trim(),
        fullName: _nameController.text.trim(),
        email: trimmedEmail,
        department: _selectedDepartment ?? '',
        designation: _designationController.text.trim(),
        joinedAt: _joinedAt,
        status: _status,
      ),
    );

    if (!mounted) {
      return;
    }

    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }

    String message = failure.message;
    String? emailErr;
    if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
      message = failure.fieldErrors.values.expand((e) => e).join('\n');
      final emailErrors = failure.fieldErrors['email'];
      if (emailErrors != null && emailErrors.isNotEmpty) {
        emailErr = emailErrors.first;
      }
    }

    setState(() {
      _submitting = false;
      _serverError = message;
      if (emailErr != null) {
        _emailDuplicateError = emailErr;
      }
    });
  }

  String? _requiredValidator(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    if (!_emailPattern.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    if (_emailDuplicateError != null) {
      return _emailDuplicateError;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final previewEmployee = Employee(
      id: 0,
      employeeCode: _codeController.text,
      fullName: _nameController.text,
      email: _emailController.text,
      department: _selectedDepartment ?? '',
      designation: _designationController.text,
      joinedAt: _joinedAt,
      status: _status,
    );

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompactScreen = screenWidth < 500;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompactScreen ? 14 : 40,
        vertical: 20,
      ),
      titlePadding: EdgeInsets.fromLTRB(
        isCompactScreen ? 18 : 24,
        20,
        isCompactScreen ? 18 : 24,
        10,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        isCompactScreen ? 18 : 24,
        10,
        isCompactScreen ? 18 : 24,
        14,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        isCompactScreen ? 14 : 24,
        4,
        isCompactScreen ? 14 : 24,
        16,
      ),
      title: Row(
        children: [
          Icon(
            _isEdit ? LucideIcons.pencil : LucideIcons.userPlus,
            size: 19,
            color: const Color(0xFFEF4444),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isEdit ? 'Edit Employee' : 'New Employee',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              ignoring: _submitting,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _submitting ? 0.35 : 1.0,
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_serverError != null) ...[
                          FormErrorBanner(message: _serverError!),
                          const SizedBox(height: 14),
                        ],
                        ZyluTextField(
                          controller: _codeController,
                          label: 'Employee Code',
                          hint: 'ZYL-1151',
                          prefixIcon: LucideIcons.hash,
                          suffix: EmployeeCodeSuffix(
                            isLoading: _fetchingCode,
                            canRefresh:
                                !_isEdit && widget.onFetchNextCode != null,
                            onRefresh: _loadNextEmployeeCode,
                          ),
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 14),
                        ZyluTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          hint: 'Priya Murthy',
                          prefixIcon: LucideIcons.userCheck,
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 14),
                        ZyluTextField(
                          controller: _emailController,
                          label: 'Work Email',
                          hint: 'priya.murthy@zylu.co',
                          prefixIcon: LucideIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: _onEmailChanged,
                          errorText: _emailDuplicateError,
                          suffix: EmailAvailabilitySuffix(
                            isChecking: _checkingEmail,
                            hasError: _emailDuplicateError != null,
                            isAvailable: _emailAvailable == true,
                          ),
                          validator: _emailValidator,
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final departmentField = ZyluDropdownField<String>(
                              label: 'Department',
                              value: _selectedDepartment,
                              hint: 'Select department',
                              prefixIcon: LucideIcons.building2,
                              items: _departmentOptions
                                  .map(
                                    (dept) => DropdownMenuItem<String>(
                                      value: dept,
                                      child: Text(
                                        dept,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => _selectedDepartment = value);
                              },
                              validator: _requiredValidator,
                            );

                            final designationField = ZyluTextField(
                              controller: _designationController,
                              label: 'Designation',
                              hint: 'Staff Engineer',
                              prefixIcon: LucideIcons.briefcase,
                              validator: _requiredValidator,
                            );

                            if (constraints.maxWidth < 360) {
                              return Column(
                                children: [
                                  departmentField,
                                  const SizedBox(height: 14),
                                  designationField,
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: departmentField),
                                const SizedBox(width: 12),
                                Expanded(child: designationField),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        ZyluDatePickerField(
                          label: 'Joining Date',
                          displayValue: DateFormat(
                            'yyyy-MM-dd',
                          ).format(_joinedAt),
                          helperBadge: previewEmployee.resolvedTenureLabel(),
                          onTap: _pickJoinDate,
                        ),
                        const SizedBox(height: 14),
                        ZyluDropdownField<EmployeeStatus>(
                          label: 'Employment Status',
                          value: _status,
                          items: const [
                            DropdownMenuItem(
                              value: EmployeeStatus.active,
                              child: Text('Active'),
                            ),
                            DropdownMenuItem(
                              value: EmployeeStatus.inactive,
                              child: Text('Inactive'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _status = value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        HighlightEligibilityBanner(
                          willHighlight: previewEmployee.isHighlighted(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_submitting)
              ZyluLogoLoader(
                size: 64,
                message: _isEdit ? 'Saving changes...' : 'Creating employee...',
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ZyluPrimaryButton(
          label: _isEdit ? 'Save Changes' : 'Create Employee',
          icon: _isEdit ? LucideIcons.circleCheck : LucideIcons.plus,
          isLoading: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: themeExt.crimsonSoftBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: themeExt.crimsonAccent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 16, color: themeExt.activeStatusFg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: themeExt.activeStatusFg, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class HighlightEligibilityBanner extends StatelessWidget {
  const HighlightEligibilityBanner({super.key, required this.willHighlight});

  final bool willHighlight;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: themeExt.pillBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: willHighlight
              ? themeExt.highlightBorder
              : themeExt.neutralCardBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            willHighlight ? LucideIcons.award : LucideIcons.info,
            size: 17,
            color: willHighlight
                ? themeExt.highlightBadgeFg
                : themeExt.textSecondary,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              willHighlight
                  ? 'Qualifies as High Experienced (highlighted)'
                  : 'Standard status',
              style: TextStyle(
                fontSize: 12,
                color: willHighlight
                    ? themeExt.highlightBadgeFg
                    : themeExt.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployeeCodeSuffix extends StatelessWidget {
  const EmployeeCodeSuffix({
    super.key,
    required this.isLoading,
    required this.canRefresh,
    required this.onRefresh,
  });

  final bool isLoading;
  final bool canRefresh;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(13),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (!canRefresh) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: 'Auto-generate next code',
      onPressed: onRefresh,
      icon: Icon(
        LucideIcons.refreshCw,
        size: 16,
        color: themeExt.textSecondary,
      ),
    );
  }
}

class EmailAvailabilitySuffix extends StatelessWidget {
  const EmailAvailabilitySuffix({
    super.key,
    required this.isChecking,
    required this.hasError,
    required this.isAvailable,
  });

  final bool isChecking;
  final bool hasError;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    if (isChecking) {
      return const Padding(
        padding: EdgeInsets.all(13),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (hasError) {
      return Icon(LucideIcons.info, size: 17, color: themeExt.crimsonAccent);
    }

    if (isAvailable) {
      return Icon(
        LucideIcons.circleCheck,
        size: 17,
        color: themeExt.highlightAccent,
      );
    }

    return const SizedBox.shrink();
  }
}
