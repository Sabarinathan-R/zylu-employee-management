import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable styled text input field with consistent executive theme and Lucide icon support.
class ZyluTextField extends StatelessWidget {
  const ZyluTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.suffix,
    this.errorText,
    this.autovalidateMode,
    this.contentPadding,
    this.prefixIconConstraints,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final String? errorText;
  final AutovalidateMode? autovalidateMode;
  final EdgeInsetsGeometry? contentPadding;
  final BoxConstraints? prefixIconConstraints;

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
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autovalidateMode: autovalidateMode,
          onChanged: onChanged,
          style: TextStyle(
            color: themeExt.textPrimary,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon, size: 17),
            prefixIconConstraints: prefixIconConstraints,
            contentPadding: contentPadding,
            suffixIcon: suffix,
            errorText: errorText,
          ),
          validator: validator,
        ),
      ],
    );
  }
}
