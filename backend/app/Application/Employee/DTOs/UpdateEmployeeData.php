<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

use App\Domain\Employee\Enums\EmployeeStatus;
use DateTimeImmutable;

final readonly class UpdateEmployeeData
{
    public function __construct(
        public ?string $employeeCode = null,
        public ?string $fullName = null,
        public ?string $email = null,
        public ?string $department = null,
        public ?string $designation = null,
        public ?DateTimeImmutable $joinedAt = null,
        public ?EmployeeStatus $status = null,
    ) {}
}
