<?php

declare(strict_types=1);

use App\Http\Controllers\Api\V1\EmployeeController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::get('/health', fn () => response()->json([
        'status' => 'ok',
        'service' => 'zylu-employee-api',
    ]));

    Route::get('employees/next-code', [EmployeeController::class, 'nextCode']);
    Route::get('employees/check-email', [EmployeeController::class, 'checkEmail']);
    Route::apiResource('employees', EmployeeController::class);
});
