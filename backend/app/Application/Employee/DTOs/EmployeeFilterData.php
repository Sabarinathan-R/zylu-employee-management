<?php

declare(strict_types=1);

namespace App\Application\Employee\DTOs;

use App\Domain\Employee\Enums\EmployeeStatus;

final readonly class EmployeeFilterData
{
    public const DEFAULT_PER_PAGE = 12;

    public function __construct(
        public ?string $search = null,
        public ?EmployeeStatus $status = null,
        public ?bool $highlighted = null,
        public ?string $department = null,
        public int $page = 1,
        public int $perPage = self::DEFAULT_PER_PAGE,
    ) {}
}
