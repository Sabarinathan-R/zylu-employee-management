import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zylu_employee_app/core/theme/app_theme.dart';
import 'package:zylu_employee_app/core/theme/theme_cubit.dart';
import 'package:zylu_employee_app/core/widgets/zylu_dropdown_field.dart';
import 'package:zylu_employee_app/core/widgets/zylu_logo.dart';
import 'package:zylu_employee_app/core/widgets/zylu_logo_loader.dart';
import 'package:zylu_employee_app/main.dart';
import 'package:zylu_employee_app/features/employees/data/models/employee_model.dart';
import 'package:zylu_employee_app/features/employees/domain/entities/employee.dart';
import 'package:zylu_employee_app/features/employees/domain/repositories/employee_repository.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/check_email_availability.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/create_employee.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/delete_employee.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/get_employees.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/get_next_employee_code.dart';
import 'package:zylu_employee_app/features/employees/domain/usecases/update_employee.dart';
import 'package:zylu_employee_app/features/employees/presentation/bloc/employee_list_cubit.dart';
import 'package:zylu_employee_app/features/employees/presentation/pages/employees_page.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/app_sidebar.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/departments_overview_view.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/employee_card.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/employee_filter_toolbar.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/employee_list_row.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/employee_pagination_bar.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/employee_stats_bar.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/high_experienced_banner.dart';
import 'package:zylu_employee_app/features/employees/presentation/widgets/mobile_top_bar.dart';

class MockEmployeeRepository extends Mock implements EmployeeRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(EmployeeFilter.all);
  });

  List<Employee> sampleEmployees() => [
    Employee(
      id: 1,
      employeeCode: 'ZYL-1001',
      fullName: 'Aarav Veteran',
      email: 'aarav@zylu.co',
      department: 'Engineering',
      designation: 'Principal Architect',
      joinedAt: DateTime.utc(2019, 1, 10),
      status: EmployeeStatus.active,
      tenureLabel: '7 yrs 11 mos',
      isHighlightedFromApi: true,
    ),
    Employee(
      id: 2,
      employeeCode: 'ZYL-1002',
      fullName: 'Meera Recent',
      email: 'meera@zylu.co',
      department: 'Product',
      designation: 'Product Manager',
      joinedAt: DateTime.utc(2024, 5, 1),
      status: EmployeeStatus.active,
      tenureLabel: '2 yrs 7 mos',
      isHighlightedFromApi: false,
    ),
    Employee(
      id: 3,
      employeeCode: 'ZYL-1003',
      fullName: 'Kabir Former',
      email: 'kabir@zylu.co',
      department: 'Design',
      designation: 'Lead Designer',
      joinedAt: DateTime.utc(2017, 2, 14),
      status: EmployeeStatus.inactive,
      tenureLabel: '9 yrs 10 mos',
      isHighlightedFromApi: false,
    ),
  ];

  MockEmployeeRepository stubRepository() {
    final repository = MockEmployeeRepository();
    when(
      () => repository.getEmployees(
        search: any(named: 'search'),
        filter: any(named: 'filter'),
        department: any(named: 'department'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer(
      (_) async => Success(
        EmployeeListBundle(
          employees: sampleEmployees(),
          stats: const EmployeeStats(
            total: 3,
            activeCount: 2,
            inactiveCount: 1,
            highlightedCount: 1,
            filteredCount: 3,
            departments: ['Design', 'Engineering', 'Product'],
            departmentCounts: {'Design': 1, 'Engineering': 1, 'Product': 1},
          ),
        ),
      ),
    );
    return repository;
  }

  testWidgets(
    'highlights ONLY active > 5 years employees in green and shows mobile header on narrow screens',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();
      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MobileTopBar), findsOneWidget);
      expect(find.byType(AppSidebar), findsNothing);

      final veteranCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-1')),
      );
      final recentCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-2')),
      );
      final inactiveVeteranCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-3')),
      );

      expect(
        veteranCard.color,
        EmployeeHighlightTheme.executive.neutralCardSurface,
      );
      expect(
        recentCard.color,
        EmployeeHighlightTheme.executive.neutralCardSurface,
      );
      expect(
        inactiveVeteranCard.color,
        EmployeeHighlightTheme.executive.inactiveSurface,
      );

      final badgeText = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-1')),
          matching: find.text('High Experienced'),
        ),
      );
      expect(
        badgeText.style?.color,
        EmployeeHighlightTheme.executive.highlightBadgeFg,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-2')),
          matching: find.text('High Experienced'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-3')),
          matching: find.text('High Experienced'),
        ),
        findsNothing,
      );

      await cubit.close();
    },
  );

  testWidgets(
    'renders executive sidebar on wide Web and Desktop viewports and switches console sections',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();
      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppSidebar), findsOneWidget);
      expect(find.byType(MobileTopBar), findsNothing);
      expect(find.text('WORKSPACE'), findsOneWidget);

      // Verify all 3 cards in the same desktop grid row have equal heights
      // and department is displayed only once inside each card.
      final card1Rect = tester.getRect(
        find.byKey(const ValueKey('employee-card-1')),
      );
      final card2Rect = tester.getRect(
        find.byKey(const ValueKey('employee-card-2')),
      );
      final card3Rect = tester.getRect(
        find.byKey(const ValueKey('employee-card-3')),
      );
      expect(card1Rect.height, equals(card2Rect.height));
      expect(card2Rect.height, equals(card3Rect.height));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-1')),
          matching: find.text('Engineering'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-1')),
          matching: find.text('Principal Architect · Engineering'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('List view'));
      await tester.pumpAndSettle();

      final veteranRowRect = tester.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-list-row-1')),
          matching: find.text('7 yrs 11 mos'),
        ),
      );
      final recentRowRect = tester.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('employee-list-row-2')),
          matching: find.text('2 yrs 7 mos'),
        ),
      );
      expect(veteranRowRect.left, equals(recentRowRect.left));

      await tester.tap(find.text('Departments').first);
      await tester.pumpAndSettle();

      expect(find.byType(DepartmentsOverviewView), findsOneWidget);
      expect(find.text('Departments Overview'), findsOneWidget);

      await tester.tap(find.text('Engineering').first);
      await tester.pumpAndSettle();

      verify(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: 'Engineering',
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).called(1);

      await cubit.close();
    },
  );

  testWidgets(
    'renders without overflow at 320px mobile width including add dialog',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();
      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MobileTopBar), findsOneWidget);
      expect(find.byType(ViewModeToggle), findsNothing);
      expect(find.byTooltip('Cards view'), findsNothing);
      expect(find.byTooltip('List view'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.byType(EmployeeCard), findsWidgets);
      expect(find.byType(EmployeeListRow), findsNothing);

      await tester.ensureVisible(find.text('Add'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('New Employee'), findsOneWidget);

      await cubit.close();
    },
  );

  testWidgets('displays ZyluLogoLoader while employee data is loading', (
    tester,
  ) async {
    final repository = MockEmployeeRepository();
    final completer = Completer<Result<EmployeeListBundle>>();
    when(
      () => repository.getEmployees(
        search: any(named: 'search'),
        filter: any(named: 'filter'),
        department: any(named: 'department'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) => completer.future);

    final cubit = EmployeeListCubit(
      getEmployees: GetEmployees(repository),
      createEmployee: CreateEmployee(repository),
      updateEmployee: UpdateEmployee(repository),
      deleteEmployee: DeleteEmployee(repository),
    )..loadEmployees();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.executiveDark,
        home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(ZyluLogoLoader), findsOneWidget);
    expect(find.byType(ZyluLogo), findsWidgets);
    expect(find.text('Loading employee directory...'), findsOneWidget);

    await cubit.close();
  });

  testWidgets(
    'defaults to Dark mode and toggles cleanly to Light mode via button',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();

      await tester.pumpWidget(
        ZyluEmployeeApp(
          cubitFactory: () => EmployeeListCubit(
            getEmployees: GetEmployees(repository),
            createEmployee: CreateEmployee(repository),
            updateEmployee: UpdateEmployee(repository),
            deleteEmployee: DeleteEmployee(repository),
          )..loadEmployees(),
        ),
      );
      await tester.pumpAndSettle();

      final themeContext = tester.element(find.byType(EmployeesPage));
      expect(themeContext.read<ThemeCubit>().state, ThemeMode.dark);

      final darkVeteranBadge = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-1')),
          matching: find.text('High Experienced'),
        ),
      );
      expect(
        darkVeteranBadge.style?.color,
        EmployeeHighlightTheme.executive.highlightBadgeFg,
      );

      await tester.tap(find.byTooltip('Switch to Light Mode'));
      await tester.pumpAndSettle();

      expect(themeContext.read<ThemeCubit>().state, ThemeMode.light);
      expect(find.byTooltip('Switch to Dark Mode'), findsOneWidget);

      final lightVeteranCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-1')),
      );
      expect(
        lightVeteranCard.color,
        EmployeeHighlightTheme.executiveLight.neutralCardSurface,
      );
      final lightVeteranBadge = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('employee-card-1')),
          matching: find.text('High Experienced'),
        ),
      );
      expect(
        lightVeteranBadge.style?.color,
        EmployeeHighlightTheme.executiveLight.highlightBadgeFg,
      );
    },
  );

  testWidgets(
    'renders HighExperiencedSummaryBanner safely even with covariant EmployeeModel list',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockEmployeeRepository();
      final modelList = <EmployeeModel>[
        EmployeeModel(
          id: 1,
          employeeCode: 'ZYL-1001',
          fullName: 'Aarav Veteran',
          email: 'aarav@zylu.co',
          department: 'Engineering',
          designation: 'Principal Architect',
          joinedAt: DateTime.utc(2019, 1, 10),
          status: EmployeeStatus.active,
          tenureLabel: '7 yrs 11 mos',
          isHighlightedFromApi: true,
        ),
        EmployeeModel(
          id: 2,
          employeeCode: 'ZYL-1003',
          fullName: 'Marcus Chen',
          email: 'marcus@zylu.co',
          department: 'Mobile',
          designation: 'Lead Flutter Engineer',
          joinedAt: DateTime.utc(2021, 12, 9),
          status: EmployeeStatus.active,
          tenureLabel: '5 yrs',
          isHighlightedFromApi: true,
        ),
      ];

      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).thenAnswer(
        (_) async => Success(
          EmployeeListBundle(
            employees: modelList,
            stats: const EmployeeStats(
              total: 2,
              activeCount: 2,
              inactiveCount: 0,
              highlightedCount: 2,
              filteredCount: 2,
              departments: ['Engineering', 'Mobile'],
              departmentCounts: {'Engineering': 1, 'Mobile': 1},
            ),
          ),
        ),
      );

      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('High Experienced').first);
      await tester.pumpAndSettle();

      expect(find.text('Tenure Recognition'), findsOneWidget);
      expect(find.text('7 yrs 11 mos'), findsWidgets);

      await cubit.close();
    },
  );

  testWidgets(
    'renders EmployeePaginationBar for 150 employees and requests page 2 on tap',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockEmployeeRepository();
      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: any(named: 'page'),
          perPage: any(named: 'perPage'),
        ),
      ).thenAnswer(
        (_) async => Success(
          EmployeeListBundle(
            employees: sampleEmployees(),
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
              departments: ['Design', 'Engineering', 'Product'],
            ),
          ),
        ),
      );

      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmployeePaginationBar), findsOneWidget);
      expect(find.byType(ScrollPaginationFooter), findsNothing);
      expect(find.text('Showing 1–3 of 150'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      verify(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: 2,
          perPage: 12,
        ),
      ).called(1);

      await cubit.close();
    },
  );

  testWidgets(
    'uses ScrollPaginationFooter on mobile and loads page 2 when scrolled to bottom',
    (tester) async {
      tester.view.physicalSize = const Size(430, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockEmployeeRepository();
      final page1Items = sampleEmployees();
      final page2Item = Employee(
        id: 4,
        employeeCode: 'ZYL-1004',
        fullName: 'Vikram Rao',
        email: 'vikram@zylu.co',
        department: 'Engineering',
        designation: 'Staff Engineer',
        joinedAt: DateTime.utc(2019, 4, 1),
        status: EmployeeStatus.active,
        tenureLabel: '7 yrs 8 mos',
        isHighlightedFromApi: true,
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
            employees: page1Items,
            stats: const EmployeeStats(
              total: 4,
              activeCount: 3,
              inactiveCount: 1,
              highlightedCount: 2,
              filteredCount: 4,
              currentPage: 1,
              perPage: 12,
              lastPage: 2,
              hasMore: true,
              departments: ['Design', 'Engineering', 'Product'],
            ),
          ),
        ),
      );

      final page2Completer = Completer<Result<EmployeeListBundle>>();
      when(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: 2,
          perPage: 12,
        ),
      ).thenAnswer((_) => page2Completer.future);

      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmployeePaginationBar), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Loading more employees...'), findsOneWidget);
      expect(find.byType(ZyluLogoLoader), findsOneWidget);

      page2Completer.complete(
        Success(
          EmployeeListBundle(
            employees: [page2Item],
            stats: const EmployeeStats(
              total: 4,
              activeCount: 3,
              inactiveCount: 1,
              highlightedCount: 2,
              filteredCount: 4,
              currentPage: 2,
              perPage: 12,
              lastPage: 2,
              hasMore: false,
              departments: ['Design', 'Engineering', 'Product'],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      verify(
        () => repository.getEmployees(
          search: any(named: 'search'),
          filter: any(named: 'filter'),
          department: any(named: 'department'),
          page: 2,
          perPage: 12,
        ),
      ).called(1);
      expect(cubit.state.employees.length, 4);

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.byType(ScrollPaginationFooter), findsOneWidget);
      expect(find.text('Showing all 4 employees'), findsOneWidget);

      await cubit.close();
    },
  );

  testWidgets(
    'auto-fetches employee code and warns on duplicate email in create dialog',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();
      when(
        () => repository.getNextEmployeeCode(),
      ).thenAnswer((_) async => const Success('ZYL-1151'));
      when(
        () => repository.isEmailAvailable(
          'aarav.gowda@zylu.co',
          ignoreId: any(named: 'ignoreId'),
        ),
      ).thenAnswer((_) async => const Success(false));

      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
        getNextEmployeeCode: GetNextEmployeeCode(repository),
        checkEmailAvailability: CheckEmailAvailability(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: BlocProvider.value(value: cubit, child: const EmployeesPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Employee'));
      await tester.pumpAndSettle();

      expect(find.text('Select department'), findsOneWidget);
      expect(find.byType(ZyluDropdownField<String>), findsOneWidget);

      await tester.tap(find.byType(ZyluDropdownField<String>));
      await tester.pumpAndSettle();
      expect(find.text('Engineering').last, findsOneWidget);
      await tester.tap(find.text('Engineering').last);
      await tester.pumpAndSettle();

      expect(
        tester
            .widgetList<EditableText>(find.byType(EditableText))
            .any((field) => field.controller.text == 'ZYL-1151'),
        isTrue,
      );

      final emailField = find.widgetWithText(TextFormField, 'priya.murthy@zylu.co');
      await tester.enterText(emailField, 'aarav.gowda@zylu.co');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('This email is already registered.'), findsOneWidget);

      await cubit.close();
    },
  );

  testWidgets(
    'removes extra top gap in mobile directory and aligns Tenure Recognition 2x2 grid on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = stubRepository();
      final cubit = EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
      )..loadEmployees();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.executiveDark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 59, bottom: 34),
            ),
            child: BlocProvider.value(
              value: cubit,
              child: const EmployeesPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final headerRect = tester.getRect(find.byType(MobileTopBar));
      final statsRect = tester.getRect(find.byType(EmployeeStatsBar));
      expect(statsRect.top - headerRect.bottom, closeTo(18.0, 2.0));
      expect(find.byType(ViewModeToggle), findsNothing);

      final searchRect = tester.getRect(find.byType(EmployeeSearchField));
      final deptRect = tester.getRect(find.byType(DepartmentFilterDropdown));
      expect(searchRect.top, closeTo(deptRect.top, 2.0));
      expect(searchRect.height, closeTo(deptRect.height, 2.0));
      expect(searchRect.right, lessThan(deptRect.left));

      final filterChips = find.byType(FilterChip);
      expect(filterChips, findsNWidgets(4));
      final firstChipTop = tester.getRect(filterChips.at(0)).top;
      for (int i = 0; i < 4; i++) {
        final chipWidget = tester.widget<FilterChip>(filterChips.at(i));
        expect(chipWidget.shape, isA<StadiumBorder>());
        expect(tester.getRect(filterChips.at(i)).top, closeTo(firstChipTop, 0.5));
      }

      expect(
        find.descendant(
          of: find.byType(MobileSectionNavBar),
          matching: find.text('Dashboard'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MobileSectionNavBar),
          matching: find.text('Departments'),
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(MobileSectionNavBar),
          matching: find.text('Team'),
        ),
      );
      await tester.pumpAndSettle();

      final chips = find.byType(HighlightMetricChip);
      expect(chips, findsNWidgets(4));

      final chip0 = tester.getRect(chips.at(0));
      final chip1 = tester.getRect(chips.at(1));
      final chip2 = tester.getRect(chips.at(2));
      final chip3 = tester.getRect(chips.at(3));

      expect(chip0.width, closeTo(chip1.width, 0.5));
      expect(chip0.left, closeTo(chip2.left, 0.5));
      expect(chip1.right, closeTo(chip3.right, 0.5));
      expect(chip2.width, closeTo(chip3.width, 0.5));
      expect(chip0.height, closeTo(chip1.height, 0.5));
      expect(chip2.height, closeTo(chip3.height, 0.5));

      await cubit.close();
    },
  );
}
