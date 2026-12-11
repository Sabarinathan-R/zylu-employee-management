import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/employee.dart';

class DeleteEmployeeDialog extends StatelessWidget {
  const DeleteEmployeeDialog({
    super.key,
    required this.employee,
  });

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return AlertDialog(
      title: Row(
        children: [
          Icon(LucideIcons.trash2, size: 19, color: themeExt.crimsonAccent),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Delete Employee',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: Text(
        'Remove ${employee.fullName} (${employee.employeeCode}) from the Zylu directory?',
        style: TextStyle(color: themeExt.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
