import '../../../../core/error/failures.dart';
import '../entities/employee.dart';

/// Simple result wrapper avoiding external functional-programming dependencies.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Abstract repository contract defined by the Domain layer.
abstract interface class EmployeeRepository {
  Future<Result<EmployeeListBundle>> getEmployees({
    String? search,
    EmployeeFilter filter = EmployeeFilter.all,
    String? department,
    int page = 1,
    int perPage = 12,
  });

  Future<Result<Employee>> createEmployee(EmployeeUpsertInput input);

  Future<Result<Employee>> updateEmployee(int id, EmployeeUpsertInput input);

  Future<Result<void>> deleteEmployee(int id);

  Future<Result<String>> getNextEmployeeCode();

  Future<Result<bool>> isEmailAvailable(String email, {int? ignoreId});
}
