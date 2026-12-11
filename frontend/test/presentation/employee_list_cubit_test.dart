import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zylu_employee_app/core/error/failures.dart';
import 'package:zylu_employee_app/features/employees/domain/entities/employee.dart';
import 'package:zylu_employee_app/features/employees/domain/repositories/employee_repository.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/create_employee.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/delete_employee.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/get_employees.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/update_employee.dart';
import 'package:zylu_employee_app/features/employees/presentation/bloc/employee_list_cubit.dart';
import 'package:zylu_employee_app/features/employees/presentation/bloc/employee_list_state.dart';

class MockEmployeeRepository extends Mock implements EmployeeRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(EmployeeFilter.all);
  });

  late MockEmployeeRepository repository;
  late EmployeeListCubit cubit;

  final sampleBundle = EmployeeListBundle(
    employees: [
      Employee(
        id: 1,
        employeeCode: 'ZYL-1001',
        fullName: 'Aarav Sharma',
        email: 'aarav@zylu.co',
        department: 'Engineering',
        designation: 'Architect',
        joinedAt: DateTime.utc(2019, 3, 15),
        status: EmployeeStatus.active,
        isHighlightedFromApi: true,
        tenureLabel: '7 yrs 8 mos',
      ),
    ],
    stats: const EmployeeStats(
      total: 1,
      activeCount: 1,
      inactiveCount: 0,
      highlightedCount: 1,
      filteredCount: 1,
    ),
  );

  setUp(() {
    repository = MockEmployeeRepository();
    cubit = EmployeeListCubit(
      getEmployees: GetEmployees(repository),
      createEmployee: CreateEmployee(repository),
      updateEmployee: UpdateEmployee(repository),
      deleteEmployee: DeleteEmployee(repository),
    );
  });

  tearDown(() => cubit.close());

  group('EmployeeListCubit', () {
    blocTest<EmployeeListCubit, EmployeeListState>(
      'emits [loading, loaded] when loadEmployees succeeds',
      build: () {
        when(
          () => repository.getEmployees(
            search: any(named: 'search'),
            filter: any(named: 'filter'),
            department: any(named: 'department'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer((_) async => Success(sampleBundle));
        return cubit;
      },
      act: (c) => c.loadEmployees(),
      expect: () => [
        const EmployeeListState(status: EmployeeListStatus.loading),
        EmployeeListState(
          status: EmployeeListStatus.loaded,
          employees: sampleBundle.employees,
          stats: sampleBundle.stats,
        ),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'emits [loading, failure] when loadEmployees returns Err',
      build: () {
        when(
          () => repository.getEmployees(
            search: any(named: 'search'),
            filter: any(named: 'filter'),
            department: any(named: 'department'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer(
          (_) async => const Err(NetworkFailure('Backend offline')),
        );
        return cubit;
      },
      act: (c) => c.loadEmployees(),
      expect: () => [
        const EmployeeListState(status: EmployeeListStatus.loading),
        const EmployeeListState(
          status: EmployeeListStatus.failure,
          errorMessage: 'Backend offline',
        ),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'updates viewMode without refetching and filters by department',
      build: () {
        when(
          () => repository.getEmployees(
            search: any(named: 'search'),
            filter: any(named: 'filter'),
            department: any(named: 'department'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer((_) async => Success(sampleBundle));
        return cubit;
      },
      act: (c) async {
        c.setViewMode(EmployeeViewMode.list);
        await c.setDepartment('Engineering');
      },
      expect: () => [
        const EmployeeListState(viewMode: EmployeeViewMode.list),
        const EmployeeListState(
          viewMode: EmployeeViewMode.list,
          selectedDepartment: 'Engineering',
        ),
        const EmployeeListState(
          status: EmployeeListStatus.loading,
          viewMode: EmployeeViewMode.list,
          selectedDepartment: 'Engineering',
        ),
        EmployeeListState(
          status: EmployeeListStatus.loaded,
          viewMode: EmployeeViewMode.list,
          selectedDepartment: 'Engineering',
          employees: sampleBundle.employees,
          stats: sampleBundle.stats,
        ),
      ],
    );

    test('goToPage requests target page and setPerPage resets to page 1', () async {
      final multiPageBundle = EmployeeListBundle(
        employees: sampleBundle.employees,
        stats: const EmployeeStats(
          total: 150,
          activeCount: 120,
          inactiveCount: 30,
          highlightedCount: 48,
          filteredCount: 150,
          currentPage: 1,
          perPage: 12,
          lastPage: 13,
          hasMore: true,
        ),
      );
      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).thenAnswer((_) async => Success(multiPageBundle));

      await cubit.loadEmployees();
      await cubit.goToPage(2);
      verify(
        () => repository.getEmployees(
          search: '',
          filter: EmployeeFilter.all,
          department: null,
          page: 2,
          perPage: 12,
        ),
      ).called(1);

      await cubit.setPerPage(24);
      verify(
        () => repository.getEmployees(
          search: '',
          filter: EmployeeFilter.all,
          department: null,
          page: 1,
          perPage: 24,
        ),
      ).called(1);
    });

    test('loadNextPage appends page 2 employees and avoids duplicates', () async {
      final page1Employee = sampleBundle.employees.first;
      final page2Employee = Employee(
        id: 2,
        employeeCode: 'ZYL-1002',
        fullName: 'Elena Rostova',
        email: 'elena@zylu.co',
        department: 'Platform',
        designation: 'SRE',
        joinedAt: DateTime.utc(2020, 1, 1),
        status: EmployeeStatus.active,
      );

      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: 1,
          perPage: 12,
        ),
      ).thenAnswer(
        (_) async => Success(
          EmployeeListBundle(
            employees: [page1Employee],
            stats: const EmployeeStats(
              total: 2,
              activeCount: 2,
              inactiveCount: 0,
              highlightedCount: 2,
              filteredCount: 2,
              currentPage: 1,
              perPage: 12,
              lastPage: 2,
              hasMore: true,
            ),
          ),
        ),
      );

      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: 2,
          perPage: 12,
        ),
      ).thenAnswer(
        (_) async => Success(
          EmployeeListBundle(
            employees: [page1Employee, page2Employee],
            stats: const EmployeeStats(
              total: 2,
              activeCount: 2,
              inactiveCount: 0,
              highlightedCount: 2,
              filteredCount: 2,
              currentPage: 2,
              perPage: 12,
              lastPage: 2,
              hasMore: false,
            ),
          ),
        ),
      );

      await cubit.loadEmployees();
      expect(cubit.state.employees.length, 1);

      await cubit.loadNextPage();
      expect(cubit.state.currentPage, 2);
      expect(cubit.state.employees.map((e) => e.id).toList(), [1, 2]);
      expect(cubit.state.stats.hasMore, isFalse);
    });
  });
}
