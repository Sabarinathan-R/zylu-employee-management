# Zylu Employee Management (Laravel + Flutter)

A full-stack Employee Management application built using a **Specification-Driven Development** workflow and **Clean Architecture** across a **Laravel 13 (PHP 8.3+)** REST API and a **Flutter (Dart 3.9+ / BLoC-Cubit)** multi-platform client (**Web, iOS, Android**).

Active employees who have completed **more than 5 years** with Zylu are automatically identified by the domain layer and highlighted with a **green `High Experienced` badge** and tenure indicator.

---

## Quick Overview for Evaluators

### Backend — Laravel 13 + PHP 8.3+ (Zero XAMPP Needed)
- **Clean Architecture**: Strictly layered into `Domain` (entities, enums, `TenurePolicy`, repository contract), `Application` (DTOs, use cases, stats assembler), `Infrastructure` (Eloquent persistence), and thin `Http/Api/V1` controllers, form requests, and API resources.
- **Database**: Zero-config **SQLite** (`backend/database/database.sqlite`) seeded with **150 employees** across 8 departments (including boundary cases around the exact 5-year rule and inactive tenured staff). *Optional MySQL config below.*
- **Smart API Features**:
  - **Relevance-ranked search**: Name prefix matches (`Meera`) rank before word-prefix (`Ishaan Menon`), substring (`Ramesh`), and email/department/role matches, sorted alphabetically within each tier.
  - **Server-side pagination & stats**: Handles 150+ records cleanly with `meta` headcounts, department breakdowns, and longest tenure.
  - **Form safeguards**: Auto-generated employee codes (`GET /api/v1/employees/next-code`), live case-insensitive email duplicate checks (`GET /api/v1/employees/check-email`), and canonical department normalization on save.

### Frontend — Flutter (Web, iOS, Android)
- **Clean Architecture + BLoC**: `domain` (entities, use cases, repository port) → `data` (API client, models, remote datasource) → `presentation` (`EmployeeListCubit`, pages, and modular custom UI widgets).
- **Design System**: Black & crimson executive palette (Dark & Light modes), custom Zylu logo & branded `ZyluLogoLoader`, `lucide_icons_flutter` throughout, and reusable named widgets (`ZyluTextField`, `ZyluDropdownField`, `ZyluDatePickerField`, `ZyluPrimaryButton`).
- **Adaptive Platform UX**:
  - **Flutter Web / Wide (`>= 900px`)**: Collapsible/executive sidebar (`Employee Directory`, `High Experienced`, `Departments`), Cards/List toggle, and numbered page pagination.
  - **iOS & Android (`< 900px`)**: Compact top bar, bottom tabs (`Dashboard`, `Team`, `Departments`), single-row Search + Department filter, pill-rounded horizontal status chips, aligned 2x2 `Tenure Recognition` banner, card view, and smooth infinite-scroll pagination.

---

## Core Business Rule

An employee receives the green **High Experienced** highlight (`is_highlighted = true`) **if and only if**:
1. `status === 'active'`
2. `joined_at + 5 calendar years < today` (strictly **more than 5 years**; exact 5-year anniversaries and `inactive` employees are **not** highlighted).

Enforced identically in both [TenurePolicy.php](backend/app/Domain/Employee/Services/TenurePolicy.php) and [employee.dart](frontend/lib/features/employees/domain/entities/employee.dart), with leap-day (`Feb 29`) clamping tested on both stacks.

---

## Project Structure

```text
zylu-employee-management/
├── SPEC.md                 # Specification, business rules, DB schema, REST API contract
├── ARCHITECTURE.md         # Clean Architecture layers & design decisions
├── README.md               # Evaluator & setup guide
├── backend/                # Laravel 13 REST API (Clean Architecture + SQLite)
│   ├── app/
│   │   ├── Domain/Employee/           # EmployeeEntity, Status enum, TenurePolicy, Repository port
│   │   ├── Application/Employee/      # UseCases, DTOs, Stats/ViewAssembler
│   │   ├── Infrastructure/Persistence/# EloquentEmployeeRepository & Model
│   │   └── Http/                      # V1 Controllers, FormRequests, Resources
│   ├── database/seeders/              # 150 Bengaluru-based employees + 5-yr boundary cases
│   └── tests/                         # TenurePolicyTest & EmployeeApiTest (PHPUnit)
└── frontend/               # Flutter App (Web, iOS, Android)
    ├── lib/
    │   ├── core/                      # ApiConfig, ApiClient, AppTheme, reusable Zylu widgets
    │   └── features/employees/        # Clean Architecture (domain / data / presentation)
    ├── android/ & ios/ & web/         # Verified Android, iOS (CocoaPods Podfile), and Web targets
    └── test/                          # Domain, Cubit, and Responsive Widget tests
```

---

## Prerequisites

- **PHP 8.3+** (with `pdo_sqlite` / `sqlite3` enabled — runs via built-in `php artisan serve`, no XAMPP required)
- **Composer 2.x**
- **Flutter SDK 3.x** (Dart `^3.9.2`)
- **Xcode + CocoaPods** *(only if running on iOS Simulator)* / **Android Studio SDK** *(only if running on Android Emulator)*

---

## Quick Start

### 1. Start the Backend API (`http://127.0.0.1:8000`)

```bash
cd backend
cp .env.example .env            # Skip if .env already exists
composer install
php artisan key:generate
touch database/database.sqlite
php artisan migrate --seed      # Creates schema & seeds 150 employees
php artisan serve               # Serves API at http://127.0.0.1:8000
```

Quick check:
```bash
curl http://127.0.0.1:8000/api/v1/health
```

### 2. Run the Flutter Frontend (Web, iOS, Android)

In a second terminal:

```bash
cd frontend
flutter pub get
```

Launch on your target platform:

| Platform | Command | Notes |
| --- | --- | --- |
| **Flutter Web** | `flutter run -d chrome` | Connects to `http://127.0.0.1:8000/api/v1` |
| **iOS Simulator** | `cd ios && pod install && cd .. && flutter run -d ios` | Connects to `http://127.0.0.1:8000/api/v1` |
| **Android Emulator** | `flutter run -d android` | Auto-maps `10.0.2.2:8000/api/v1` |
| **Custom API URL** | `flutter run --dart-define=API_BASE_URL=http://<host>:8000/api/v1` | Override for physical devices |

---

## Switching to MySQL (Optional)

SQLite is enabled by default for zero-config evaluation. To use MySQL instead, update `backend/.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=zylu_employees
DB_USERNAME=root
DB_PASSWORD=your_password
```

Create the `zylu_employees` database, then run:

```bash
cd backend
php artisan migrate --seed
```

---

## API Endpoints (`/api/v1`) — 8 Routes

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/api/v1/health` | Service health check |
| `GET` | `/api/v1/employees` | List paginated employees (`page`, `per_page`, `search`, `department`, `status`, `highlighted`) + `meta` stats |
| `GET` | `/api/v1/employees/next-code` | Auto-fetch next `ZYL-XXXX` employee code |
| `GET` | `/api/v1/employees/check-email` | Live duplicate email check (`email`, optional `ignore_id`) |
| `POST` | `/api/v1/employees` | Create a new employee (with canonical department & validation) |
| `GET` | `/api/v1/employees/{employee}` | Fetch single employee details |
| `PUT` / `PATCH` | `/api/v1/employees/{employee}` | Update employee details or active/inactive status |
| `DELETE` | `/api/v1/employees/{employee}` | Delete an employee |

---

## Verification & Checks

All automated checks and platform builds were run and verified cleanly:

### Backend (`cd backend`)
```bash
php artisan test
```
- **17 tests, 1,297 assertions passed** (`TenurePolicyTest` + `EmployeeApiTest`: 5-year/leap-year boundaries, 150-employee pagination, ranked search ordering, CRUD, validation, `next-code`, `check-email`, department casing normalization).

### Frontend (`cd frontend`)
```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
```
- **`flutter analyze`**: `No issues found`
- **`flutter test`**: **20 tests passed** across domain tenure rules, `EmployeeListCubit`, wide Web/Desktop sidebar & table list/card layouts, `320px` & `390x844` mobile layouts, safe-area alignment, smooth scroll pagination, `ZyluLogoLoader`, dark/light toggle, auto-code fetch, duplicate email warning, and department dropdown selection.
- **Platforms checked**: Flutter Web (`flutter build web` clean), iOS (`ios/Podfile` + `Pods` generated via CocoaPods), and Android (`android/` Gradle project configured).
