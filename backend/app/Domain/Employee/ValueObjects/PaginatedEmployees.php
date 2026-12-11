<?php

declare(strict_types=1);

namespace App\Domain\Employee\ValueObjects;

use App\Domain\Employee\Entities\EmployeeEntity;

final readonly class PaginatedEmployees
{
    /**
     * @param  array<int, EmployeeEntity>  $items
     */
    public function __construct(
        public array $items,
        public int $totalFiltered,
        public int $currentPage,
        public int $perPage,
        public int $lastPage,
    ) {}
}
