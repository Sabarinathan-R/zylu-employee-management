import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/employee.dart';

class EmployeeStatsBar extends StatelessWidget {
  const EmployeeStatsBar({
    super.key,
    required this.stats,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final EmployeeStats stats;
  final EmployeeFilter selectedFilter;
  final ValueChanged<EmployeeFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    final items = [
      StatMetricData(
        label: 'Total Workforce',
        count: stats.total,
        icon: LucideIcons.users,
        filter: EmployeeFilter.all,
        accentColor: themeExt.crimsonAccent,
        surfaceColor: themeExt.neutralCardSurface,
        borderColor: themeExt.neutralCardBorder,
      ),
      StatMetricData(
        label: 'High Experienced',
        count: stats.highlightedCount,
        icon: LucideIcons.award,
        filter: EmployeeFilter.highlighted,
        accentColor: themeExt.highlightAccent,
        surfaceColor: themeExt.neutralCardSurface,
        borderColor: themeExt.neutralCardBorder,
      ),
      StatMetricData(
        label: 'Active Staff',
        count: stats.activeCount,
        icon: LucideIcons.userCheck,
        filter: EmployeeFilter.active,
        accentColor: themeExt.textPrimary,
        surfaceColor: themeExt.neutralCardSurface,
        borderColor: themeExt.neutralCardBorder,
      ),
      StatMetricData(
        label: 'Inactive',
        count: stats.inactiveCount,
        icon: LucideIcons.userX,
        filter: EmployeeFilter.inactive,
        accentColor: themeExt.inactiveText,
        surfaceColor: themeExt.inactiveSurface,
        borderColor: themeExt.inactiveBorder,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 700;
        if (isCompact) {
          final isUltraNarrow = constraints.maxWidth < 430;
          return GridView.builder(
            padding: EdgeInsets.zero,
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: constraints.maxWidth < 240 ? 1 : 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: isUltraNarrow ? 72 : 76,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return StatMetricCard(
                data: item,
                selected: selectedFilter == item.filter,
                compact: isUltraNarrow,
                onTap: () => onFilterSelected(item.filter),
              );
            },
          );
        }

        return Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              Expanded(
                child: StatMetricCard(
                  data: items[i],
                  selected: selectedFilter == items[i].filter,
                  onTap: () => onFilterSelected(items[i].filter),
                ),
              ),
              if (i < items.length - 1) const SizedBox(width: 12),
            ],
          ],
        );
      },
    );
  }
}

class StatMetricData {
  const StatMetricData({
    required this.label,
    required this.count,
    required this.icon,
    required this.filter,
    required this.accentColor,
    required this.surfaceColor,
    required this.borderColor,
  });

  final String label;
  final int count;
  final IconData icon;
  final EmployeeFilter filter;
  final Color accentColor;
  final Color surfaceColor;
  final Color borderColor;
}

class StatMetricCard extends StatelessWidget {
  const StatMetricCard({
    super.key,
    required this.data,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final StatMetricData data;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Material(
      color: data.surfaceColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? data.accentColor : data.borderColor,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(compact ? 7 : 9),
                decoration: BoxDecoration(
                  color: data.accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  data.icon,
                  size: compact ? 15 : 18,
                  color: data.accentColor,
                ),
              ),
              SizedBox(width: compact ? 8 : 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.count}',
                      style: TextStyle(
                        fontSize: compact ? 18 : 20,
                        fontWeight: FontWeight.w700,
                        color: themeExt.textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 11 : 12,
                        color: themeExt.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
