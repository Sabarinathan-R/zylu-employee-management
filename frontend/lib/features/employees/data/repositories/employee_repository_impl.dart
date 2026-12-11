import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/employee_repository.dart';
import '../datasources/employee_remote_datasource.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  const EmployeeRepositoryImpl(this._remoteDataSource);

  final EmployeeRemoteDataSource _remoteDataSource;

  @override
  Future<Result<EmployeeListBundle>> getEmployees({
    String? search,
    EmployeeFilter filter = EmployeeFilter.all,
    String? department,
    int page = 1,
    int perPage = 12,
  }) {
    return _guard(
      () => _remoteDataSource.getEmployees(
        search: search,
        filter: filter,
        department: department,
        page: page,
        perPage: perPage,
      ),
    );
  }

  @override
  Future<Result<Employee>> createEmployee(EmployeeUpsertInput input) {
    return _guard(() => _remoteDataSource.createEmployee(input));
  }

  @override
  Future<Result<Employee>> updateEmployee(int id, EmployeeUpsertInput input) {
    return _guard(() => _remoteDataSource.updateEmployee(id, input));
  }

  @override
  Future<Result<void>> deleteEmployee(int id) {
    return _guard(() => _remoteDataSource.deleteEmployee(id));
  }

  @override
  Future<Result<String>> getNextEmployeeCode() {
    return _guard(() => _remoteDataSource.getNextEmployeeCode());
  }

  @override
  Future<Result<bool>> isEmailAvailable(String email, {int? ignoreId}) {
    return _guard(
      () => _remoteDataSource.isEmailAvailable(email, ignoreId: ignoreId),
    );
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on ApiException catch (error) {
      if (error.statusCode == 422) {
        return Err(
          ValidationFailure(error.message, fieldErrors: error.fieldErrors),
        );
      }
      if (error.statusCode == null) {
        return Err(NetworkFailure(error.message));
      }
      return Err(ServerFailure(error.message));
    } catch (error) {
      return Err(ServerFailure('Unexpected error: $error'));
    }
  }
}
