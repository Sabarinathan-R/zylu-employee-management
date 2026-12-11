<?php

declare(strict_types=1);

namespace App\Domain\Employee\Repositories;

use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\ValueObjects\EmployeeSearchCriteria;
use App\Domain\Employee\ValueObjects\PaginatedEmployees;

interface EmployeeRepositoryInterface
{
    /**
     * @return array<int, EmployeeEntity>
     */
    public function search(EmployeeSearchCriteria $criteria): array;

    public function paginate(
        EmployeeSearchCriteria $criteria,
        int $page,
        int $perPage,
    ): PaginatedEmployees;

    /**
     * @return array<int, EmployeeEntity>
     */
    public function all(): array;

    public function findById(int $id): ?EmployeeEntity;

    public function nextEmployeeCode(): string;

    public function emailExists(string $email, ?int $ignoreId = null): bool;

    public function save(EmployeeEntity $employee): EmployeeEntity;

    public function delete(int $id): void;
}
