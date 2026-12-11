import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/employee.dart';
import 'employee_card.dart';

/// Compact executive list-row representation for an employee.
class EmployeeListRow extends StatelessWidget {
  const EmployeeListRow({
    super.key,
    required this.employee,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
    this.asOfDate,
  });

  final Employee employee;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final DateTime? asOfDate;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final isHighlighted = employee.isHighlighted(asOf: asOfDate);

    final Color surfaceColor = employee.isActive
        ? themeExt.neutralCardSurface
        : themeExt.inactiveSurface;
    final Color borderColor = employee.isActive
        ? themeExt.neutralCardBorder
        : themeExt.inactiveBorder;

    final joinedFormatted = DateFormat('MMM d, yyyy').format(employee.joinedAt);
    final tenureText = employee.resolvedTenureLabel(asOf: asOfDate);

    return Container(
      key: ValueKey('employee-list-row-${employee.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: 1.0,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 680;
          if (isWide) {
            return Row(
              children: [
                EmployeeAvatar(
                  fullName: employee.fullName,
                  isHighlighted: isHighlighted,
                  isActive: employee.isActive,
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: employee.isActive
                              ? themeExt.textPrimary
                              : themeExt.inactiveText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${employee.employeeCode} · ${employee.email}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: themeExt.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.department,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: themeExt.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        employee.designation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: themeExt.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenureText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isHighlighted
                              ? themeExt.highlightBadgeFg
                              : themeExt.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Joined $joinedFormatted',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: themeExt.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 176,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: EmployeeTenureBadge(
                      isHighlighted: isHighlighted,
                      isActive: employee.isActive,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                EmployeeActionMenu(
                  isActive: employee.isActive,
                  onEdit: onEdit,
                  onToggleStatus: onToggleStatus,
                  onDelete: onDelete,
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EmployeeAvatar(
                    fullName: employee.fullName,
                    isHighlighted: isHighlighted,
                    isActive: employee.isActive,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: employee.isActive
                                ? themeExt.textPrimary
                                : themeExt.inactiveText,
                          ),
                        ),
                        Text(
                          '${employee.designation} · ${employee.department}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: themeExt.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  EmployeeActionMenu(
                    isActive: employee.isActive,
                    onEdit: onEdit,
                    onToggleStatus: onToggleStatus,
                    onDelete: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  EmployeeTenureBadge(
                    isHighlighted: isHighlighted,
                    isActive: employee.isActive,
                  ),
                  EmployeePillBadge(
                    icon: LucideIcons.clock,
                    label: tenureText,
                    backgroundColor: themeExt.pillBg,
                    foregroundColor: isHighlighted
                        ? themeExt.highlightBadgeFg
                        : themeExt.pillText,
                  ),
                  EmployeePillBadge(
                    icon: LucideIcons.hash,
                    label: employee.employeeCode,
                    backgroundColor: themeExt.pillBg,
                    foregroundColor: themeExt.textSecondary,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
