<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Application\Employee\DTOs\EmployeeViewData;
use App\Application\Employee\Services\EmployeeViewAssembler;
use App\Domain\Employee\Exceptions\EmployeeNotFoundException;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;
use DateTimeImmutable;

final readonly class GetEmployeeUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
        private EmployeeViewAssembler $assembler,
    ) {}

    public function execute(int $id, ?DateTimeImmutable $asOf = null): EmployeeViewData
    {
        $employee = $this->repository->findById($id);
        if ($employee === null) {
            throw EmployeeNotFoundException::forId($id);
        }

        return $this->assembler->toViewData($employee, $asOf);
    }
}
