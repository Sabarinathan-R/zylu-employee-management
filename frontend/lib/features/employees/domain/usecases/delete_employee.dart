import '../repositories/employee_repository.dart';

class DeleteEmployee {
  const DeleteEmployee(this._repository);

  final EmployeeRepository _repository;

  Future<Result<void>> call(int id) {
    return _repository.deleteEmployee(id);
  }
}
