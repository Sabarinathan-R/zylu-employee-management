import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/fade_in_item.dart';
import '../../domain/entities/employee.dart';
import '../bloc/employee_list_state.dart';
import 'employee_directory_states.dart';

class DepartmentMetrics {
  const DepartmentMetrics({
    required this.name,
    required this.total,
    required this.active,
    required this.highExperienced,
  });

  final String name;
  final int total;
  final int active;
  final int highExperienced;
}

/// Visual department-by-department breakdown computed from the employee directory.
class DepartmentsOverviewView extends StatelessWidget {
  const DepartmentsOverviewView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onSelectDepartment,
  });

  final EmployeeListState state;
  final VoidCallback onRetry;
  final ValueChanged<String> onSelectDepartment;

  List<DepartmentMetrics> _computeMetrics() {
    if (state.stats.departments.isNotEmpty &&
        state.stats.departmentCounts.isNotEmpty) {
      final list = state.stats.departments.map((dept) {
        return DepartmentMetrics(
          name: dept,
          total: state.stats.departmentCounts[dept] ?? 0,
          active: state.stats.departmentActiveCounts[dept] ?? 0,
          highExperienced: state.stats.departmentHighlightedCounts[dept] ?? 0,
        );
      }).toList();
      list.sort((a, b) => b.total.compareTo(a.total));
      return list;
    }

    final grouped = <String, List<Employee>>{};
    for (final emp in state.employees) {
      grouped.putIfAbsent(emp.department, () => []).add(emp);
    }

    final list = grouped.entries.map((entry) {
      final emps = entry.value;
      final active = emps.where((e) => e.isActive).length;
      final veterans = emps.where((e) => e.isHighlighted()).length;
      return DepartmentMetrics(
        name: entry.key,
        total: emps.length,
        active: active,
        highExperienced: veterans,
      );
    }).toList();

    list.sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    if (state.status == EmployeeListStatus.loading ||
        state.status == EmployeeListStatus.initial) {
      return const EmployeeLoadingView();
    }

    if (state.status == EmployeeListStatus.failure) {
      return EmployeeErrorView(
        message: state.errorMessage ?? 'An unexpected error occurred.',
        onRetry: onRetry,
      );
    }

    final departments = _computeMetrics();
    if (departments.isEmpty) {
      return const EmployeeEmptyView();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1040
            ? 3
            : width >= 620
                ? 2
                : 1;

        if (crossAxisCount == 1) {
          return Column(
            children: [
              for (int i = 0; i < departments.length; i++) ...[
                FadeInItem(
                  index: i,
                  child: DepartmentSummaryCard(
                    metrics: departments[i],
                    onTap: () => onSelectDepartment(departments[i].name),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        const spacing = 14.0;
        final itemWidth =
            (width - spacing * (crossAxisCount - 1)) / crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (int i = 0; i < departments.length; i++)
              SizedBox(
                width: itemWidth,
                child: FadeInItem(
                  index: i,
                  child: DepartmentSummaryCard(
                    metrics: departments[i],
                    onTap: () => onSelectDepartment(departments[i].name),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class DepartmentSummaryCard extends StatelessWidget {
  const DepartmentSummaryCard({
    super.key,
    required this.metrics,
    required this.onTap,
  });

  final DepartmentMetrics metrics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final veteranRatio =
        metrics.total > 0 ? metrics.highExperienced / metrics.total : 0.0;

    return Material(
      color: themeExt.neutralCardSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: themeExt.neutralCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: themeExt.crimsonSoftBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      LucideIcons.building2,
                      size: 18,
                      color: themeExt.crimsonAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          metrics.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: themeExt.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${metrics.total} ${metrics.total == 1 ? 'member' : 'members'} · ${metrics.active} active',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: themeExt.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.arrowRight,
                    size: 17,
                    color: themeExt.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'High Experienced Share',
                    style: TextStyle(
                      fontSize: 12,
                      color: themeExt.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${metrics.highExperienced}/${metrics.total}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: metrics.highExperienced > 0
                          ? themeExt.highlightBadgeFg
                          : themeExt.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: veteranRatio,
                  minHeight: 7,
                  backgroundColor: themeExt.pillBg,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    metrics.highExperienced > 0
                        ? themeExt.highlightAccent
                        : themeExt.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
