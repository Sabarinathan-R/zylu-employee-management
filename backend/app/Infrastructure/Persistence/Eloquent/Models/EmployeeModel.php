<?php

declare(strict_types=1);

namespace App\Infrastructure\Persistence\Eloquent\Models;

use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id
 * @property string $employee_code
 * @property string $full_name
 * @property string $email
 * @property string $department
 * @property string $designation
 * @property CarbonInterface $joined_at
 * @property string $status
 * @property CarbonInterface|null $created_at
 * @property CarbonInterface|null $updated_at
 */
class EmployeeModel extends Model
{
    protected $table = 'employees';

    protected $fillable = [
        'employee_code',
        'full_name',
        'email',
        'department',
        'designation',
        'joined_at',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'joined_at' => 'date:Y-m-d',
        ];
    }
}
