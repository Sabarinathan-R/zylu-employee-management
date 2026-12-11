import '../entities/employee.dart';
import '../repositories/employee_repository.dart';

class UpdateEmployee {
  const UpdateEmployee(this._repository);

  final EmployeeRepository _repository;

  Future<Result<Employee>> call(int id, EmployeeUpsertInput input) {
    return _repository.updateEmployee(id, input);
  }
}
