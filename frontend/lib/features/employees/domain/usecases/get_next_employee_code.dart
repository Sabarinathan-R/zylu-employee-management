import '../repositories/employee_repository.dart';

class GetNextEmployeeCode {
  const GetNextEmployeeCode(this._repository);

  final EmployeeRepository _repository;

  Future<Result<String>> call() {
    return _repository.getNextEmployeeCode();
  }
}
