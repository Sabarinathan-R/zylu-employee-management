<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Application\Employee\DTOs\EmployeeFilterData;
use App\Application\Employee\DTOs\EmployeeListResult;
use App\Application\Employee\DTOs\EmployeeStatsData;
use App\Application\Employee\Services\EmployeeViewAssembler;
use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;
use App\Domain\Employee\Services\TenurePolicy;
use App\Domain\Employee\ValueObjects\EmployeeSearchCriteria;
use DateTimeImmutable;

final readonly class ListEmployeesUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
        private EmployeeViewAssembler $assembler,
        private TenurePolicy $tenurePolicy,
    ) {}

    public function execute(
        EmployeeFilterData $filter,
        ?DateTimeImmutable $asOf = null,
    ): EmployeeListResult {
        $referenceDate = ($asOf ?? new DateTimeImmutable('today'))->setTime(0, 0, 0);

        $allEmployees = $this->repository->all();
        $activeCount = 0;
        $inactiveCount = 0;
        $highlightedCount = 0;
        $departmentsMap = [];
        $departmentActiveMap = [];
        $departmentHighlightedMap = [];
        $longestVeteran = null;

        foreach ($allEmployees as $employee) {
            $view = $this->assembler->toViewData($employee, $referenceDate);
            $dept = trim($employee->department);

            if ($dept !== '') {
                $departmentsMap[$dept] = ($departmentsMap[$dept] ?? 0) + 1;
                $departmentActiveMap[$dept] = $departmentActiveMap[$dept] ?? 0;
                $departmentHighlightedMap[$dept] = $departmentHighlightedMap[$dept] ?? 0;
            }

            if ($employee->status->isActive()) {
                $activeCount++;
                if ($dept !== '') {
                    $departmentActiveMap[$dept]++;
                }
            } else {
                $inactiveCount++;
            }

            if ($view->isHighlighted) {
                $highlightedCount++;
                if ($dept !== '') {
                    $departmentHighlightedMap[$dept]++;
                }
                if ($longestVeteran === null || $employee->joinedAt < $longestVeteran->joinedAt) {
                    $longestVeteran = $employee;
                }
            }
        }

        ksort($departmentsMap, SORT_NATURAL | SORT_FLAG_CASE);
        $departments = array_keys($departmentsMap);

        $longestTenureLabel = $longestVeteran instanceof EmployeeEntity
            ? $this->tenurePolicy->evaluateTenure($longestVeteran->joinedAt, $referenceDate)->label
            : '—';

        $paginated = $this->repository->paginate(
            criteria: new EmployeeSearchCriteria(
                search: $filter->search,
                status: $filter->status,
                department: $filter->department,
                highlighted: $filter->highlighted,
                highlightCutoffDate: $filter->highlighted !== null
                    ? $this->tenurePolicy->fiveYearCutoffDate($referenceDate)
                    : null,
            ),
            page: max(1, $filter->page),
            perPage: max(1, min(100, $filter->perPage)),
        );

        $views = array_map(
            fn (EmployeeEntity $employee) => $this->assembler->toViewData($employee, $referenceDate),
            $paginated->items,
        );

        return new EmployeeListResult(
            items: $views,
            stats: new EmployeeStatsData(
                total: count($allEmployees),
                activeCount: $activeCount,
                inactiveCount: $inactiveCount,
                highlightedCount: $highlightedCount,
                filteredCount: $paginated->totalFiltered,
                currentPage: $paginated->currentPage,
                perPage: $paginated->perPage,
                lastPage: $paginated->lastPage,
                hasMore: $paginated->currentPage < $paginated->lastPage,
                referenceDate: $referenceDate->format('Y-m-d'),
                longestTenureLabel: $longestTenureLabel,
                departments: $departments,
                departmentCounts: $departmentsMap,
                departmentActiveCounts: $departmentActiveMap,
                departmentHighlightedCounts: $departmentHighlightedMap,
            ),
        );
    }
}
