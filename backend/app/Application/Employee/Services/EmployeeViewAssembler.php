<?php

declare(strict_types=1);

namespace App\Application\Employee\Services;

use App\Application\Employee\DTOs\EmployeeViewData;
use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\Services\TenurePolicy;
use DateTimeImmutable;

final readonly class EmployeeViewAssembler
{
    public function __construct(private TenurePolicy $tenurePolicy) {}

    public function toViewData(
        EmployeeEntity $employee,
        ?DateTimeImmutable $asOf = null,
    ): EmployeeViewData {
        $tenure = $this->tenurePolicy->evaluateTenure($employee->joinedAt, $asOf);
        $isHighlighted = $this->tenurePolicy->isEligibleForHighlight(
            $employee->status,
            $employee->joinedAt,
            $asOf,
        );

        return new EmployeeViewData(
            employee: $employee,
            tenure: $tenure,
            isHighlighted: $isHighlighted,
        );
    }
}
