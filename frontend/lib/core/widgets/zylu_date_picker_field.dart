import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

/// Reusable styled date selector field displaying formatted date and helper suffix.
class ZyluDatePickerField extends StatelessWidget {
  const ZyluDatePickerField({
    super.key,
    required this.label,
    required this.displayValue,
    required this.onTap,
    this.helperBadge,
  });

  final String label;
  final String displayValue;
  final VoidCallback onTap;
  final String? helperBadge;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: themeExt.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: const InputDecoration(
              prefixIcon: Icon(LucideIcons.calendar, size: 17),
              prefixIconConstraints: BoxConstraints(minWidth: 38, minHeight: 38),
              suffixIcon: Icon(LucideIcons.chevronDown, size: 17),
              suffixIconConstraints: BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  displayValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: themeExt.textPrimary,
                    fontSize: 13.5,
                  ),
                ),
                if (helperBadge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: themeExt.pillBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      helperBadge!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: themeExt.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
