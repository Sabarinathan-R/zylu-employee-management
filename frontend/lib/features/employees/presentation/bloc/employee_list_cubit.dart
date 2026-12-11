import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/usecases/check_email_availability.dart';
import '../../domain/usecases/create_employee.dart';
import '../../domain/usecases/delete_employee.dart';
import '../../domain/usecases/get_employees.dart';
import '../../domain/usecases/get_next_employee_code.dart';
import '../../domain/usecases/update_employee.dart';
import 'employee_list_state.dart';

class EmployeeListCubit extends Cubit<EmployeeListState> {
  EmployeeListCubit({
    required GetEmployees getEmployees,
    required CreateEmployee createEmployee,
    required UpdateEmployee updateEmployee,
    required DeleteEmployee deleteEmployee,
    GetNextEmployeeCode? getNextEmployeeCode,
    CheckEmailAvailability? checkEmailAvailability,
  })  : _getEmployees = getEmployees,
        _createEmployee = createEmployee,
        _updateEmployee = updateEmployee,
        _deleteEmployee = deleteEmployee,
        _getNextEmployeeCode = getNextEmployeeCode,
        _checkEmailAvailability = checkEmailAvailability,
        super(const EmployeeListState());

  final GetEmployees _getEmployees;
  final CreateEmployee _createEmployee;
  final UpdateEmployee _updateEmployee;
  final DeleteEmployee _deleteEmployee;
  final GetNextEmployeeCode? _getNextEmployeeCode;
  final CheckEmailAvailability? _checkEmailAvailability;

  Future<void> loadEmployees({
    bool showLoading = true,
    bool resetToFirstPage = false,
  }) async {
    if (resetToFirstPage) {
      emit(state.copyWith(currentPage: 1));
    }
    if (showLoading) {
      emit(state.copyWith(status: EmployeeListStatus.loading, clearError: true));
    }

    final result = await _fetchPage(state.currentPage);

    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: EmployeeListStatus.loaded,
            employees: data.employees,
            stats: data.stats,
            currentPage: data.stats.currentPage,
            isLoadingMore: false,
            clearError: true,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: EmployeeListStatus.failure,
            errorMessage: failure.message,
            isLoadingMore: false,
          ),
        );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoadingMore ||
        state.status != EmployeeListStatus.loaded ||
        !state.stats.hasMore) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    final result = await _fetchPage(state.currentPage + 1);

    switch (result) {
      case Success(:final data):
        final existingIds = state.employees.map((e) => e.id).toSet();
        final merged = <Employee>[
          ...state.employees,
          ...data.employees.where((e) => !existingIds.contains(e.id)),
        ];
        emit(
          state.copyWith(
            status: EmployeeListStatus.loaded,
            employees: merged,
            stats: data.stats,
            currentPage: data.stats.currentPage,
            isLoadingMore: false,
            clearError: true,
          ),
        );
      case Err():
        emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<Result<EmployeeListBundle>> _fetchPage(int page) {
    final effectiveFilter = switch (state.section) {
      ConsoleSection.directory => state.filter,
      ConsoleSection.highExperienced => EmployeeFilter.highlighted,
      ConsoleSection.departments => EmployeeFilter.all,
    };

    final effectiveDepartment = state.section == ConsoleSection.departments
        ? null
        : state.selectedDepartment;

    final effectiveSearch = state.section == ConsoleSection.departments
        ? null
        : state.searchQuery;

    return _getEmployees(
      search: effectiveSearch,
      filter: effectiveFilter,
      department: effectiveDepartment,
      page: page,
      perPage: state.perPage,
    );
  }

  Future<void> setSection(ConsoleSection section) async {
    if (state.section == section) {
      return;
    }
    emit(state.copyWith(section: section, currentPage: 1));
    await loadEmployees();
  }

  Future<void> openDepartmentInDirectory(String department) async {
    emit(
      state.copyWith(
        section: ConsoleSection.directory,
        filter: EmployeeFilter.all,
        selectedDepartment: department,
        currentPage: 1,
      ),
    );
    await loadEmployees();
  }

  Future<void> setFilter(EmployeeFilter filter) async {
    if (state.filter == filter) {
      return;
    }
    emit(state.copyWith(filter: filter, currentPage: 1));
    await loadEmployees();
  }

  Future<void> setDepartment(String? department) async {
    final normalized =
        (department == null || department.trim().isEmpty) ? null : department;
    if (state.selectedDepartment == normalized) {
      return;
    }
    emit(
      state.copyWith(
        selectedDepartment: normalized,
        clearDepartment: normalized == null,
        currentPage: 1,
      ),
    );
    await loadEmployees();
  }

  void setViewMode(EmployeeViewMode mode) {
    if (state.viewMode == mode) {
      return;
    }
    emit(state.copyWith(viewMode: mode));
  }

  Future<void> setSearchQuery(String query) async {
    emit(state.copyWith(searchQuery: query, currentPage: 1));
    await loadEmployees(showLoading: false);
  }

  Future<void> goToPage(int page) async {
    final maxPage = state.stats.lastPage < 1 ? 1 : state.stats.lastPage;
    final target = page.clamp(1, maxPage);
    if (target == state.currentPage) {
      return;
    }
    emit(state.copyWith(currentPage: target));
    await loadEmployees();
  }

  Future<void> setPerPage(int perPage) async {
    if (perPage == state.perPage) {
      return;
    }
    emit(state.copyWith(perPage: perPage, currentPage: 1));
    await loadEmployees();
  }

  Future<Failure?> addEmployee(EmployeeUpsertInput input) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _createEmployee(input);
    emit(state.copyWith(isSubmitting: false));

    switch (result) {
      case Success():
        await loadEmployees(showLoading: false);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<Failure?> editEmployee(int id, EmployeeUpsertInput input) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _updateEmployee(id, input);
    emit(state.copyWith(isSubmitting: false));

    switch (result) {
      case Success():
        await loadEmployees(showLoading: false);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<Failure?> toggleStatus(Employee employee) {
    final nextStatus = employee.isActive
        ? EmployeeStatus.inactive
        : EmployeeStatus.active;
    return editEmployee(
      employee.id,
      EmployeeUpsertInput(
        employeeCode: employee.employeeCode,
        fullName: employee.fullName,
        email: employee.email,
        department: employee.department,
        designation: employee.designation,
        joinedAt: employee.joinedAt,
        status: nextStatus,
      ),
    );
  }

  Future<Failure?> removeEmployee(int id) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _deleteEmployee(id);
    emit(state.copyWith(isSubmitting: false));

    switch (result) {
      case Success():
        await loadEmployees(showLoading: false);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<String?> fetchNextEmployeeCode() async {
    final useCase = _getNextEmployeeCode;
    if (useCase == null) {
      return null;
    }
    final result = await useCase();
    return switch (result) {
      Success(:final data) => data,
      Err() => null,
    };
  }

  Future<bool?> checkEmailAvailable(String email, {int? ignoreId}) async {
    final useCase = _checkEmailAvailability;
    if (useCase == null) {
      return null;
    }
    final result = await useCase(email, ignoreId: ignoreId);
    return switch (result) {
      Success(:final data) => data,
      Err() => null,
    };
  }
}
