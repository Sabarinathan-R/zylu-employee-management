<?php

declare(strict_types=1);

namespace App\Http\Requests\Api\V1;

use App\Application\Employee\DTOs\CreateEmployeeData;
use App\Domain\Employee\Enums\EmployeeStatus;
use App\Http\Requests\Api\V1\Concerns\EmployeeValidationRules;
use DateTimeImmutable;
use Illuminate\Foundation\Http\FormRequest;

class StoreEmployeeRequest extends FormRequest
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
        return $this->sharedEmployeeRules(isUpdate: false);
    }

    public function toDto(): CreateEmployeeData
    {
        $validated = $this->validated();

        return new CreateEmployeeData(
            employeeCode: trim((string) $validated['employee_code']),
            fullName: trim((string) $validated['full_name']),
            email: trim((string) $validated['email']),
            department: trim((string) $validated['department']),
            designation: trim((string) $validated['designation']),
            joinedAt: new DateTimeImmutable((string) $validated['joined_at']),
            status: EmployeeStatus::from((string) $validated['status']),
        );
    }
}
