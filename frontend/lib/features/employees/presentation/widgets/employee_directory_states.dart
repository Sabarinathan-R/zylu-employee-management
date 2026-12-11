import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/fade_in_item.dart';
import '../../../../core/widgets/zylu_logo_loader.dart';
import '../../../../core/widgets/zylu_primary_button.dart';
import '../../domain/entities/employee.dart';
import '../bloc/employee_list_state.dart';
import 'employee_card.dart';
import 'employee_list_row.dart';

class EmployeeDirectorySection extends StatelessWidget {
  const EmployeeDirectorySection({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onEditEmployee,
    required this.onToggleStatus,
    required this.onDeleteEmployee,
    this.allowListView = true,
  });

  final EmployeeListState state;
  final VoidCallback onRetry;
  final ValueChanged<Employee> onEditEmployee;
  final ValueChanged<Employee> onToggleStatus;
  final ValueChanged<Employee> onDeleteEmployee;
  final bool allowListView;

  @override
  Widget build(BuildContext context) {
    final Widget content;

    if (state.status == EmployeeListStatus.loading ||
        state.status == EmployeeListStatus.initial) {
      content = const EmployeeLoadingView(key: ValueKey('loading-view'));
    } else if (state.status == EmployeeListStatus.failure) {
      content = EmployeeErrorView(
        key: const ValueKey('error-view'),
        message: state.errorMessage ?? 'An unexpected error occurred.',
        onRetry: onRetry,
      );
    } else if (state.employees.isEmpty) {
      content = const EmployeeEmptyView(key: ValueKey('empty-view'));
    } else if (allowListView && state.viewMode == EmployeeViewMode.list) {
      content = EmployeeListView(
        key: ValueKey(
          'list-${state.section.name}-${state.filter.name}-${state.selectedDepartment ?? 'all'}',
        ),
        employees: state.employees,
        perPage: state.perPage,
        onEditEmployee: onEditEmployee,
        onToggleStatus: onToggleStatus,
        onDeleteEmployee: onDeleteEmployee,
      );
    } else {
      content = EmployeeGridView(
        key: ValueKey(
          'grid-${state.section.name}-${state.filter.name}-${state.selectedDepartment ?? 'all'}',
        ),
        employees: state.employees,
        perPage: state.perPage,
        onEditEmployee: onEditEmployee,
        onToggleStatus: onToggleStatus,
        onDeleteEmployee: onDeleteEmployee,
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: content,
    );
  }
}

class EmployeeLoadingView extends StatelessWidget {
  const EmployeeLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 72),
      child: Center(
        child: ZyluLogoLoader(
          size: 72,
          message: 'Loading employee directory...',
        ),
      ),
    );
  }
}

class EmployeeErrorView extends StatelessWidget {
  const EmployeeErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: themeExt.neutralCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeExt.crimsonAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.cloudOff,
            size: 40,
            color: themeExt.crimsonAccent,
          ),
          const SizedBox(height: 14),
          Text(
            'Unable to reach employee service',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: themeExt.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: themeExt.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          ZyluPrimaryButton(
            label: 'Retry Connection',
            icon: LucideIcons.refreshCw,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class EmployeeEmptyView extends StatelessWidget {
  const EmployeeEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: const EdgeInsets.all(42),
      decoration: BoxDecoration(
        color: themeExt.neutralCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.search,
            size: 38,
            color: themeExt.textMuted,
          ),
          const SizedBox(height: 14),
          Text(
            'No matching employees',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: themeExt.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Adjust your search, department, or status filter.',
            textAlign: TextAlign.center,
            style: TextStyle(color: themeExt.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class EmployeeGridView extends StatelessWidget {
  const EmployeeGridView({
    super.key,
    required this.employees,
    required this.perPage,
    required this.onEditEmployee,
    required this.onToggleStatus,
    required this.onDeleteEmployee,
  });

  final List<Employee> employees;
  final int perPage;
  final ValueChanged<Employee> onEditEmployee;
  final ValueChanged<Employee> onToggleStatus;
  final ValueChanged<Employee> onDeleteEmployee;

  @override
  Widget build(BuildContext context) {
    final safePerPage = perPage > 0 ? perPage : 12;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1060
            ? 3
            : width >= 660
                ? 2
                : 1;

        if (crossAxisCount == 1) {
          return Column(
            children: [
              for (int i = 0; i < employees.length; i++) ...[
                FadeInItem(
                  key: ValueKey('fade-card-${employees[i].id}'),
                  index: i % safePerPage,
                  child: EmployeeCard(
                    employee: employees[i],
                    onEdit: () => onEditEmployee(employees[i]),
                    onToggleStatus: () => onToggleStatus(employees[i]),
                    onDelete: () => onDeleteEmployee(employees[i]),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        const spacing = 14.0;
        final rowCount = (employees.length / crossAxisCount).ceil();

        return Column(
          children: [
            for (int row = 0; row < rowCount; row++) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int col = 0; col < crossAxisCount; col++) ...[
                      if (row * crossAxisCount + col < employees.length)
                        Expanded(
                          child: FadeInItem(
                            key: ValueKey(
                              'fade-card-${employees[row * crossAxisCount + col].id}',
                            ),
                            index: (row * crossAxisCount + col) % safePerPage,
                            child: EmployeeCard(
                              employee: employees[row * crossAxisCount + col],
                              onEdit: () => onEditEmployee(
                                employees[row * crossAxisCount + col],
                              ),
                              onToggleStatus: () => onToggleStatus(
                                employees[row * crossAxisCount + col],
                              ),
                              onDelete: () => onDeleteEmployee(
                                employees[row * crossAxisCount + col],
                              ),
                            ),
                          ),
                        )
                      else
                        const Expanded(child: SizedBox.shrink()),
                      if (col < crossAxisCount - 1)
                        const SizedBox(width: spacing),
                    ],
                  ],
                ),
              ),
              if (row < rowCount - 1) const SizedBox(height: spacing),
            ],
          ],
        );
      },
    );
  }
}

class EmployeeListView extends StatelessWidget {
  const EmployeeListView({
    super.key,
    required this.employees,
    required this.perPage,
    required this.onEditEmployee,
    required this.onToggleStatus,
    required this.onDeleteEmployee,
  });

  final List<Employee> employees;
  final int perPage;
  final ValueChanged<Employee> onEditEmployee;
  final ValueChanged<Employee> onToggleStatus;
  final ValueChanged<Employee> onDeleteEmployee;

  @override
  Widget build(BuildContext context) {
    final safePerPage = perPage > 0 ? perPage : 12;

    return Column(
      children: [
        for (int i = 0; i < employees.length; i++) ...[
          FadeInItem(
            key: ValueKey('fade-row-${employees[i].id}'),
            index: i % safePerPage,
            child: EmployeeListRow(
              employee: employees[i],
              onEdit: () => onEditEmployee(employees[i]),
              onToggleStatus: () => onToggleStatus(employees[i]),
              onDelete: () => onDeleteEmployee(employees[i]),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
