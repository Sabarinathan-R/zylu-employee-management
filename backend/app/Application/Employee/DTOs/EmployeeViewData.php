<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\ValueObjects\TenureSummary;

final readonly class EmployeeViewData
{
    public function __construct(
        public EmployeeEntity $employee,
        public TenureSummary $tenure,
        public bool $isHighlighted,
    ) {}
}
