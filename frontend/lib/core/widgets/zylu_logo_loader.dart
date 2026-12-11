import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'zylu_logo.dart';

/// Signature Zylu brand loader featuring the Zylu logo inside a rotating
/// crimson-red arc ring with a subtle breathing pulse.
class ZyluLogoLoader extends StatefulWidget {
  const ZyluLogoLoader({
    super.key,
    this.size = 64,
    this.message,
  });

  final double size;
  final String? message;

  @override
  State<ZyluLogoLoader> createState() => _ZyluLogoLoaderState();
}

class _ZyluLogoLoaderState extends State<ZyluLogoLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final ringSize = widget.size;
    final logoSize = ringSize * 0.64;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: ringSize,
          height: ringSize,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse =
                  0.96 + 0.04 * math.sin(_controller.value * 2 * math.pi);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: _controller.value * 2 * math.pi,
                    child: CustomPaint(
                      size: Size.square(ringSize),
                      painter: _CrimsonRingPainter(
                        trackColor: themeExt.neutralCardBorder,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: pulse,
                    child: child,
                  ),
                ],
              );
            },
            child: ZyluLogo(
              size: logoSize,
              borderRadius: logoSize * 0.24,
            ),
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 14),
          Text(
            widget.message!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: themeExt.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _CrimsonRingPainter extends CustomPainter {
  const _CrimsonRingPainter({required this.trackColor});

  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 3;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0x00DC2626),
          Color(0xFFDC2626),
          Color(0xFFF87171),
        ],
        stops: [0.0, 0.72, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    canvas.drawArc(rect, 0, math.pi * 1.45, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _CrimsonRingPainter oldDelegate) => false;
}
