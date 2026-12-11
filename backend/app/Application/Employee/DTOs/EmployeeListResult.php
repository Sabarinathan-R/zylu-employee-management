<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

final readonly class EmployeeListResult
{
    /**
     * @param  array<int, EmployeeViewData>  $items
     */
    public function __construct(
        public array $items,
        public EmployeeStatsData $stats,
    ) {}
}
