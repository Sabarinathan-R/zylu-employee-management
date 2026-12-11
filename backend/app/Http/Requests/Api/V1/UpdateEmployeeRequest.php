<?php

declare(strict_types=1);

namespace App\Http\Requests\Api\V1;

use App\Application\Employee\DTOs\UpdateEmployeeData;
use App\Domain\Employee\Enums\EmployeeStatus;
use App\Http\Requests\Api\V1\Concerns\EmployeeValidationRules;
use DateTimeImmutable;
use Illuminate\Foundation\Http\FormRequest;

class UpdateEmployeeRequest extends FormRequest
{
    use EmployeeValidationRules;

    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('email') && is_string($this->input('email'))) {
            $this->merge([
                'email' => strtolower(trim($this->input('email'))),
            ]);
        }
    }

    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        $employeeId = (int) $this->route('employee');

        return $this->sharedEmployeeRules(isUpdate: true, ignoreId: $employeeId);
    }

    public function toDto(): UpdateEmployeeData
    {
        $validated = $this->validated();

        return new UpdateEmployeeData(
            employeeCode: isset($validated['employee_code'])
                ? trim((string) $validated['employee_code'])
                : null,
            fullName: isset($validated['full_name'])
                ? trim((string) $validated['full_name'])
                : null,
            email: isset($validated['email'])
                ? trim((string) $validated['email'])
                : null,
            department: isset($validated['department'])
                ? trim((string) $validated['department'])
                : null,
            designation: isset($validated['designation'])
                ? trim((string) $validated['designation'])
                : null,
            joinedAt: isset($validated['joined_at'])
                ? new DateTimeImmutable((string) $validated['joined_at'])
                : null,
            status: isset($validated['status'])
                ? EmployeeStatus::from((string) $validated['status'])
                : null,
        );
    }
}
