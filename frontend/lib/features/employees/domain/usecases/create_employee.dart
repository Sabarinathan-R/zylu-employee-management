import '../entities/employee.dart';
import '../repositories/employee_repository.dart';

class CreateEmployee {
  const CreateEmployee(this._repository);

  final EmployeeRepository _repository;

  Future<Result<Employee>> call(EmployeeUpsertInput input) {
    return _repository.createEmployee(input);
  }
}
