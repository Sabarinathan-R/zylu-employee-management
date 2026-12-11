<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;

final readonly class GetNextEmployeeCodeUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
    ) {}

    public function execute(): string
    {
        return $this->repository->nextEmployeeCode();
    }
}
