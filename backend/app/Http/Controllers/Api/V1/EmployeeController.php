<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Application\Employee\UseCases\CheckEmailAvailabilityUseCase;
use App\Application\Employee\UseCases\CreateEmployeeUseCase;
use App\Application\Employee\UseCases\DeleteEmployeeUseCase;
use App\Application\Employee\UseCases\GetEmployeeUseCase;
use App\Application\Employee\UseCases\GetNextEmployeeCodeUseCase;
use App\Application\Employee\UseCases\ListEmployeesUseCase;
use App\Application\Employee\UseCases\UpdateEmployeeUseCase;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\ListEmployeesRequest;
use App\Http\Requests\Api\V1\StoreEmployeeRequest;
use App\Http\Requests\Api\V1\UpdateEmployeeRequest;
use App\Http\Resources\Api\V1\EmployeeResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class EmployeeController extends Controller
{
    public function index(
        ListEmployeesRequest $request,
        ListEmployeesUseCase $useCase,
    ): JsonResponse {
        $result = $useCase->execute($request->toDto());

        return response()->json([
            'data' => EmployeeResource::collection($result->items)->resolve(),
            'meta' => [
                'total' => $result->stats->total,
                'active_count' => $result->stats->activeCount,
                'inactive_count' => $result->stats->inactiveCount,
                'highlighted_count' => $result->stats->highlightedCount,
                'filtered_count' => $result->stats->filteredCount,
                'current_page' => $result->stats->currentPage,
                'per_page' => $result->stats->perPage,
                'last_page' => $result->stats->lastPage,
                'has_more' => $result->stats->hasMore,
                'reference_date' => $result->stats->referenceDate,
                'longest_tenure_label' => $result->stats->longestTenureLabel,
                'departments' => $result->stats->departments,
                'department_counts' => $result->stats->departmentCounts,
                'department_active_counts' => $result->stats->departmentActiveCounts,
                'department_highlighted_counts' => $result->stats->departmentHighlightedCounts,
            ],
        ]);
    }

    public function store(
        StoreEmployeeRequest $request,
        CreateEmployeeUseCase $useCase,
    ): JsonResponse {
        $view = $useCase->execute($request->toDto());

        return response()->json([
            'data' => (new EmployeeResource($view))->resolve(),
        ], Response::HTTP_CREATED);
    }

    public function show(
        int $employee,
        GetEmployeeUseCase $useCase,
    ): JsonResponse {
        $view = $useCase->execute($employee);

        return response()->json([
            'data' => (new EmployeeResource($view))->resolve(),
        ]);
    }

    public function update(
        int $employee,
        UpdateEmployeeRequest $request,
        UpdateEmployeeUseCase $useCase,
    ): JsonResponse {
        $view = $useCase->execute($employee, $request->toDto());

        return response()->json([
            'data' => (new EmployeeResource($view))->resolve(),
        ]);
    }

    public function destroy(
        int $employee,
        DeleteEmployeeUseCase $useCase,
    ): JsonResponse {
        $useCase->execute($employee);

        return response()->json([
            'message' => 'Employee deleted successfully.',
        ]);
    }

    public function nextCode(GetNextEmployeeCodeUseCase $useCase): JsonResponse
    {
        return response()->json([
            'data' => [
                'employee_code' => $useCase->execute(),
            ],
        ]);
    }

    public function checkEmail(
        Request $request,
        CheckEmailAvailabilityUseCase $useCase,
    ): JsonResponse {
        $validated = $request->validate([
            'email' => ['required', 'email', 'max:160'],
            'ignore_id' => ['nullable', 'integer', 'min:1'],
        ]);

        $email = strtolower(trim((string) $validated['email']));
        $ignoreId = isset($validated['ignore_id']) ? (int) $validated['ignore_id'] : null;

        return response()->json([
            'data' => [
                'email' => $email,
                'available' => $useCase->execute($email, $ignoreId),
            ],
        ]);
    }
}
