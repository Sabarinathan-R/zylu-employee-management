import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/zylu_logo.dart';
import '../../../../core/widgets/zylu_primary_button.dart';
import '../../domain/entities/employee.dart';

/// Compact mobile top bar shown on narrow mobile/tablet screens.
class MobileTopBar extends StatelessWidget {
  const MobileTopBar({
    super.key,
    required this.onRefresh,
    required this.onAddEmployee,
    this.onToggleTheme,
  });

  final VoidCallback onRefresh;
  final VoidCallback onAddEmployee;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUltraNarrow = MediaQuery.sizeOf(context).width < 360;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isUltraNarrow ? 12 : 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: themeExt.sidebarSurface,
        border: Border(
          bottom: BorderSide(color: themeExt.neutralCardBorder),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            ZyluLogo(size: isUltraNarrow ? 32 : 36, borderRadius: 9),
            SizedBox(width: isUltraNarrow ? 8 : 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Zylu Employees',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isUltraNarrow ? 14.5 : 16,
                      fontWeight: FontWeight.w700,
                      color: themeExt.textPrimary,
                    ),
                  ),
                  Text(
                    'Green = High Experienced',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: themeExt.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onToggleTheme != null)
              IconButton(
                tooltip:
                    isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleTheme,
                icon: Icon(
                  isDark ? LucideIcons.sun : LucideIcons.moon,
                  size: 17,
                  color: themeExt.textSecondary,
                ),
              ),
            IconButton(
              tooltip: 'Refresh directory',
              visualDensity: VisualDensity.compact,
              onPressed: onRefresh,
              icon: Icon(
                LucideIcons.refreshCw,
                size: 17,
                color: themeExt.textSecondary,
              ),
            ),
            const SizedBox(width: 2),
            ZyluPrimaryButton(
              label: 'Add',
              icon: LucideIcons.plus,
              onPressed: onAddEmployee,
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact bottom console switcher rendered on narrow mobile viewports.
class MobileSectionNavBar extends StatelessWidget {
  const MobileSectionNavBar({
    super.key,
    required this.selectedSection,
    required this.onSectionSelected,
  });

  final ConsoleSection selectedSection;
  final ValueChanged<ConsoleSection> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Container(
      decoration: BoxDecoration(
        color: themeExt.sidebarSurface,
        border: Border(
          top: BorderSide(color: themeExt.neutralCardBorder),
        ),
      ),
      child: NavigationBar(
        height: 62,
        backgroundColor: themeExt.sidebarSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: themeExt.crimsonSoftBg,
        selectedIndex: selectedSection.index,
        onDestinationSelected: (index) =>
            onSectionSelected(ConsoleSection.values[index]),
        destinations: [
          NavigationDestination(
            icon: Icon(
              LucideIcons.layoutDashboard,
              size: 19,
              color: themeExt.textSecondary,
            ),
            selectedIcon: Icon(
              LucideIcons.layoutDashboard,
              size: 19,
              color: themeExt.crimsonAccent,
            ),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.award, size: 19, color: themeExt.textSecondary),
            selectedIcon: Icon(
              LucideIcons.award,
              size: 19,
              color: themeExt.highlightAccent,
            ),
            label: 'Team',
          ),
          NavigationDestination(
            icon: Icon(
              LucideIcons.building2,
              size: 19,
              color: themeExt.textSecondary,
            ),
            selectedIcon: Icon(
              LucideIcons.building2,
              size: 19,
              color: themeExt.crimsonAccent,
            ),
            label: 'Departments',
          ),
        ],
      ),
    );
  }
}
