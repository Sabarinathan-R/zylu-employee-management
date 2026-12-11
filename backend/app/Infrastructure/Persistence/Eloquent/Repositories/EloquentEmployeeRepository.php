<?php

declare(strict_types=1);

namespace App\Infrastructure\Persistence\Eloquent\Repositories;

use App\Domain\Employee\Entities\EmployeeEntity;
use App\Domain\Employee\Enums\EmployeeStatus;
use App\Domain\Employee\Exceptions\EmployeeNotFoundException;
use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;
use App\Domain\Employee\ValueObjects\EmployeeSearchCriteria;
use App\Domain\Employee\ValueObjects\PaginatedEmployees;
use App\Infrastructure\Persistence\Eloquent\Models\EmployeeModel;
use DateTimeImmutable;
use Illuminate\Database\Eloquent\Builder;

final class EloquentEmployeeRepository implements EmployeeRepositoryInterface
{
    public function search(EmployeeSearchCriteria $criteria): array
    {
        $query = $this->buildSearchQuery($criteria);
        $this->applyOrdering($query, $criteria->search);

        return $query
            ->get()
            ->map(fn (EmployeeModel $model): EmployeeEntity => $this->toEntity($model))
            ->all();
    }

    public function paginate(
        EmployeeSearchCriteria $criteria,
        int $page,
        int $perPage,
    ): PaginatedEmployees {
        $query = $this->buildSearchQuery($criteria);
        $this->applyOrdering($query, $criteria->search);

        $paginator = $query->paginate($perPage, ['*'], 'page', $page);

        $items = collect($paginator->items())
            ->map(fn (EmployeeModel $model): EmployeeEntity => $this->toEntity($model))
            ->all();

        return new PaginatedEmployees(
            items: $items,
            totalFiltered: $paginator->total(),
            currentPage: $paginator->currentPage(),
            perPage: $paginator->perPage(),
            lastPage: $paginator->lastPage(),
        );
    }

    public function all(): array
    {
        return EmployeeModel::query()
            ->orderByRaw('LOWER(full_name) asc')
            ->orderBy('id', 'asc')
            ->get()
            ->map(fn (EmployeeModel $model): EmployeeEntity => $this->toEntity($model))
            ->all();
    }

    public function findById(int $id): ?EmployeeEntity
    {
        $model = EmployeeModel::query()->find($id);

        return $model !== null ? $this->toEntity($model) : null;
    }

    public function nextEmployeeCode(): string
    {
        $codes = EmployeeModel::query()->pluck('employee_code');
        $maxNumber = 1000;

        foreach ($codes as $code) {
            if (preg_match('/^ZYL-(\d+)$/i', (string) $code, $matches) === 1) {
                $num = (int) $matches[1];
                if ($num > $maxNumber) {
                    $maxNumber = $num;
                }
            }
        }

        return sprintf('ZYL-%04d', $maxNumber + 1);
    }

    public function emailExists(string $email, ?int $ignoreId = null): bool
    {
        $normalized = strtolower(trim($email));
        if ($normalized === '') {
            return false;
        }

        $query = EmployeeModel::query()
            ->whereRaw('LOWER(email) = ?', [$normalized]);

        if ($ignoreId !== null) {
            $query->where('id', '!=', $ignoreId);
        }

        return $query->exists();
    }

    public function save(EmployeeEntity $employee): EmployeeEntity
    {
        if ($employee->id === null) {
            $model = new EmployeeModel;
        } else {
            $model = EmployeeModel::query()->find($employee->id);
            if ($model === null) {
                throw EmployeeNotFoundException::forId($employee->id);
            }
        }

        $department = $this->resolveCanonicalDepartment($employee->department);

        $model->fill([
            'employee_code' => $employee->employeeCode,
            'full_name' => $employee->fullName,
            'email' => $employee->email,
            'department' => $department,
            'designation' => $employee->designation,
            'joined_at' => $employee->joinedAt->format('Y-m-d'),
            'status' => $employee->status->value,
        ]);
        $model->save();

        return $this->toEntity($model->fresh());
    }

    private function resolveCanonicalDepartment(string $department): string
    {
        $trimmed = trim($department);
        $existing = EmployeeModel::query()
            ->whereRaw('LOWER(department) = ?', [strtolower($trimmed)])
            ->value('department');

        return is_string($existing) && trim($existing) !== '' ? $existing : $trimmed;
    }

    public function delete(int $id): void
    {
        $deleted = EmployeeModel::query()->whereKey($id)->delete();
        if ($deleted === 0) {
            throw EmployeeNotFoundException::forId($id);
        }
    }

    /**
     * @return Builder<EmployeeModel>
     */
    private function buildSearchQuery(EmployeeSearchCriteria $criteria): Builder
    {
        $query = EmployeeModel::query();

        if ($criteria->status !== null) {
            $query->where('status', $criteria->status->value);
        }

        if ($criteria->department !== null && trim($criteria->department) !== '') {
            $query->whereRaw('LOWER(department) = ?', [strtolower(trim($criteria->department))]);
        }

        if ($criteria->highlighted !== null && $criteria->highlightCutoffDate !== null) {
            $cutoff = $criteria->highlightCutoffDate->format('Y-m-d');
            if ($criteria->highlighted) {
                $query
                    ->where('status', EmployeeStatus::ACTIVE->value)
                    ->where('joined_at', '<', $cutoff);
            } else {
                $query->where(function (Builder $builder) use ($cutoff): void {
                    $builder
                        ->where('status', '!=', EmployeeStatus::ACTIVE->value)
                        ->orWhere('joined_at', '>=', $cutoff);
                });
            }
        }

        if ($criteria->search !== null && trim($criteria->search) !== '') {
            $term = '%'.strtolower(trim($criteria->search)).'%';
            $query->where(function (Builder $builder) use ($term): void {
                $builder
                    ->whereRaw('LOWER(full_name) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(email) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(employee_code) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(department) LIKE ?', [$term])
                    ->orWhereRaw('LOWER(designation) LIKE ?', [$term]);
            });
        }

        return $query;
    }

    /**
     * Rank name-prefix matches first, followed by word-prefix, in-name, and metadata matches.
     *
     * @param Builder<EmployeeModel> $query
     */
    private function applyOrdering(Builder $query, ?string $search): void
    {
        if ($search !== null && trim($search) !== '') {
            $normalized = strtolower(trim($search));
            $query->orderByRaw(
                'CASE WHEN LOWER(full_name) LIKE ? THEN 0 '
                .'WHEN LOWER(full_name) LIKE ? THEN 1 '
                .'WHEN LOWER(full_name) LIKE ? THEN 2 '
                .'ELSE 3 END asc',
                [$normalized.'%', '% '.$normalized.'%', '%'.$normalized.'%'],
            );
        }

        $query
            ->orderByRaw('LOWER(full_name) asc')
            ->orderBy('id', 'asc');
    }

    private function toEntity(EmployeeModel $model): EmployeeEntity
    {
        return new EmployeeEntity(
            id: (int) $model->id,
            employeeCode: $model->employee_code,
            fullName: $model->full_name,
            email: $model->email,
            department: $model->department,
            designation: $model->designation,
            joinedAt: new DateTimeImmutable($model->joined_at->format('Y-m-d')),
            status: EmployeeStatus::from($model->status),
            createdAt: $model->created_at !== null
                ? new DateTimeImmutable($model->created_at->toIso8601String())
                : null,
            updatedAt: $model->updated_at !== null
                ? new DateTimeImmutable($model->updated_at->toIso8601String())
                : null,
        );
    }
}
