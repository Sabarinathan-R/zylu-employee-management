import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Reusable styled dropdown form field with Lucide icons.
class ZyluDropdownField<T> extends StatelessWidget {
  const ZyluDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.validator,
    this.prefixIcon = LucideIcons.shieldCheck,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? Function(T?)? validator;
  final IconData prefixIcon;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: themeExt.elevatedSurface,
          icon: const Icon(LucideIcons.chevronDown, size: 17),
          hint: hint != null
              ? Text(
                  hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: themeExt.textMuted, fontSize: 13.5),
                )
              : null,
          style: TextStyle(color: themeExt.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Icon(prefixIcon, size: 17),
          ),
          items: items,
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}
