<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Infrastructure\Persistence\Eloquent\Models\EmployeeModel;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_health_endpoint_returns_ok(): void
    {
        $this->getJson('/api/v1/health')
            ->assertOk()
            ->assertJson([
                'status' => 'ok',
                'service' => 'zylu-employee-api',
            ]);
    }

    public function test_lists_employees_with_accurate_highlight_and_meta_counts(): void
    {
        $this->seed();

        $response = $this->getJson('/api/v1/employees?per_page=100')
            ->assertOk()
            ->assertJsonStructure([
                'data' => [
                    '*' => [
                        'id',
                        'employee_code',
                        'full_name',
                        'email',
                        'department',
                        'designation',
                        'joined_at',
                        'status',
                        'tenure_years',
                        'tenure_months',
                        'tenure_label',
                        'is_highlighted',
                    ],
                ],
                'meta' => [
                    'total',
                    'active_count',
                    'inactive_count',
                    'highlighted_count',
                    'filtered_count',
                    'current_page',
                    'per_page',
                    'last_page',
                    'has_more',
                    'reference_date',
                    'longest_tenure_label',
                    'departments',
                    'department_counts',
                    'department_active_counts',
                    'department_highlighted_counts',
                ],
            ]);

        $response->assertJsonPath('meta.total', 150);
        $response->assertJsonPath('meta.last_page', 2);
        $response->assertJsonCount(100, 'data');

        $names = collect($response->json('data'))->pluck('full_name')->all();
        $sortedNames = $names;
        sort($sortedNames, SORT_NATURAL | SORT_FLAG_CASE);
        $this->assertSame($sortedNames, $names);

        $boundaryResponse = $this->getJson('/api/v1/employees?search=ZYL-100')->assertOk();
        $items = collect($boundaryResponse->json('data'))->keyBy('employee_code');

        // Active & 5 yrs + 1 day -> highlighted
        $this->assertTrue($items->get('ZYL-1003')['is_highlighted']);
        // Active & exact 5 yrs -> NOT highlighted
        $this->assertFalse($items->get('ZYL-1004')['is_highlighted']);
        // Inactive & 8+ yrs -> NOT highlighted
        $this->assertFalse($items->get('ZYL-1005')['is_highlighted']);
    }

    public function test_filters_highlighted_department_and_searches_employees(): void
    {
        $this->seed();

        $highlighted = $this->getJson('/api/v1/employees?highlighted=true&per_page=12')
            ->assertOk()
            ->assertJsonCount(12, 'data');
        $this->assertGreaterThan(12, $highlighted->json('meta.filtered_count'));

        $this->getJson('/api/v1/employees?search=Karthik')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.employee_code', 'ZYL-1003');

        $engineering = $this->getJson('/api/v1/employees?department=Engineering&per_page=50')
            ->assertOk();
        $this->assertGreaterThan(10, $engineering->json('meta.filtered_count'));
    }

    public function test_paginates_over_150_employees_accurately(): void
    {
        $today = CarbonImmutable::today();
        $rows = [];
        for ($i = 1; $i <= 150; $i++) {
            $isVeteran = $i <= 60;
            $rows[] = [
                'employee_code' => sprintf('BULK-%04d', $i),
                'full_name' => sprintf('Employee %03d', $i),
                'email' => sprintf('employee.%03d@zylu.co', $i),
                'department' => $i % 2 === 0 ? 'Engineering' : 'Product',
                'designation' => 'Specialist',
                'joined_at' => ($isVeteran
                    ? $today->subYears(6)
                    : $today->subYears(2)
                )->format('Y-m-d'),
                'status' => $i % 10 === 0 ? 'inactive' : 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ];
        }
        EmployeeModel::query()->insert($rows);

        $page1 = $this->getJson('/api/v1/employees?page=1&per_page=12')
            ->assertOk()
            ->assertJsonCount(12, 'data')
            ->assertJsonPath('meta.total', 150)
            ->assertJsonPath('meta.filtered_count', 150)
            ->assertJsonPath('meta.current_page', 1)
            ->assertJsonPath('meta.per_page', 12)
            ->assertJsonPath('meta.last_page', 13)
            ->assertJsonPath('meta.has_more', true);

        $this->assertSame('Employee 001', $page1->json('data.0.full_name'));

        $page13 = $this->getJson('/api/v1/employees?page=13&per_page=12')
            ->assertOk()
            ->assertJsonCount(6, 'data')
            ->assertJsonPath('meta.current_page', 13)
            ->assertJsonPath('meta.last_page', 13)
            ->assertJsonPath('meta.has_more', false);

        $this->assertSame('Employee 150', $page13->json('data.5.full_name'));
    }

    public function test_creates_updates_and_deletes_employee(): void
    {
        $today = CarbonImmutable::today();

        $createResponse = $this->postJson('/api/v1/employees', [
            'employee_code' => 'ZYL-2001',
            'full_name' => 'Rohan Verma',
            'email' => 'rohan.verma@zylu.co',
            'department' => 'Engineering',
            'designation' => 'Staff Engineer',
            'joined_at' => $today->subYears(6)->format('Y-m-d'),
            'status' => 'active',
        ])
            ->assertCreated()
            ->assertJsonPath('data.is_highlighted', true);

        $id = $createResponse->json('data.id');

        $this->patchJson("/api/v1/employees/{$id}", [
            'status' => 'inactive',
        ])
            ->assertOk()
            ->assertJsonPath('data.status', 'inactive')
            ->assertJsonPath('data.is_highlighted', false);

        $this->deleteJson("/api/v1/employees/{$id}")
            ->assertOk();

        $this->getJson("/api/v1/employees/{$id}")
            ->assertNotFound();
    }

    public function test_validates_required_fields_and_future_join_date(): void
    {
        $this->postJson('/api/v1/employees', [
            'employee_code' => '',
            'email' => 'not-an-email',
            'joined_at' => CarbonImmutable::tomorrow()->format('Y-m-d'),
            'status' => 'unknown',
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'employee_code',
                'full_name',
                'email',
                'department',
                'designation',
                'joined_at',
                'status',
            ]);
    }

    public function test_auto_generates_next_employee_code(): void
    {
        $this->getJson('/api/v1/employees/next-code')
            ->assertOk()
            ->assertJsonPath('data.employee_code', 'ZYL-1001');

        $this->seed();

        $this->getJson('/api/v1/employees/next-code')
            ->assertOk()
            ->assertJsonPath('data.employee_code', 'ZYL-1151');
    }

    public function test_checks_email_availability_case_insensitively(): void
    {
        $this->seed();

        $this->getJson('/api/v1/employees/check-email?email=AARAV.GOWDA@zylu.co')
            ->assertOk()
            ->assertJsonPath('data.available', false);

        $this->getJson('/api/v1/employees/check-email?email=AARAV.GOWDA@zylu.co&ignore_id=1')
            ->assertOk()
            ->assertJsonPath('data.available', true);

        $this->getJson('/api/v1/employees/check-email?email=fresh.joiner@zylu.co')
            ->assertOk()
            ->assertJsonPath('data.available', true);
    }

    public function test_ranks_name_prefix_matches_before_substring_matches_when_searching(): void
    {
        $today = CarbonImmutable::today();

        EmployeeModel::query()->insert([
            [
                'employee_code' => 'ZYL-9001',
                'full_name' => 'Aarav Kulkarni',
                'email' => 'aarav.k@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Deployment Lead',
                'joined_at' => $today->subYears(2)->format('Y-m-d'),
                'status' => 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'employee_code' => 'ZYL-9002',
                'full_name' => 'Ishaan Menon',
                'email' => 'ishaan.menon@zylu.co',
                'department' => 'Product',
                'designation' => 'Product Manager',
                'joined_at' => $today->subYears(3)->format('Y-m-d'),
                'status' => 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'employee_code' => 'ZYL-9003',
                'full_name' => 'Meera Nair',
                'email' => 'meera.nair@zylu.co',
                'department' => 'Design',
                'designation' => 'Lead Designer',
                'joined_at' => $today->subYears(4)->format('Y-m-d'),
                'status' => 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'employee_code' => 'ZYL-9004',
                'full_name' => 'Ramesh Rao',
                'email' => 'ramesh.rao@zylu.co',
                'department' => 'QA',
                'designation' => 'QA Lead',
                'joined_at' => $today->subYears(2)->format('Y-m-d'),
                'status' => 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);

        $response = $this->getJson('/api/v1/employees?search=me')
            ->assertOk()
            ->assertJsonCount(4, 'data');

        $names = collect($response->json('data'))->pluck('full_name')->all();
        $this->assertSame([
            'Meera Nair',
            'Ishaan Menon',
            'Ramesh Rao',
            'Aarav Kulkarni',
        ], $names);
    }

    public function test_normalizes_department_casing_to_prevent_duplicate_departments(): void
    {
        $this->seed();

        $this->postJson('/api/v1/employees', [
            'employee_code' => 'ZYL-9901',
            'full_name' => 'Divya Hegde',
            'email' => 'divya.hegde.9901@zylu.co',
            'department' => 'engineering',
            'designation' => 'Backend Engineer',
            'joined_at' => CarbonImmutable::today()->subYears(2)->format('Y-m-d'),
            'status' => 'active',
        ])
            ->assertCreated()
            ->assertJsonPath('data.department', 'Engineering');
    }
}
