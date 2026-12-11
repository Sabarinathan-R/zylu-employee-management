import 'package:intl/intl.dart';

import '../../domain/entities/employee.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.employeeCode,
    required super.fullName,
    required super.email,
    required super.department,
    required super.designation,
    required super.joinedAt,
    required super.status,
    super.tenureYears,
    super.tenureMonths,
    super.tenureLabel,
    super.isHighlightedFromApi,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['joined_at'] ?? '').toString();
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    return EmployeeModel(
      id: (json['id'] as num).toInt(),
      employeeCode: (json['employee_code'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      designation: (json['designation'] ?? '').toString(),
      joinedAt: DateTime.utc(parsedDate.year, parsedDate.month, parsedDate.day),
      status: EmployeeStatus.fromString((json['status'] ?? 'inactive').toString()),
      tenureYears: (json['tenure_years'] as num?)?.toInt(),
      tenureMonths: (json['tenure_months'] as num?)?.toInt(),
      tenureLabel: json['tenure_label'] as String?,
      isHighlightedFromApi: json['is_highlighted'] as bool?,
    );
  }

  static Map<String, dynamic> inputToJson(EmployeeUpsertInput input) {
    final formattedDate = DateFormat('yyyy-MM-dd').format(
      DateTime(input.joinedAt.year, input.joinedAt.month, input.joinedAt.day),
    );
    return {
      'employee_code': input.employeeCode.trim(),
      'full_name': input.fullName.trim(),
      'email': input.email.trim(),
      'department': input.department.trim(),
      'designation': input.designation.trim(),
      'joined_at': formattedDate,
      'status': input.status.apiValue,
    };
  }
}

class EmployeeStatsModel extends EmployeeStats {
  const EmployeeStatsModel({
    required super.total,
    required super.activeCount,
    required super.inactiveCount,
    required super.highlightedCount,
    required super.filteredCount,
    super.currentPage,
    super.perPage,
    super.lastPage,
    super.hasMore,
    super.referenceDate,
    super.longestTenureLabel,
    super.departments,
    super.departmentCounts,
    super.departmentActiveCounts,
    super.departmentHighlightedCounts,
  });

  static Map<String, int> _parseIntMap(Object? raw) {
    if (raw is! Map) {
      return const {};
    }
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        value is num ? value.toInt() : 0,
      ),
    );
  }

  factory EmployeeStatsModel.fromJson(Map<String, dynamic> json) {
    final rawDepts = json['departments'];
    final departments = rawDepts is List
        ? rawDepts.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    return EmployeeStatsModel(
      total: (json['total'] as num?)?.toInt() ?? 0,
      activeCount: (json['active_count'] as num?)?.toInt() ?? 0,
      inactiveCount: (json['inactive_count'] as num?)?.toInt() ?? 0,
      highlightedCount: (json['highlighted_count'] as num?)?.toInt() ?? 0,
      filteredCount: (json['filtered_count'] as num?)?.toInt() ?? 0,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 12,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      hasMore: (json['has_more'] as bool?) ?? false,
      referenceDate: json['reference_date'] as String?,
      longestTenureLabel:
          (json['longest_tenure_label'] as String?) ?? '—',
      departments: departments,
      departmentCounts: _parseIntMap(json['department_counts']),
      departmentActiveCounts: _parseIntMap(json['department_active_counts']),
      departmentHighlightedCounts:
          _parseIntMap(json['department_highlighted_counts']),
    );
  }
}
