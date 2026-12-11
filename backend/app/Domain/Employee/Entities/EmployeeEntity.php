<?php

declare(strict_types=1);

namespace App\Domain\Employee\Entities;

use App\Domain\Employee\Enums\EmployeeStatus;
use DateTimeImmutable;

final readonly class EmployeeEntity
{
    public function __construct(
        public ?int $id,
        public string $employeeCode,
        public string $fullName,
        public string $email,
        public string $department,
        public string $designation,
        public DateTimeImmutable $joinedAt,
        public EmployeeStatus $status,
        public ?DateTimeImmutable $createdAt = null,
        public ?DateTimeImmutable $updatedAt = null,
    ) {}
}
