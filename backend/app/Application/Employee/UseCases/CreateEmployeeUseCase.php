<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Application\Employee\DTOs\CreateEmployeeData;
use App\Application\Employee\DTOs\EmployeeViewData;
use App\Application\Employee\Services\EmployeeViewAssembler;
use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;

final readonly class CreateEmployeeUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
        private EmployeeViewAssembler $assembler,
    ) {}

    public function execute(CreateEmployeeData $data): EmployeeViewData
    {
        $saved = $this->repository->save(
            new EmployeeEntity(
                id: null,
                employeeCode: $data->employeeCode,
                fullName: $data->fullName,
                email: $data->email,
                department: $data->department,
                designation: $data->designation,
                joinedAt: $data->joinedAt,
                status: $data->status,
            )
        );

        return $this->assembler->toViewData($saved);
    }
}
