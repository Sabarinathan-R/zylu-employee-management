import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/employee.dart';

/// Recognition summary banner displayed on the High Experienced console page.
class HighExperiencedSummaryBanner extends StatelessWidget {
  const HighExperiencedSummaryBanner({
    super.key,
    required this.stats,
    required this.employees,
  });

  final EmployeeStats stats;
  final List<Employee> employees;

  Employee _findLongestTenured(List<Employee> list) {
    var earliest = list.first;
    for (final emp in list.skip(1)) {
      if (emp.joinedAt.isBefore(earliest.joinedAt)) {
        earliest = emp;
      }
    }
    return earliest;
  }

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final workforceShare = stats.total > 0
        ? ((stats.highlightedCount / stats.total) * 100).round()
        : 0;
    final longestTenure = stats.longestTenureLabel != '—'
        ? stats.longestTenureLabel
        : (employees.isNotEmpty
            ? _findLongestTenured(employees).resolvedTenureLabel()
            : '—');
    final deptCount = stats.departmentHighlightedCounts.isNotEmpty
        ? stats.departmentHighlightedCounts.values.where((c) => c > 0).length
        : employees.map((e) => e.department).toSet().length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: themeExt.neutralCardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 600;
          final header = Row(
            crossAxisAlignment:
                isNarrow ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: themeExt.highlightBadgeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: themeExt.highlightBorder),
                ),
                child: Icon(
                  LucideIcons.award,
                  size: 20,
                  color: themeExt.highlightBadgeFg,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tenure Recognition',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: themeExt.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Active team members exceeding 5 years with Zylu.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: themeExt.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final metricItems = [
            HighlightMetricChip(
              label: 'Veterans',
              value: '${stats.highlightedCount}',
              accentColor: themeExt.highlightBadgeFg,
              compact: isNarrow,
            ),
            HighlightMetricChip(
              label: 'Workforce Share',
              value: '$workforceShare%',
              accentColor: themeExt.textPrimary,
              compact: isNarrow,
            ),
            HighlightMetricChip(
              label: 'Longest Tenure',
              value: longestTenure,
              accentColor: themeExt.highlightBadgeFg,
              compact: isNarrow,
            ),
            HighlightMetricChip(
              label: 'Departments',
              value: '$deptCount',
              accentColor: themeExt.textPrimary,
              compact: isNarrow,
            ),
          ];

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                const SizedBox(height: 14),
                HighlightMetricsMobileGrid(
                  items: metricItems,
                  singleColumn: constraints.maxWidth < 240,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: header),
              const SizedBox(width: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: metricItems,
              ),
            ],
          );
        },
      ),
    );
  }
}

class HighlightMetricsMobileGrid extends StatelessWidget {
  const HighlightMetricsMobileGrid({
    super.key,
    required this.items,
    required this.singleColumn,
  });

  final List<Widget> items;
  final bool singleColumn;

  @override
  Widget build(BuildContext context) {
    if (singleColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: items[i]),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < items.length
                      ? items[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (i + 2 < items.length) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class HighlightMetricChip extends StatelessWidget {
  const HighlightMetricChip({
    super.key,
    required this.label,
    required this.value,
    required this.accentColor,
    this.compact = false,
  });

  final String label;
  final String value;
  final Color accentColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: compact ? 10 : 8,
      ),
      decoration: BoxDecoration(
        color: themeExt.pillBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 14.5 : 15,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: themeExt.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
