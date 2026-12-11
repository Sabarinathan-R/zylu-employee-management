# Architecture & Code Walkthrough Guide

This document explains how **Zylu Employee Management** applies **Clean Architecture** across both the **Laravel 13 (PHP 8.3+)** backend and the **Flutter (Dart 3.9+)** multi-platform client (**Web, iOS, Android**), keeping domain rules independent of frameworks, UI widgets, and database drivers.

---

## 1. High-Level System Design

```text
+-----------------------------------+        HTTP / JSON (/api/v1)        +-------------------------------------+
|   Flutter App (Web/iOS/Android)   | <---------------------------------> |          Laravel Backend            |
|                                   |                                     |                                     |
|  Presentation (UI + Cubit/BLoC)   |                                     |  Http (Controllers/Requests/Res)    |
|               |                   |                                     |                  |                  |
|               v                   |                                     |                  v                  |
|  Domain (Entities + UseCases +    |                                     |  Application (UseCases + DTOs +     |
|          Repository Interface)    |                                     |               Assembler)            |
|               ^                   |                                     |                  |                  |
|               |                   |                                     |                  v                  |
|  Data (Models + RemoteDataSource  |                                     |  Domain (Entities + TenurePolicy +  |
|        + Repository Impl)         |                                     |          Repository Interface)      |
|                                   |                                     |                  ^                  |
+-----------------------------------+                                     |                  |                  |
                                                                          |  Infrastructure (Eloquent + DB)     |
                                                                          +-------------------------------------+
```

---

## 2. Backend Clean Architecture (`backend/`)

Business logic lives outside Controllers and Eloquent models, following **Dependency Inversion** across four layers:

1. **Domain Layer (`app/Domain/Employee/`)** — *Pure PHP, zero Laravel dependencies*:
   - `Enums/EmployeeStatus.php`: Backed string enum (`active`, `inactive`).
   - `ValueObjects/TenureSummary.php`, `EmployeeSearchCriteria.php`, `PaginatedEmployees.php`: Immutable value objects for tenure calculations, search filters, and page results.
   - `Services/TenurePolicy.php`: Encapsulates the exact highlight & tenure rules:
     - Computes calendar tenure using `DateTimeImmutable::diff` between `joinedAt` and `asOfDate`.
     - Evaluates `isOverFiveYears = $joinedAt->modify('+5 years') < $asOfDate` (strictly greater than 5 calendar years, safely clamping `Feb 29` leap dates).
     - `isHighlighted(...)` returns `true` **only** when `$status === EmployeeStatus::ACTIVE` and `isOverFiveYears === true`.
   - `Entities/EmployeeEntity.php` & `Exceptions/EmployeeNotFoundException.php`: Domain entity and typed domain exception.
   - `Repositories/EmployeeRepositoryInterface.php`: Persistence contract (`search`, `paginate`, `all`, `findById`, `nextEmployeeCode`, `emailExists`, `save`, `delete`).

2. **Application Layer (`app/Application/Employee/`)** — *Orchestration & Use Cases*:
   - **DTOs**: `CreateEmployeeData`, `UpdateEmployeeData`, `EmployeeFilterData`, `EmployeeStatsData`, `EmployeeViewData`, `EmployeeListResult`.
   - **Services**: `EmployeeViewAssembler` computes directory/department headcounts, longest tenure label, and binds `TenurePolicy` output onto each view DTO.
   - **Use Cases**: `ListEmployeesUseCase`, `GetEmployeeUseCase`, `CreateEmployeeUseCase`, `UpdateEmployeeUseCase`, `DeleteEmployeeUseCase`, `GetNextEmployeeCodeUseCase`, `CheckEmailAvailabilityUseCase`.

3. **Infrastructure Layer (`app/Infrastructure/Persistence/Eloquent/`)** — *Database Adapters*:
   - `Models/EmployeeModel.php`: Thin Eloquent model mapped to the `employees` table.
   - `Repositories/EloquentEmployeeRepository.php`: Implements `EmployeeRepositoryInterface` with:
     - Relevance-ranked search ordering (full-name prefix → word prefix → name substring → metadata matches, then case-insensitive alphabetical `full_name` and `id` tie-break).
     - Case-insensitive email uniqueness lookups and sequential `ZYL-XXXX` code generation.
     - Canonical department normalization (`resolveCanonicalDepartment`) to prevent case-duplicate departments.
   - Bound in `app/Providers/AppServiceProvider.php` so SQLite can be swapped for MySQL via `.env` with zero changes to Domain or Application layers.

4. **Presentation Layer (`app/Http/`)** — *HTTP Transport*:
   - `Requests/Api/V1/*` (`ListEmployeesRequest`, `StoreEmployeeRequest`, `UpdateEmployeeRequest`, `Concerns/EmployeeValidationRules`): Validation & DTO mapping (`422` JSON responses).
   - `Resources/Api/V1/EmployeeResource.php`: Stable JSON response mapping `EmployeeViewData`.
   - `Controllers/Api/V1/EmployeeController.php`: Thin v1 REST controller delegating immediately to UseCases across the 8 `/api/v1` endpoints.

---

## 3. Frontend Clean Architecture (`frontend/`)

The Flutter client supports **Web, iOS, and Android** using feature-first Clean Architecture under `lib/features/employees/` plus shared infrastructure in `lib/core/`:

1. **Core (`lib/core/`)**:
   - `config/api_config.dart`: Platform-aware API base URL (`127.0.0.1:8000/api/v1` for Web/iOS/macOS, `10.0.2.2:8000/api/v1` for Android emulator) with `--dart-define=API_BASE_URL=...` override.
   - `error/exceptions.dart` & `error/failures.dart`: Typed API exceptions (`ValidationException`, etc.) mapped to domain `Failure` objects.
   - `network/api_client.dart`: HTTP client wrapper handling timeouts, JSON decoding, and validation error extraction.
   - `theme/app_theme.dart` & `theme/theme_cubit.dart`: Black-red executive Dark & Light Material 3 themes with `EmployeeHighlightTheme` tokens for green `High Experienced` badges/tenure text while keeping card surfaces neutral.
   - `widgets/`: Reusable custom widgets using `lucide_icons_flutter` — `ZyluLogo`, `ZyluLogoLoader`, `ZyluTextField`, `ZyluDropdownField`, `ZyluDatePickerField`, `ZyluPrimaryButton`, and `FadeInItem`.

2. **Domain Layer (`lib/features/employees/domain/`)**:
   - `entities/employee.dart`: Pure Dart `Employee`, `EmployeeStatus`, `EmployeeFilter`, `EmployeeViewMode`, `EmployeeStats`, `EmployeeListBundle`, `EmployeeUpsertInput`, and client-side `isHighlighted({DateTime? asOf})` matching the backend rule.
   - `repositories/employee_repository.dart`: Abstract contract matching all backend capabilities.
   - `usecases/`: `GetEmployees`, `CreateEmployee`, `UpdateEmployee`, `DeleteEmployee`, `GetNextEmployeeCode`, `CheckEmailAvailability`.

3. **Data Layer (`lib/features/employees/data/`)**:
   - `models/employee_model.dart`: JSON serialization/deserialization extending `Employee`.
   - `datasources/employee_remote_datasource.dart`: Communicates with `/api/v1/employees` endpoints via `ApiClient`.
   - `repositories/employee_repository_impl.dart`: Translates exceptions into typed `Failure` values.

4. **Presentation Layer (`lib/features/employees/presentation/`)**:
   - `bloc/employee_list_cubit.dart` & `employee_list_state.dart`: Manages search, status/department filters, `ConsoleSection` switching, Dark/Light theme hooks, desktop page navigation, mobile infinite scroll (`loadNextPage`), `fetchNextEmployeeCode`, and `checkEmailAvailable`.
   - `pages/employees_page.dart`: Adaptive layout built strictly with named widget classes (no `_build*` UI helpers):
     - **Web / Wide (`>= 900px`)**: `AppSidebar` + `EmployeeFilterToolbar` (with `ViewModeToggle` for Cards/List) + `EmployeePaginationBar` (numbered pages & per-page selector).
     - **Mobile (`< 900px`, iOS / Android)**: `MobileTopBar` + `MobileSectionNavBar` (`Dashboard`, `Team`, `Departments`) + single-row Search & Department toolbar + single-row pill `FilterChip` bar + `HighExperiencedSummaryBanner` (symmetric 2x2 grid) + card view + `ScrollPaginationFooter` with `ZyluLogoLoader`.
   - `widgets/`: `app_sidebar.dart`, `mobile_top_bar.dart`, `employee_stats_bar.dart`, `high_experienced_banner.dart`, `departments_overview_view.dart`, `employee_filter_toolbar.dart`, `employee_directory_states.dart`, `employee_card.dart`, `employee_list_row.dart`, `employee_pagination_bar.dart`, `employee_form_sheet.dart` (auto-fetched code, debounced duplicate email check, deduplicated Department dropdown), and `delete_employee_dialog.dart`.
