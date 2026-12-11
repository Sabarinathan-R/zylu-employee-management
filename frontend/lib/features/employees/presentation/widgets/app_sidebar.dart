import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/zylu_logo.dart';
import '../../../../core/widgets/zylu_primary_button.dart';
import '../../domain/entities/employee.dart';
import '../bloc/employee_list_state.dart';

/// Executive sidebar navigation for Web and wide desktop viewports.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.stats,
    required this.status,
    required this.selectedSection,
    required this.onSectionSelected,
    required this.onAddEmployee,
    required this.onRefresh,
    this.onToggleTheme,
  });

  final EmployeeStats stats;
  final EmployeeListStatus status;
  final ConsoleSection selectedSection;
  final ValueChanged<ConsoleSection> onSectionSelected;
  final VoidCallback onAddEmployee;
  final VoidCallback onRefresh;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: themeExt.sidebarSurface,
        border: Border(
          right: BorderSide(color: themeExt.neutralCardBorder),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SidebarBrandHeader(
                isDark: isDark,
                onToggleTheme: onToggleTheme,
              ),
              const SizedBox(height: 20),
              ZyluPrimaryButton(
                label: 'Add Employee',
                icon: LucideIcons.userPlus,
                expand: true,
                onPressed: onAddEmployee,
              ),
              const SizedBox(height: 22),
              const SidebarSectionLabel(label: 'WORKSPACE'),
              const SizedBox(height: 8),
              SidebarNavItem(
                label: 'Employee Directory',
                icon: LucideIcons.users,
                count: stats.total,
                selected: selectedSection == ConsoleSection.directory,
                onTap: () => onSectionSelected(ConsoleSection.directory),
              ),
              const SizedBox(height: 4),
              SidebarNavItem(
                label: 'High Experienced',
                icon: LucideIcons.award,
                count: stats.highlightedCount,
                selected: selectedSection == ConsoleSection.highExperienced,
                accentColor: themeExt.highlightAccent,
                onTap: () => onSectionSelected(ConsoleSection.highExperienced),
              ),
              const SizedBox(height: 4),
              SidebarNavItem(
                label: 'Departments',
                icon: LucideIcons.building2,
                count: stats.departments.length,
                selected: selectedSection == ConsoleSection.departments,
                onTap: () => onSectionSelected(ConsoleSection.departments),
              ),
              const Spacer(),
              const SidebarHighlightLegend(),
              const SizedBox(height: 10),
              SidebarApiStatusCard(status: status),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onRefresh,
                style: OutlinedButton.styleFrom(
                  foregroundColor: themeExt.textPrimary,
                  side: BorderSide(color: themeExt.neutralCardBorder),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                label: const Text('Sync Directory'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SidebarSectionLabel extends StatelessWidget {
  const SidebarSectionLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: themeExt.textMuted,
        ),
      ),
    );
  }
}

class SidebarBrandHeader extends StatelessWidget {
  const SidebarBrandHeader({
    super.key,
    required this.isDark,
    this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Row(
      children: [
        const ZyluLogo(size: 42, borderRadius: 11),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ZYLU',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: themeExt.textPrimary,
                ),
              ),
              Text(
                'People Console',
                style: TextStyle(
                  fontSize: 12,
                  color: themeExt.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (onToggleTheme != null)
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: onToggleTheme,
            style: IconButton.styleFrom(
              backgroundColor: themeExt.pillBg,
              foregroundColor: themeExt.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: themeExt.neutralCardBorder),
              ),
            ),
            icon: Icon(
              isDark ? LucideIcons.sun : LucideIcons.moon,
              size: 16,
            ),
          ),
      ],
    );
  }
}

class SidebarNavItem extends StatelessWidget {
  const SidebarNavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.onTap,
    this.accentColor,
  });

  final String label;
  final IconData icon;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final activeIndicator = accentColor ?? themeExt.crimsonAccent;

    return Material(
      color: selected ? themeExt.sidebarSelectedBg : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected
                  ? activeIndicator.withValues(alpha: 0.45)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? activeIndicator : themeExt.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        selected ? themeExt.textPrimary : themeExt.pillText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? activeIndicator.withValues(alpha: 0.16)
                      : themeExt.pillBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? activeIndicator : themeExt.textSecondary,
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

class SidebarHighlightLegend extends StatelessWidget {
  const SidebarHighlightLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeExt.pillBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.award,
            size: 16,
            color: themeExt.highlightBadgeFg,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'High Experienced',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: themeExt.highlightBadgeFg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Active employees with > 5 years tenure.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: themeExt.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SidebarApiStatusCard extends StatelessWidget {
  const SidebarApiStatusCard({super.key, required this.status});

  final EmployeeListStatus status;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final (Color dotColor, String label) = switch (status) {
      EmployeeListStatus.loaded => (themeExt.highlightAccent, 'Laravel API Online'),
      EmployeeListStatus.failure => (themeExt.crimsonAccent, 'Laravel API Offline'),
      _ => (themeExt.textMuted, 'Syncing API...'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: themeExt.neutralCardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: themeExt.textSecondary,
              ),
            ),
          ),
          Icon(
            LucideIcons.activity,
            size: 14,
            color: dotColor,
          ),
        ],
      ),
    );
  }
}
