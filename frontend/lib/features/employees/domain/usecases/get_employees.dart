import '../entities/employee.dart';
import '../repositories/employee_repository.dart';

class GetEmployees {
  const GetEmployees(this._repository);

  final EmployeeRepository _repository;

  Future<Result<EmployeeListBundle>> call({
    String? search,
    EmployeeFilter filter = EmployeeFilter.all,
    String? department,
    int page = 1,
    int perPage = 12,
  }) {
    return _repository.getEmployees(
      search: search,
      filter: filter,
      department: department,
      page: page,
      perPage: perPage,
    );
  }
}
