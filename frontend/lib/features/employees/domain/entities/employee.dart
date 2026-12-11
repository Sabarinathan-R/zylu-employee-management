import 'package:equatable/equatable.dart';

enum EmployeeStatus {
  active('active'),
  inactive('inactive');

  const EmployeeStatus(this.apiValue);

  final String apiValue;

  static EmployeeStatus fromString(String value) {
    return switch (value.toLowerCase().trim()) {
      'active' => EmployeeStatus.active,
      'inactive' => EmployeeStatus.inactive,
      _ => EmployeeStatus.inactive,
    };
  }
}

/// Core domain entity representing an organization employee.
///
/// Encapsulates the pure business rule for green long-tenure highlighting:
/// an employee is highlighted if and only if they are [EmployeeStatus.active]
/// AND have completed strictly more than 5 calendar years with the organization.
class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.department,
    required this.designation,
    required this.joinedAt,
    required this.status,
    this.tenureYears,
    this.tenureMonths,
    this.tenureLabel,
    this.isHighlightedFromApi,
  });

  final int id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String department;
  final String designation;
  final DateTime joinedAt;
  final EmployeeStatus status;

  final int? tenureYears;
  final int? tenureMonths;
  final String? tenureLabel;
  final bool? isHighlightedFromApi;

  bool get isActive => status == EmployeeStatus.active;

  /// Pure domain evaluation matching backend `TenurePolicy`:
  /// strictly more than 5 calendar years means `joinedAt + 5 years < asOfDate`.
  bool hasCompletedMoreThanFiveYears({DateTime? asOf}) {
    final reference = _dateOnly(asOf ?? DateTime.now());
    final joined = _dateOnly(joinedAt);
    final fifthAnniversary = _addYearsClamped(joined, 5);
    return fifthAnniversary.isBefore(reference);
  }

  /// True when the employee MUST be highlighted in green.
  bool isHighlighted({DateTime? asOf}) {
    if (isHighlightedFromApi != null && asOf == null) {
      return isHighlightedFromApi!;
    }
    return isActive && hasCompletedMoreThanFiveYears(asOf: asOf);
  }

  /// Human-readable tenure duration (prefers API value when available, falls back to local computation).
  String resolvedTenureLabel({DateTime? asOf}) {
    if (tenureLabel != null && tenureLabel!.isNotEmpty && asOf == null) {
      return tenureLabel!;
    }
    final reference = _dateOnly(asOf ?? DateTime.now());
    final joined = _dateOnly(joinedAt);
    if (joined.isAfter(reference)) {
      return '0 mos';
    }

    int years = reference.year - joined.year;
    int months = reference.month - joined.month;
    if (reference.day < joined.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years <= 0) {
      if (months <= 0) {
        return '< 1 mo';
      }
      return '$months ${months == 1 ? 'mo' : 'mos'}';
    }
    final yearPart = '$years ${years == 1 ? 'yr' : 'yrs'}';
    if (months <= 0) {
      return yearPart;
    }
    return '$yearPart $months ${months == 1 ? 'mo' : 'mos'}';
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  /// Adds [years] while clamping Feb 29 on non-leap target years to Feb 28.
  static DateTime _addYearsClamped(DateTime date, int years) {
    final targetYear = date.year + years;
    final lastDayOfMonth = DateTime.utc(targetYear, date.month + 1, 0).day;
    final clampedDay = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
    return DateTime.utc(targetYear, date.month, clampedDay);
  }

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    fullName,
    email,
    department,
    designation,
    joinedAt,
    status,
    tenureYears,
    tenureMonths,
    tenureLabel,
    isHighlightedFromApi,
  ];
}

class EmployeeStats extends Equatable {
  const EmployeeStats({
    required this.total,
    required this.activeCount,
    required this.inactiveCount,
    required this.highlightedCount,
    required this.filteredCount,
    this.currentPage = 1,
    this.perPage = 12,
    this.lastPage = 1,
    this.hasMore = false,
    this.referenceDate,
    this.longestTenureLabel = '—',
    this.departments = const [],
    this.departmentCounts = const {},
    this.departmentActiveCounts = const {},
    this.departmentHighlightedCounts = const {},
  });

  final int total;
  final int activeCount;
  final int inactiveCount;
  final int highlightedCount;
  final int filteredCount;
  final int currentPage;
  final int perPage;
  final int lastPage;
  final bool hasMore;
  final String? referenceDate;
  final String longestTenureLabel;
  final List<String> departments;
  final Map<String, int> departmentCounts;
  final Map<String, int> departmentActiveCounts;
  final Map<String, int> departmentHighlightedCounts;

  @override
  List<Object?> get props => [
    total,
    activeCount,
    inactiveCount,
    highlightedCount,
    filteredCount,
    currentPage,
    perPage,
    lastPage,
    hasMore,
    referenceDate,
    longestTenureLabel,
    departments,
    departmentCounts,
    departmentActiveCounts,
    departmentHighlightedCounts,
  ];
}

class EmployeeListBundle extends Equatable {
  const EmployeeListBundle({
    required this.employees,
    required this.stats,
  });

  final List<Employee> employees;
  final EmployeeStats stats;

  @override
  List<Object?> get props => [employees, stats];
}

enum EmployeeFilter {
  all,
  highlighted,
  active,
  inactive,
}

enum EmployeeViewMode {
  card,
  list,
}

enum ConsoleSection {
  directory,
  highExperienced,
  departments,
}

class EmployeeUpsertInput extends Equatable {
  const EmployeeUpsertInput({
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.department,
    required this.designation,
    required this.joinedAt,
    required this.status,
  });

  final String employeeCode;
  final String fullName;
  final String email;
  final String department;
  final String designation;
  final DateTime joinedAt;
  final EmployeeStatus status;

  @override
  List<Object?> get props => [
    employeeCode,
    fullName,
    email,
    department,
    designation,
    joinedAt,
    status,
  ];
}
