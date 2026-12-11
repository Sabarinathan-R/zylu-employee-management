import 'package:equatable/equatable.dart';

import '../../domain/entities/employee.dart';

enum EmployeeListStatus {
  initial,
  loading,
  loaded,
  failure,
}

class EmployeeListState extends Equatable {
  const EmployeeListState({
    this.status = EmployeeListStatus.initial,
    this.employees = const [],
    this.stats = const EmployeeStats(
      total: 0,
      activeCount: 0,
      inactiveCount: 0,
      highlightedCount: 0,
      filteredCount: 0,
    ),
    this.section = ConsoleSection.directory,
    this.filter = EmployeeFilter.all,
    this.selectedDepartment,
    this.viewMode = EmployeeViewMode.card,
    this.searchQuery = '',
    this.currentPage = 1,
    this.perPage = 12,
    this.errorMessage,
    this.isSubmitting = false,
    this.isLoadingMore = false,
  });

  final EmployeeListStatus status;
  final List<Employee> employees;
  final EmployeeStats stats;
  final ConsoleSection section;
  final EmployeeFilter filter;
  final String? selectedDepartment;
  final EmployeeViewMode viewMode;
  final String searchQuery;
  final int currentPage;
  final int perPage;
  final String? errorMessage;
  final bool isSubmitting;
  final bool isLoadingMore;

  EmployeeListState copyWith({
    EmployeeListStatus? status,
    List<Employee>? employees,
    EmployeeStats? stats,
    ConsoleSection? section,
    EmployeeFilter? filter,
    String? selectedDepartment,
    bool clearDepartment = false,
    EmployeeViewMode? viewMode,
    String? searchQuery,
    int? currentPage,
    int? perPage,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
    bool? isLoadingMore,
  }) {
    return EmployeeListState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      stats: stats ?? this.stats,
      section: section ?? this.section,
      filter: filter ?? this.filter,
      selectedDepartment: clearDepartment
          ? null
          : (selectedDepartment ?? this.selectedDepartment),
      viewMode: viewMode ?? this.viewMode,
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      perPage: perPage ?? this.perPage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    employees,
    stats,
    section,
    filter,
    selectedDepartment,
    viewMode,
    searchQuery,
    currentPage,
    perPage,
    errorMessage,
    isSubmitting,
    isLoadingMore,
  ];
}
