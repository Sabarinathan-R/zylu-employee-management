<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

use App\Domain\Employee\Enums\EmployeeStatus;
use DateTimeImmutable;

final readonly class CreateEmployeeData
{
    public function __construct(
        public string $employeeCode,
        public string $fullName,
        public string $email,
        public string $department,
        public string $designation,
        public DateTimeImmutable $joinedAt,
        public EmployeeStatus $status,
    ) {}
}
