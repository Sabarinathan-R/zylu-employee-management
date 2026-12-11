import '../repositories/employee_repository.dart';

class CheckEmailAvailability {
  const CheckEmailAvailability(this._repository);

  final EmployeeRepository _repository;

  Future<Result<bool>> call(String email, {int? ignoreId}) {
    return _repository.isEmailAvailable(email, ignoreId: ignoreId);
  }
}
