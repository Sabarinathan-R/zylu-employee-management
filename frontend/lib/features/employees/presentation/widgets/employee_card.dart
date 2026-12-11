import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/employee.dart';

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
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
    const double borderWidth = 1.0;

    final joinedFormatted = DateFormat('MMM d, yyyy').format(employee.joinedAt);
    final tenureText = employee.resolvedTenureLabel(asOf: asOfDate);

    return Card(
      key: ValueKey('employee-card-${employee.id}'),
      elevation: 0,
      margin: EdgeInsets.zero,
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EmployeeAvatar(
                      fullName: employee.fullName,
                      isHighlighted: isHighlighted,
                      isActive: employee.isActive,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: employee.isActive
                                  ? themeExt.textPrimary
                                  : themeExt.inactiveText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${employee.designation} · ${employee.department}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: themeExt.textSecondary,
                              fontWeight: FontWeight.w500,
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
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    EmployeeTenureBadge(
                      isHighlighted: isHighlighted,
                      isActive: employee.isActive,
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
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Divider(height: 1, color: themeExt.neutralCardBorder),
                const SizedBox(height: 10),
                EmployeeMetaRow(icon: LucideIcons.mail, label: employee.email),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: EmployeeMetaRow(
                        icon: LucideIcons.calendar,
                        label: 'Joined $joinedFormatted',
                      ),
                    ),
                    Text(
                      tenureText,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isHighlighted
                            ? themeExt.highlightBadgeFg
                            : themeExt.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({
    super.key,
    required this.fullName,
    required this.isHighlighted,
    required this.isActive,
  });

  final String fullName;
  final bool isHighlighted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (fullName.isNotEmpty ? fullName[0].toUpperCase() : '?');

    final Color bg;
    final Color fg;
    if (isActive) {
      bg = themeExt.crimsonAccent;
      fg = Colors.white;
    } else {
      bg = themeExt.pillBg;
      fg = themeExt.textSecondary;
    }

    return CircleAvatar(
      radius: 21,
      backgroundColor: bg,
      child: Text(
        initials,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
        ),
      ),
    );
  }
}

class EmployeeTenureBadge extends StatelessWidget {
  const EmployeeTenureBadge({
    super.key,
    required this.isHighlighted,
    required this.isActive,
  });

  final bool isHighlighted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    if (isHighlighted) {
      return EmployeePillBadge(
        icon: LucideIcons.award,
        label: 'High Experienced',
        backgroundColor: themeExt.highlightBadgeBg,
        foregroundColor: themeExt.highlightBadgeFg,
        borderColor: themeExt.highlightBorder,
      );
    }

    if (isActive) {
      return EmployeePillBadge(
        icon: LucideIcons.circleCheck,
        label: 'Active',
        backgroundColor: themeExt.activeStatusBg,
        foregroundColor: themeExt.activeStatusFg,
      );
    }

    return EmployeePillBadge(
      icon: LucideIcons.pauseCircle,
      label: 'Inactive',
      backgroundColor: themeExt.pillBg,
      foregroundColor: themeExt.textSecondary,
    );
  }
}

class EmployeePillBadge extends StatelessWidget {
  const EmployeePillBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: foregroundColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployeeActionMenu extends StatelessWidget {
  const EmployeeActionMenu({
    super.key,
    required this.isActive,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  final bool isActive;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return PopupMenuButton<String>(
      tooltip: 'Employee actions',
      color: themeExt.elevatedSurface,
      icon: Icon(
        LucideIcons.moreVertical,
        size: 18,
        color: themeExt.textSecondary,
      ),
      onSelected: (action) {
        switch (action) {
          case 'edit':
            onEdit();
          case 'toggle':
            onToggleStatus();
          case 'delete':
            onDelete();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(LucideIcons.pencil, size: 16, color: themeExt.textSecondary),
              const SizedBox(width: 10),
              const Text('Edit Details'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'toggle',
          child: Row(
            children: [
              Icon(
                isActive ? LucideIcons.userX : LucideIcons.userCheck,
                size: 16,
                color: themeExt.textSecondary,
              ),
              const SizedBox(width: 10),
              Text(isActive ? 'Mark Inactive' : 'Mark Active'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(LucideIcons.trash2, size: 16, color: themeExt.crimsonAccent),
              const SizedBox(width: 10),
              Text('Delete', style: TextStyle(color: themeExt.crimsonAccent)),
            ],
          ),
        ),
      ],
    );
  }
}

class EmployeeMetaRow extends StatelessWidget {
  const EmployeeMetaRow({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Row(
      children: [
        Icon(icon, size: 13.5, color: themeExt.textMuted),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: themeExt.textSecondary),
          ),
        ),
      ],
    );
  }
}
