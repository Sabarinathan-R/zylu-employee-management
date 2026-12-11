import '../../../../core/network/api_client.dart';
import '../../domain/entities/employee.dart';
import '../models/employee_model.dart';

abstract interface class EmployeeRemoteDataSource {
  Future<EmployeeListBundle> getEmployees({
    String? search,
    EmployeeFilter filter = EmployeeFilter.all,
    String? department,
    int page = 1,
    int perPage = 12,
  });

  Future<Employee> createEmployee(EmployeeUpsertInput input);

  Future<Employee> updateEmployee(int id, EmployeeUpsertInput input);

  Future<void> deleteEmployee(int id);

  Future<String> getNextEmployeeCode();

  Future<bool> isEmailAvailable(String email, {int? ignoreId});
}

class EmployeeRemoteDataSourceImpl implements EmployeeRemoteDataSource {
  const EmployeeRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<EmployeeListBundle> getEmployees({
    String? search,
    EmployeeFilter filter = EmployeeFilter.all,
    String? department,
    int page = 1,
    int perPage = 12,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'per_page': '$perPage',
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (department != null && department.trim().isNotEmpty) {
      query['department'] = department.trim();
    }

    switch (filter) {
      case EmployeeFilter.all:
        break;
      case EmployeeFilter.active:
        query['status'] = 'active';
      case EmployeeFilter.inactive:
        query['status'] = 'inactive';
      case EmployeeFilter.highlighted:
        query['highlighted'] = 'true';
    }

    final payload = await _apiClient.get('/employees', queryParameters: query);
    final rawList = payload['data'] as List<dynamic>? ?? const [];
    final employees = rawList
        .whereType<Map<String, dynamic>>()
        .map<Employee>(EmployeeModel.fromJson)
        .toList();

    final rawMeta = payload['meta'] as Map<String, dynamic>? ?? const {};
    final stats = EmployeeStatsModel.fromJson(rawMeta);

    return EmployeeListBundle(employees: employees, stats: stats);
  }

  @override
  Future<Employee> createEmployee(EmployeeUpsertInput input) async {
    final payload = await _apiClient.post(
      '/employees',
      body: EmployeeModel.inputToJson(input),
    );
    final data = payload['data'] as Map<String, dynamic>? ?? const {};
    return EmployeeModel.fromJson(data);
  }

  @override
  Future<Employee> updateEmployee(int id, EmployeeUpsertInput input) async {
    final payload = await _apiClient.patch(
      '/employees/$id',
      body: EmployeeModel.inputToJson(input),
    );
    final data = payload['data'] as Map<String, dynamic>? ?? const {};
    return EmployeeModel.fromJson(data);
  }

  @override
  Future<void> deleteEmployee(int id) async {
    await _apiClient.delete('/employees/$id');
  }

  @override
  Future<String> getNextEmployeeCode() async {
    final payload = await _apiClient.get('/employees/next-code');
    final data = payload['data'] as Map<String, dynamic>? ?? const {};
    return (data['employee_code'] ?? '').toString();
  }

  @override
  Future<bool> isEmailAvailable(String email, {int? ignoreId}) async {
    final query = <String, String>{
      'email': email.trim().toLowerCase(),
      if (ignoreId != null) 'ignore_id': '$ignoreId',
    };
    final payload = await _apiClient.get(
      '/employees/check-email',
      queryParameters: query,
    );
    final data = payload['data'] as Map<String, dynamic>? ?? const {};
    return (data['available'] as bool?) ?? true;
  }
}
