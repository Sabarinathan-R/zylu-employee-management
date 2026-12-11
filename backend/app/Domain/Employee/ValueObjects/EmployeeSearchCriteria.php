<?php

declare(strict_types=1);

namespace App\Domain\Employee\ValueObjects;

use App\Domain\Employee\Enums\EmployeeStatus;
use DateTimeImmutable;

final readonly class EmployeeSearchCriteria
{
    public function __construct(
        public ?string $search = null,
        public ?EmployeeStatus $status = null,
        public ?string $department = null,
        public ?bool $highlighted = null,
        public ?DateTimeImmutable $highlightCutoffDate = null,
    ) {}
}
