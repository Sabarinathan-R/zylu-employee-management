# Zylu Employee Management — Product & Technical Specification

> **Approach**: Specification-Driven Development (SDD) with Clean Architecture across Laravel (PHP 8.x + SQLite) and Flutter (Dart 3.x).

---

## 1. Overview & Goal

Build a full-stack **Employee Management** application for Zylu that displays all employees and visually highlights employees who are **active** and have completed **more than 5 years** with the organization in **green**.

This specification is the single source of truth for domain rules, database schema, REST API contracts, Clean Architecture boundaries, UI behavior, and automated verification.

---

## 2. Domain Rules & Edge Cases

### 2.1 Long-Tenure Highlight Rule (Core Business Rule)

An employee **MUST** be highlighted in green (`is_highlighted = true`) if and only if **both** conditions hold on the reference date (`today` in UTC/local date):

1. **Active Status**: `status === 'active'`
2. **Completed Strictly More Than 5 Years**: `joined_at` is strictly earlier than `reference_date - 5 calendar years` (equivalently, `joined_at.addYears(5) < reference_date`).

#### Boundary Truth Table

Assume `reference_date = 2026-12-10`:

| `joined_at` | `status` | Completed Tenure | `is_highlighted` | Reason |
| --- | --- | --- | --- | --- |
| `2021-12-09` | `active` | 5 years, 1 day | `true` (Green) | Active & strictly > 5 years |
| `2021-12-10` | `active` | Exactly 5 years, 0 days | `false` (Default) | Exactly 5 years is **not** > 5 years |
| `2023-04-15` | `active` | 3 years, 7 months | `false` (Default) | Active, <= 5 years |
| `2018-02-01` | `inactive` | 8 years, 10 months | `false` (Default/Muted) | > 5 years, but inactive |
| `2024-06-01` | `inactive` | 2 years, 6 months | `false` (Default/Muted) | Inactive & <= 5 years |

### 2.2 Tenure Display Formatting

- Compute completed calendar `years` and remaining `months` between `joined_at` and `reference_date`.
- Format human-readable label:
  - `< 1 year`: e.g. `"8 mos"` or `"< 1 mo"`
  - `>= 1 year` and `0 months`: e.g. `"5 yrs"` / `"1 yr"`
  - `>= 1 year` and `> 0 months`: e.g. `"6 yrs 4 mos"`

---

## 3. Data Model (`employees`)

Database engine: **SQLite** (zero external server / zero XAMPP setup, ACID-compliant, portable, production-grade migrations). Easily swappable to PostgreSQL/MySQL via `.env` and `EmployeeRepositoryInterface`.

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `id` | `INTEGER` | PK, Auto-increment | |
| `employee_code` | `VARCHAR(20)` | Unique, Not Null | e.g., `ZYL-1001` |
| `full_name` | `VARCHAR(120)` | Not Null | |
| `email` | `VARCHAR(160)` | Unique, Not Null | |
| `department` | `VARCHAR(80)` | Not Null | e.g., `Engineering`, `Product` |
| `designation` | `VARCHAR(80)` | Not Null | e.g., `Senior Backend Engineer` |
| `joined_at` | `DATE` | Not Null | ISO `YYYY-MM-DD`, `<= today` |
| `status` | `VARCHAR(20)` | Not Null, Default `'active'` | `'active'` or `'inactive'` |
| `created_at` | `TIMESTAMP` | Nullable | |
| `updated_at` | `TIMESTAMP` | Nullable | |

---

## 4. REST API Contract (`/api/v1`)

All responses use `application/json`. Dates use ISO-8601 `YYYY-MM-DD`.

### 4.1 `GET /api/v1/health`
Returns service readiness:
```json
{
  "status": "ok",
  "service": "zylu-employee-api"
}
```

### 4.2 `GET /api/v1/employees`
Lists employees ordered alphabetically by `full_name`, with optional filters and SQL pagination:
- `search` (string, optional): Case-insensitive substring match across `full_name`, `email`, `employee_code`, `department`, `designation`.
- `status` (`all` | `active` | `inactive`, optional, default `all`).
- `department` (string, optional): Case-insensitive exact match on `department`.
- `highlighted` (`true` | `false`, optional): Filters strictly on `is_highlighted`.
- `page` (integer, optional, min `1`, default `1`).
- `per_page` (integer, optional, min `1`, max `100`, default `12`).

**Response (`200 OK`)**:
```json
{
  "data": [
    {
      "id": 1,
      "employee_code": "ZYL-1001",
      "full_name": "Aarav Sharma",
      "email": "aarav.sharma@zylu.co",
      "department": "Engineering",
      "designation": "Principal Architect",
      "joined_at": "2019-03-15",
      "status": "active",
      "tenure_years": 7,
      "tenure_months": 8,
      "tenure_label": "7 yrs 8 mos",
      "is_highlighted": true
    }
  ],
  "meta": {
    "total": 150,
    "active_count": 134,
    "inactive_count": 16,
    "highlighted_count": 46,
    "filtered_count": 150,
    "current_page": 1,
    "per_page": 12,
    "last_page": 13,
    "has_more": true,
    "reference_date": "2026-12-10",
    "longest_tenure_label": "7 yrs 8 mos",
    "departments": ["AI Systems", "Design", "Engineering", "Mobile", "People Ops", "Platform", "Product", "QA"],
    "department_counts": { "Engineering": 4 },
    "department_active_counts": { "Engineering": 3 },
    "department_highlighted_counts": { "Engineering": 2 }
  }
}
```

### 4.3 `POST /api/v1/employees`
Creates a new employee.
- Validations:
  - `employee_code`: required, string, max 20, unique
  - `full_name`: required, string, max 120
  - `email`: required, email, max 160, unique
  - `department`: required, string, max 80
  - `designation`: required, string, max 80
  - `joined_at`: required, date `Y-m-d`, `before_or_equal:today`
  - `status`: required, `in:active,inactive`
- Returns `201 Created` with `{ "data": { ...employee } }`, or `422 Unprocessable Entity` with validation errors.

### 4.4 `GET /api/v1/employees/{id}`
Returns `{ "data": { ...employee } }` (`200 OK`) or `404 Not Found`.

### 4.5 `PATCH /api/v1/employees/{id}` (and `PUT`)
Updates partial/full employee fields with unique checks ignoring current `{id}`. Returns `200 OK` with updated resource.

### 4.6 `DELETE /api/v1/employees/{id}`
Deletes an employee record. Returns `200 OK` with `{ "message": "Employee deleted successfully." }` or `404 Not Found`.

### 4.7 `GET /api/v1/employees/next-code`
Returns the next sequential employee code (`ZYL-XXXX`):
```json
{
  "data": {
    "employee_code": "ZYL-1151"
  }
}
```

### 4.8 `GET /api/v1/employees/check-email`
Checks whether an email is available (case-insensitive), supporting optional `?ignore_id={id}` during edits:
```json
{
  "data": {
    "email": "priya.murthy@zylu.co",
    "available": true
  }
}
```

---

## 5. Architecture Specification (Clean Architecture)

### 5.1 Backend (Laravel 12, PHP 8.x)
Strict inward dependency rule:
- **Domain (`app/Domain/Employee`)**:
  - `Enums/EmployeeStatus.php` (`active`, `inactive`)
  - `Entities/EmployeeEntity.php` (immutable domain entity)
  - `ValueObjects/TenureSummary.php` (`years`, `months`, `label`, `isOverFiveYears`)
  - `Services/TenurePolicy.php` (pure domain logic calculating tenure & highlight eligibility with zero Laravel dependencies)
  - `Repositories/EmployeeRepositoryInterface.php` (port/contract)
  - `Exceptions/EmployeeNotFoundException.php`
- **Application (`app/Application/Employee`)**:
  - `DTOs/EmployeeFilterData.php`, `DTOs/CreateEmployeeData.php`, `DTOs/UpdateEmployeeData.php`, `DTOs/EmployeeListResult.php`, `DTOs/EmployeeStatsData.php`
  - `UseCases/ListEmployeesUseCase.php`
  - `UseCases/GetEmployeeUseCase.php`
  - `UseCases/CreateEmployeeUseCase.php`
  - `UseCases/UpdateEmployeeUseCase.php`
  - `UseCases/DeleteEmployeeUseCase.php`
- **Infrastructure (`app/Infrastructure/Persistence/Eloquent`)**:
  - `Models/EmployeeModel.php` (Eloquent ORM model)
  - `Repositories/EloquentEmployeeRepository.php` (implements `EmployeeRepositoryInterface`, maps Model <-> Entity)
  - Bound in `AppServiceProvider` via dependency injection.
- **Presentation (`app/Http`)**:
  - `Controllers/Api/V1/EmployeeController.php` (thin controller delegating to UseCases)
  - `Requests/Api/V1/StoreEmployeeRequest.php`, `UpdateEmployeeRequest.php`, `ListEmployeesRequest.php`
  - `Resources/Api/V1/EmployeeResource.php`

### 5.2 Frontend (Flutter, Dart 3.x)
Feature-first Clean Architecture (`lib/core` + `lib/features/employees`):
- **Core (`lib/core`)**:
  - `config/api_config.dart` (platform-aware base URL with `--dart-define=API_BASE_URL` override)
  - `error/failures.dart` & `error/exceptions.dart`
  - `network/api_client.dart` (typed HTTP wrapper with timeout & error mapping)
  - `theme/app_theme.dart` (Material 3 design tokens including dedicated green highlight palette)
- **Domain (`lib/features/employees/domain`)**:
  - `entities/employee.dart` (`Employee`, `EmployeeStatus`, `EmployeeStats`, `EmployeeListBundle`, and pure `isEligibleForHighlight(DateTime asOf)` rule)
  - `repositories/employee_repository.dart` (abstract contract)
  - `usecases/` (`get_employees.dart`, `create_employee.dart`, `update_employee.dart`, `delete_employee.dart`)
- **Data (`lib/features/employees/data`)**:
  - `models/employee_model.dart` (JSON serialization/deserialization)
  - `datasources/employee_remote_datasource.dart`
  - `repositories/employee_repository_impl.dart`
- **Presentation (`lib/features/employees/presentation`)**:
  - `bloc/employee_list_cubit.dart` & `employee_list_state.dart`
  - `pages/employees_page.dart`
  - `widgets/employee_card.dart` (distinctive green highlight card/badge for active + >5 yrs)
  - `widgets/employee_stats_bar.dart`
  - `widgets/employee_form_sheet.dart` (create / edit employee modal)

---

## 6. UI/UX Requirements

1. **Green Highlighting**:
   - Employees with `status == active` and `> 5 years` tenure MUST be highlighted in green via a prominent `"High Experienced"` green badge (`#064E3B` / `#34D399` in Dark Mode, `#D1FAE5` / `#065F46` in Light Mode with `#10B981` border) and green tenure indicator, while keeping card backgrounds consistent with the Black-Red executive theme.
   - Active employees with `<= 5 years` tenure display an `"Active"` badge on the neutral card surface.
   - Inactive employees (even if tenure `> 5 years`) MUST NOT be highlighted in green; they display a muted card with an `"Inactive"` badge.
2. **Interactive Controls**:
   - Search bar (live debounced filter).
   - Department-wise filtering (sidebar navigation list with per-department counts on Web/Desktop + Department dropdown in toolbar).
   - Card / List view mode toggle with smooth fade-in transitions.
   - Adaptive pagination: numbered page pagination (`EmployeePaginationBar` with page-size selector) on Web/Desktop, and infinite scroll-based pagination (`ScrollPaginationFooter`) on Mobile.
   - Filter views/chips: `All`, `High Experienced`, `Active`, `Inactive`.
   - Summary KPI cards showing counts (`Total Workforce`, `High Experienced`, `Active Staff`, `Inactive`).
   - Add / Edit / Toggle Status / Delete actions so evaluators can immediately verify boundary conditions.
   - Pull-to-refresh & Retry state when backend is unreachable.

---

## 7. Verification Plan

1. **Backend Automated Tests (`php artisan test`)**:
   - Unit tests for `TenurePolicy` covering exact 5-year boundary, 5 years + 1 day, leap-year joins (`2020-02-29`), future/recent joins, and inactive status override.
   - Feature tests for `/api/v1/employees` (`GET` list + filters + meta counts, `POST` create + validation `422`, `PATCH` update, `DELETE` remove, `404` handling).
2. **Frontend Automated Tests (`flutter test`)**:
   - Unit tests for `Employee` domain highlight & tenure calculation logic.
   - Unit tests for `EmployeeListCubit` state transitions and filtering.
   - Widget tests verifying green highlight rendering ONLY for active employees with > 5 years tenure (and verifying inactive > 5 years and active = 5 years do NOT render highlighted).
3. **End-to-End Smoke Verification**:
   - Start Laravel API (`php artisan serve`), run real HTTP requests against seeded SQLite DB, and verify Flutter builds/analyzes (`flutter analyze`) cleanly.
