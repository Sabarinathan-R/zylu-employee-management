<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Domain\Employee\Exceptions\EmployeeNotFoundException;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;

final readonly class DeleteEmployeeUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
    ) {}

    public function execute(int $id): void
    {
        $existing = $this->repository->findById($id);
        if ($existing === null) {
            throw EmployeeNotFoundException::forId($id);
        }

        $this->repository->delete($id);
    }
}
