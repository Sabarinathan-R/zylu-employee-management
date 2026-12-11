<?php

declare(strict_types=1);

namespace App\Http\Requests\Api\V1;

use App\Application\Employee\DTOs\EmployeeFilterData;
use App\Domain\Employee\Enums\EmployeeStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class ListEmployeesRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            'search' => ['nullable', 'string', 'max:120'],
            'status' => ['nullable', Rule::in(['all', 'active', 'inactive'])],
            'highlighted' => ['nullable', Rule::in(['true', 'false', '1', '0'])],
            'department' => ['nullable', 'string', 'max:80'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ];
    }

    public function toDto(): EmployeeFilterData
    {
        $statusParam = $this->validated('status');
        $status = match ($statusParam) {
            'active' => EmployeeStatus::ACTIVE,
            'inactive' => EmployeeStatus::INACTIVE,
            default => null,
        };

        $highlightedParam = $this->validated('highlighted');
        $highlighted = match ($highlightedParam) {
            'true', '1' => true,
            'false', '0' => false,
            default => null,
        };

        $departmentParam = $this->validated('department');
        $page = $this->validated('page');
        $perPage = $this->validated('per_page');

        return new EmployeeFilterData(
            search: $this->validated('search'),
            status: $status,
            highlighted: $highlighted,
            department: is_string($departmentParam) && trim($departmentParam) !== ''
                ? trim($departmentParam)
                : null,
            page: $page !== null ? (int) $page : 1,
            perPage: $perPage !== null ? (int) $perPage : EmployeeFilterData::DEFAULT_PER_PAGE,
        );
    }
}
