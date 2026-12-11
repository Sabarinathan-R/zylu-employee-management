<?php

declare(strict_types=1);

namespace App\Domain\Employee\Services;

use App\Domain\Employee\Enums\EmployeeStatus;
use App\Domain\Employee\ValueObjects\TenureSummary;
use DateTimeImmutable;

/**
 * Pure domain service encapsulating the organization's tenure & highlight policy.
 *
 * Business Rule:
 * An employee is highlighted in green if and only if:
 *   1. Their status is ACTIVE, AND
 *   2. They have completed strictly more than 5 calendar years with the organization.
 */
final class TenurePolicy
{
    private const HIGHLIGHT_THRESHOLD_YEARS = 5;

    public function evaluateTenure(
        DateTimeImmutable $joinedAt,
        ?DateTimeImmutable $asOf = null,
    ): TenureSummary {
        $reference = $this->normalizeDate($asOf ?? new DateTimeImmutable('today'));
        $joined = $this->normalizeDate($joinedAt);

        if ($joined > $reference) {
            return new TenureSummary(
                years: 0,
                months: 0,
                label: '0 mos',
                isOverFiveYears: false,
            );
        }

        $diff = $joined->diff($reference);
        $years = $diff->y;
        $months = $diff->m;

        $fifthAnniversary = $this->addYearsClamped($joined, self::HIGHLIGHT_THRESHOLD_YEARS);
        $isOverFiveYears = $fifthAnniversary < $reference;

        return new TenureSummary(
            years: $years,
            months: $months,
            label: $this->formatLabel($years, $months),
            isOverFiveYears: $isOverFiveYears,
        );
    }

    public function isEligibleForHighlight(
        EmployeeStatus $status,
        DateTimeImmutable $joinedAt,
        ?DateTimeImmutable $asOf = null,
    ): bool {
        if (! $status->isActive()) {
            return false;
        }

        return $this->evaluateTenure($joinedAt, $asOf)->isOverFiveYears;
    }

    /**
     * Returns the inclusive cutoff date: employees joined strictly before this date
     * have completed more than 5 calendar years as of $asOf.
     */
    public function fiveYearCutoffDate(?DateTimeImmutable $asOf = null): DateTimeImmutable
    {
        $reference = $this->normalizeDate($asOf ?? new DateTimeImmutable('today'));

        return $this->addYearsClamped($reference, -self::HIGHLIGHT_THRESHOLD_YEARS);
    }

    private function normalizeDate(DateTimeImmutable $date): DateTimeImmutable
    {
        return $date->setTime(0, 0, 0);
    }

    /**
     * Adds whole calendar years while clamping Feb 29 to Feb 28 in non-leap years.
     */
    private function addYearsClamped(DateTimeImmutable $date, int $years): DateTimeImmutable
    {
        $targetYear = (int) $date->format('Y') + $years;
        $month = (int) $date->format('m');
        $day = (int) $date->format('d');

        $daysInTargetMonth = (int) (new DateTimeImmutable(
            sprintf('%04d-%02d-01', $targetYear, $month)
        ))->format('t');

        $clampedDay = min($day, $daysInTargetMonth);

        return new DateTimeImmutable(
            sprintf('%04d-%02d-%02d 00:00:00', $targetYear, $month, $clampedDay)
        );
    }

    private function formatLabel(int $years, int $months): string
    {
        if ($years <= 0) {
            if ($months <= 0) {
                return '< 1 mo';
            }

            return $months === 1 ? '1 mo' : "{$months} mos";
        }

        $yearPart = $years === 1 ? '1 yr' : "{$years} yrs";
        if ($months <= 0) {
            return $yearPart;
        }

        $monthPart = $months === 1 ? '1 mo' : "{$months} mos";

        return "{$yearPart} {$monthPart}";
    }
}
