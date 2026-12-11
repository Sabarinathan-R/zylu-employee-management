<?php

declare(strict_types=1);

namespace App\Providers;

use App\Domain\Employee\Repositories\EmployeeRepositoryInterface;
use App\Domain\Employee\Services\TenurePolicy;
use App\Infrastructure\Persistence\Eloquent\Repositories\EloquentEmployeeRepository;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(
            EmployeeRepositoryInterface::class,
            EloquentEmployeeRepository::class,
        );

        $this->app->singleton(TenurePolicy::class);
    }

    public function boot(): void
    {
        //
    }
}
