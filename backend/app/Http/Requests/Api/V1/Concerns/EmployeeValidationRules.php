<?php

declare(strict_types=1);

namespace App\Http\Requests\Api\V1\Concerns;

use App\Domain\Employee\Enums\EmployeeStatus;
use Illuminate\Validation\Rule;

trait EmployeeValidationRules
{
    /**
     * @return array<string, array<int, mixed>>
     */
    protected function sharedEmployeeRules(bool $isUpdate, ?int $ignoreId = null): array
    {
        $presence = $isUpdate ? 'sometimes' : 'required';

        $codeUnique = Rule::unique('employees', 'employee_code');
        $emailUnique = Rule::unique('employees', 'email');

        if ($ignoreId !== null) {
            $codeUnique = $codeUnique->ignore($ignoreId);
            $emailUnique = $emailUnique->ignore($ignoreId);
        }

        return [
            'employee_code' => [$presence, 'string', 'max:20', $codeUnique],
            'full_name' => [$presence, 'string', 'max:120'],
            'email' => [$presence, 'email', 'max:160', $emailUnique],
            'department' => [$presence, 'string', 'max:80'],
            'designation' => [$presence, 'string', 'max:80'],
            'joined_at' => [$presence, 'date_format:Y-m-d', 'before_or_equal:today'],
            'status' => [$presence, Rule::enum(EmployeeStatus::class)],
        ];
    }
}
