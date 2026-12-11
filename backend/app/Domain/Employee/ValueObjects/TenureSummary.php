<?php

declare(strict_types=1);

namespace App\Domain\Employee\ValueObjects;

final readonly class TenureSummary
{
    public function __construct(
        public int $years,
        public int $months,
        public string $label,
        public bool $isOverFiveYears,
    ) {}
}
