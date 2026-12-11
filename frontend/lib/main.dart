import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/api_config.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/employees/data/datasources/employee_remote_datasource.dart';
import 'features/employees/data/repositories/employee_repository_impl.dart';
import 'features/employees/domain/usecases/check_email_availability.dart';
import 'features/employees/domain/usecases/create_employee.dart';
import 'features/employees/domain/usecases/delete_employee.dart';
import 'features/employees/domain/usecases/get_employees.dart';
import 'features/employees/domain/usecases/get_next_employee_code.dart';
import 'features/employees/domain/usecases/update_employee.dart';
import 'features/employees/presentation/bloc/employee_list_cubit.dart';
import 'features/employees/presentation/pages/employees_page.dart';

void main() {
  final apiClient = ApiClient(baseUrl: ApiConfig.baseUrl);
  final remoteDataSource = EmployeeRemoteDataSourceImpl(apiClient);
  final repository = EmployeeRepositoryImpl(remoteDataSource);

  runApp(
    ZyluEmployeeApp(
      cubitFactory: () => EmployeeListCubit(
        getEmployees: GetEmployees(repository),
        createEmployee: CreateEmployee(repository),
        updateEmployee: UpdateEmployee(repository),
        deleteEmployee: DeleteEmployee(repository),
        getNextEmployeeCode: GetNextEmployeeCode(repository),
        checkEmailAvailability: CheckEmailAvailability(repository),
      )..loadEmployees(),
    ),
  );
}

class ZyluEmployeeApp extends StatelessWidget {
  const ZyluEmployeeApp({
    super.key,
    required this.cubitFactory,
    this.initialThemeMode = ThemeMode.dark,
  });

  final EmployeeListCubit Function() cubitFactory;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(initialMode: initialThemeMode)),
        BlocProvider(create: (_) => cubitFactory()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Zylu Employee Management',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.executiveLight,
            darkTheme: AppTheme.executiveDark,
            themeMode: themeMode,
            home: const EmployeesPage(),
          );
        },
      ),
    );
  }
}
