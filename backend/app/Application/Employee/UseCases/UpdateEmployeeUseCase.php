<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Application\Employee\DTOs\EmployeeViewData;
use App\Application\Employee\DTOs\UpdateEmployeeData;
use App\Application\Employee\Services\EmployeeViewAssembler;
use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\Exceptions\EmployeeNotFoundException;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;

final readonly class UpdateEmployeeUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
        private EmployeeViewAssembler $assembler,
    ) {}

    public function execute(int $id, UpdateEmployeeData $data): EmployeeViewData
    {
        $existing = $this->repository->findById($id);
        if ($existing === null) {
            throw EmployeeNotFoundException::forId($id);
        }

        $updated = $this->repository->save(
            new EmployeeEntity(
                id: $existing->id,
                employeeCode: $data->employeeCode ?? $existing->employeeCode,
                fullName: $data->fullName ?? $existing->fullName,
                email: $data->email ?? $existing->email,
                department: $data->department ?? $existing->department,
                designation: $data->designation ?? $existing->designation,
                joinedAt: $data->joinedAt ?? $existing->joinedAt,
                status: $data->status ?? $existing->status,
                createdAt: $existing->createdAt,
                updatedAt: $existing->updatedAt,
            )
        );

        return $this->assembler->toViewData($updated);
    }
}
