<?php

declare(strict_types=1);

namespace App\Application\Employee\UseCases;

use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;

final readonly class CheckEmailAvailabilityUseCase
{
    public function __construct(
        private EmployeeRepositoryInterface $repository,
    ) {}

    public function execute(string $email, ?int $ignoreId = null): bool
    {
        return ! $this->repository->emailExists($email, $ignoreId);
    }
}
