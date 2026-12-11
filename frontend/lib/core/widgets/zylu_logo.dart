import 'package:flutter/material.dart';

/// Official Zylu brand mark widget rendered in headers and sidebars.
class ZyluLogo extends StatelessWidget {
  const ZyluLogo({
    super.key,
    this.size = 40,
    this.borderRadius = 10,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: const Color(0xFFDC2626).withValues(alpha: 0.45),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33DC2626),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/zylu_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
