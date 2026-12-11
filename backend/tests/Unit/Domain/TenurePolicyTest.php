<?php

declare(strict_types=1);

namespace Tests\Unit\Domain;

use App\Domain\Employee\Enums\EmployeeStatus;
use App\Domain\Employee\Services\TenurePolicy;
use DateTimeImmutable;
use PHPUnit\Framework\TestCase;

class TenurePolicyTest extends TestCase
{
    private TenurePolicy $policy;

    private DateTimeImmutable $asOf;

    protected function setUp(): void
    {
        parent::setUp();
        $this->policy = new TenurePolicy;
        $this->asOf = new DateTimeImmutable('2026-12-10');
    }

    public function test_highlights_active_employee_with_five_years_and_one_day(): void
    {
        $joinedAt = new DateTimeImmutable('2021-12-09');

        $summary = $this->policy->evaluateTenure($joinedAt, $this->asOf);
        $highlighted = $this->policy->isEligibleForHighlight(
            EmployeeStatus::ACTIVE,
            $joinedAt,
            $this->asOf,
        );

        $this->assertTrue($summary->isOverFiveYears);
        $this->assertTrue($highlighted);
        $this->assertSame(5, $summary->years);
    }

    public function test_does_not_highlight_active_employee_with_exact_five_years(): void
    {
        $joinedAt = new DateTimeImmutable('2021-12-10');

        $summary = $this->policy->evaluateTenure($joinedAt, $this->asOf);
        $highlighted = $this->policy->isEligibleForHighlight(
            EmployeeStatus::ACTIVE,
            $joinedAt,
            $this->asOf,
        );

        $this->assertFalse($summary->isOverFiveYears);
        $this->assertFalse($highlighted);
        $this->assertSame('5 yrs', $summary->label);
    }

    public function test_does_not_highlight_inactive_employee_even_over_five_years(): void
    {
        $joinedAt = new DateTimeImmutable('2018-02-01');

        $summary = $this->policy->evaluateTenure($joinedAt, $this->asOf);
        $highlighted = $this->policy->isEligibleForHighlight(
            EmployeeStatus::INACTIVE,
            $joinedAt,
            $this->asOf,
        );

        $this->assertTrue($summary->isOverFiveYears);
        $this->assertFalse($highlighted);
    }

    public function test_handles_leap_day_join_date_safely(): void
    {
        $joinedAt = new DateTimeImmutable('2020-02-29');

        $this->assertFalse(
            $this->policy->isEligibleForHighlight(
                EmployeeStatus::ACTIVE,
                $joinedAt,
                new DateTimeImmutable('2025-02-28'),
            )
        );

        $this->assertTrue(
            $this->policy->isEligibleForHighlight(
                EmployeeStatus::ACTIVE,
                $joinedAt,
                new DateTimeImmutable('2025-03-01'),
            )
        );
    }

    public function test_formats_sub_year_and_multi_year_tenure_labels(): void
    {
        $veteran = $this->policy->evaluateTenure(
            new DateTimeImmutable('2020-08-10'),
            $this->asOf,
        );
        $recent = $this->policy->evaluateTenure(
            new DateTimeImmutable('2026-06-10'),
            $this->asOf,
        );

        $this->assertSame('6 yrs 4 mos', $veteran->label);
        $this->assertSame('6 mos', $recent->label);
    }
}
