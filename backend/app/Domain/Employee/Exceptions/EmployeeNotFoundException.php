<?php

declare(strict_types=1);

namespace App\Domain\Employee\Exceptions;

use RuntimeException;

final class EmployeeNotFoundException extends RuntimeException
{
    public static function forId(int $id): self
    {
        return new self("Employee with ID {$id} was not found.");
    }
}
