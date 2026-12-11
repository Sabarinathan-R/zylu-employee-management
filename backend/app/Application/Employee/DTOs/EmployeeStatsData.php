<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

final readonly class EmployeeStatsData
{
    /**
     * @param  array<int, string>  $departments
     * @param  array<string, int>  $departmentCounts
     * @param  array<string, int>  $departmentActiveCounts
     * @param  array<string, int>  $departmentHighlightedCounts
     */
    public function __construct(
        public int $total,
        public int $activeCount,
        public int $inactiveCount,
        public int $highlightedCount,
        public int $filteredCount,
        public int $currentPage,
        public int $perPage,
        public int $lastPage,
        public bool $hasMore,
        public string $referenceDate,
        public string $longestTenureLabel = '—',
        public array $departments = [],
        public array $departmentCounts = [],
        public array $departmentActiveCounts = [],
        public array $departmentHighlightedCounts = [],
    ) {}
}
