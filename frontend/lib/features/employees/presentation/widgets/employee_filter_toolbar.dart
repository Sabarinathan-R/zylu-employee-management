import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/zylu_text_field.dart';
import '../../domain/entities/employee.dart';

/// Search bar, department selector, view-mode switcher (Card/List), and filter chips.
class EmployeeFilterToolbar extends StatelessWidget {
  const EmployeeFilterToolbar({
    super.key,
    required this.searchController,
    required this.selectedFilter,
    required this.departments,
    required this.selectedDepartment,
    required this.viewMode,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterSelected,
    required this.onDepartmentChanged,
    required this.onViewModeChanged,
    this.showFilterChips = true,
    this.showViewModeToggle = true,
  });

  final TextEditingController searchController;
  final EmployeeFilter selectedFilter;
  final List<String> departments;
  final String? selectedDepartment;
  final EmployeeViewMode viewMode;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<EmployeeFilter> onFilterSelected;
  final ValueChanged<String?> onDepartmentChanged;
  final ValueChanged<EmployeeViewMode> onViewModeChanged;
  final bool showFilterChips;
  final bool showViewModeToggle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 680;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 11,
                    child: EmployeeSearchField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      onClear: onClearSearch,
                      compact: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 9,
                    child: DepartmentFilterDropdown(
                      departments: departments,
                      selectedDepartment: selectedDepartment,
                      onChanged: onDepartmentChanged,
                      compact: true,
                    ),
                  ),
                ],
              ),
              if (showFilterChips) ...[
                const SizedBox(height: 12),
                EmployeeFilterChipRow(
                  selectedFilter: selectedFilter,
                  onFilterSelected: onFilterSelected,
                ),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 3,
                  child: EmployeeSearchField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    onClear: onClearSearch,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 230,
                  child: DepartmentFilterDropdown(
                    departments: departments,
                    selectedDepartment: selectedDepartment,
                    onChanged: onDepartmentChanged,
                  ),
                ),
                if (showViewModeToggle) ...[
                  const SizedBox(width: 12),
                  ViewModeToggle(
                    viewMode: viewMode,
                    onChanged: onViewModeChanged,
                  ),
                ],
              ],
            ),
            if (showFilterChips) ...[
              const SizedBox(height: 12),
              EmployeeFilterChipRow(
                selectedFilter: selectedFilter,
                onFilterSelected: onFilterSelected,
              ),
            ],
          ],
        );
      },
    );
  }
}

class EmployeeSearchField extends StatelessWidget {
  const EmployeeSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.compact = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ZyluTextField(
      controller: controller,
      label: compact ? 'Search' : 'Search Directory',
      hint: compact ? 'Search...' : 'Name, code, department, or email...',
      prefixIcon: LucideIcons.search,
      prefixIconConstraints: compact
          ? const BoxConstraints(minWidth: 34, minHeight: 38)
          : null,
      contentPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 14)
          : null,
      onChanged: onChanged,
      suffix: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (_, value, __) {
          if (value.text.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            tooltip: 'Clear search',
            onPressed: onClear,
            icon: const Icon(LucideIcons.x, size: 16),
          );
        },
      ),
    );
  }
}

class DepartmentFilterDropdown extends StatelessWidget {
  const DepartmentFilterDropdown({
    super.key,
    required this.departments,
    required this.selectedDepartment,
    required this.onChanged,
    this.compact = false,
  });

  final List<String> departments;
  final String? selectedDepartment;
  final ValueChanged<String?> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final normalizedSelected =
        (selectedDepartment != null && departments.contains(selectedDepartment))
        ? selectedDepartment
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Department',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: themeExt.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: normalizedSelected,
          isExpanded: true,
          dropdownColor: themeExt.elevatedSurface,
          icon: const Icon(LucideIcons.chevronDown, size: 16),
          style: TextStyle(
            color: themeExt.textPrimary,
            fontSize: compact ? 13 : 13.5,
          ),
          decoration: InputDecoration(
            prefixIcon: const Icon(LucideIcons.building2, size: 16),
            prefixIconConstraints: BoxConstraints(
              minWidth: compact ? 32 : 38,
              minHeight: 38,
            ),
            contentPadding: compact
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 13.5)
                : null,
          ),
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text(
                compact ? 'All Depts' : 'All Departments',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            for (final dept in departments)
              DropdownMenuItem<String>(
                value: dept,
                child: Text(dept, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) {
            onChanged((value == null || value.isEmpty) ? null : value);
          },
        ),
      ],
    );
  }
}

class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    super.key,
    required this.viewMode,
    required this.onChanged,
    this.compact = false,
  });

  final EmployeeViewMode viewMode;
  final ValueChanged<EmployeeViewMode> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'View',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: themeExt.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: themeExt.inputFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: themeExt.neutralCardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ViewModeButton(
                icon: LucideIcons.layoutGrid,
                label: compact ? null : 'Cards',
                tooltip: 'Card view',
                selected: viewMode == EmployeeViewMode.card,
                onTap: () => onChanged(EmployeeViewMode.card),
              ),
              const SizedBox(width: 4),
              ViewModeButton(
                icon: LucideIcons.list,
                label: compact ? null : 'List',
                tooltip: 'List view',
                selected: viewMode == EmployeeViewMode.list,
                onTap: () => onChanged(EmployeeViewMode.list),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ViewModeButton extends StatelessWidget {
  const ViewModeButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
    this.label,
  });

  final IconData icon;
  final String? label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? themeExt.crimsonSoftBg : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 11 : 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected
                    ? themeExt.crimsonAccent.withValues(alpha: 0.55)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? themeExt.crimsonAccent
                      : themeExt.textSecondary,
                ),
                if (label != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? themeExt.textPrimary
                          : themeExt.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmployeeFilterChipRow extends StatelessWidget {
  const EmployeeFilterChipRow({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final EmployeeFilter selectedFilter;
  final ValueChanged<EmployeeFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            shape: const StadiumBorder(),
            selected: selectedFilter == EmployeeFilter.all,
            onSelected: (_) => onFilterSelected(EmployeeFilter.all),
          ),
          const SizedBox(width: 8),
          FilterChip(
            avatar: Icon(
              LucideIcons.award,
              size: 15,
              color: themeExt.highlightBadgeFg,
            ),
            label: const Text('High Experienced'),
            shape: const StadiumBorder(),
            selected: selectedFilter == EmployeeFilter.highlighted,
            selectedColor: themeExt.highlightBadgeBg,
            side: BorderSide(
              color: selectedFilter == EmployeeFilter.highlighted
                  ? themeExt.highlightBorder
                  : themeExt.neutralCardBorder,
            ),
            onSelected: (_) => onFilterSelected(EmployeeFilter.highlighted),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Active'),
            shape: const StadiumBorder(),
            selected: selectedFilter == EmployeeFilter.active,
            onSelected: (_) => onFilterSelected(EmployeeFilter.active),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Inactive'),
            shape: const StadiumBorder(),
            selected: selectedFilter == EmployeeFilter.inactive,
            onSelected: (_) => onFilterSelected(EmployeeFilter.inactive),
          ),
        ],
      ),
    );
  }
}
