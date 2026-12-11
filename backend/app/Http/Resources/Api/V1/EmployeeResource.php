<?php

declare(strict_types=1);

namespace App\Http\Resources\Api\V1;

use App\Application\Employee\DTOs\EmployeeViewData;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property-read EmployeeViewData $resource
 */
class EmployeeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $employee = $this->resource->employee;
        $tenure = $this->resource->tenure;

        return [
            'id' => $employee->id,
            'employee_code' => $employee->employeeCode,
            'full_name' => $employee->fullName,
            'email' => $employee->email,
            'department' => $employee->department,
            'designation' => $employee->designation,
            'joined_at' => $employee->joinedAt->format('Y-m-d'),
            'status' => $employee->status->value,
            'tenure_years' => $tenure->years,
            'tenure_months' => $tenure->months,
            'tenure_label' => $tenure->label,
            'is_highlighted' => $this->resource->isHighlighted,
        ];
    }
}
