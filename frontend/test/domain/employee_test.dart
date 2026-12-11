import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_employee_app/features/employees/domain/entities/employee.dart';

void main() {
  final referenceDate = DateTime.utc(2026, 12, 10);

  Employee buildEmployee({
    required DateTime joinedAt,
    required EmployeeStatus status,
  }) {
    return Employee(
      id: 1,
      employeeCode: 'ZYL-1001',
      fullName: 'Aarav Sharma',
      email: 'aarav@zylu.co',
      department: 'Engineering',
      designation: 'Principal Engineer',
      joinedAt: joinedAt,
      status: status,
    );
  }

  group('Employee highlight business rule (> 5 years & active)', () {
    test('highlights active employee with 5 years and 1 day tenure', () {
      final employee = buildEmployee(
        joinedAt: DateTime.utc(2021, 12, 9),
        status: EmployeeStatus.active,
      );

      expect(employee.hasCompletedMoreThanFiveYears(asOf: referenceDate), isTrue);
      expect(employee.isHighlighted(asOf: referenceDate), isTrue);
    });

    test('does NOT highlight active employee with exactly 5 years tenure', () {
      final employee = buildEmployee(
        joinedAt: DateTime.utc(2021, 12, 10),
        status: EmployeeStatus.active,
      );

      expect(
        employee.hasCompletedMoreThanFiveYears(asOf: referenceDate),
        isFalse,
      );
      expect(employee.isHighlighted(asOf: referenceDate), isFalse);
    });

    test('does NOT highlight inactive employee even with 8+ years tenure', () {
      final employee = buildEmployee(
        joinedAt: DateTime.utc(2018, 1, 15),
        status: EmployeeStatus.inactive,
      );

      expect(employee.hasCompletedMoreThanFiveYears(asOf: referenceDate), isTrue);
      expect(employee.isHighlighted(asOf: referenceDate), isFalse);
    });

    test('handles leap-day join date safely across non-leap 5th year', () {
      final employee = buildEmployee(
        joinedAt: DateTime.utc(2020, 2, 29),
        status: EmployeeStatus.active,
      );

      expect(
        employee.isHighlighted(asOf: DateTime.utc(2025, 2, 28)),
        isFalse,
      );
      expect(
        employee.isHighlighted(asOf: DateTime.utc(2025, 3, 1)),
        isTrue,
      );
    });

    test('formats tenure label accurately', () {
      final veteran = buildEmployee(
        joinedAt: DateTime.utc(2020, 8, 10),
        status: EmployeeStatus.active,
      );
      final newcomer = buildEmployee(
        joinedAt: DateTime.utc(2026, 6, 10),
        status: EmployeeStatus.active,
      );

      expect(veteran.resolvedTenureLabel(asOf: referenceDate), '6 yrs 4 mos');
      expect(newcomer.resolvedTenureLabel(asOf: referenceDate), '6 mos');
    });
  });
}
