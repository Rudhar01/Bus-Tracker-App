import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Detailed 3D-styled miniature bus marker painted with roof AC unit,
/// panoramic windshield, side windows, headlights, taillights, and shadow.
class Bus3DMarkerWidget extends StatelessWidget {
  const Bus3DMarkerWidget({
    super.key,
    required this.label,
    required this.headingDegrees,
    required this.bodyColor,
    required this.badgeColor,
    this.isSelected = false,
  });

  final String label;
  final double headingDegrees;
  final Color bodyColor;
  final Color badgeColor;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isSelected)
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bodyColor.withValues(alpha: 0.24),
                    border: Border.all(
                      color: bodyColor.withValues(alpha: 0.7),
                      width: 1.8,
                    ),
                  ),
                ),
              Transform.rotate(
                angle: headingDegrees * math.pi / 180.0,
                child: CustomPaint(
                  size: const Size(30, 42),
                  painter: _Bus3DPainter(bodyColor: bodyColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bus3DPainter extends CustomPainter {
  _Bus3DPainter({required this.bodyColor});

  final Color bodyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1) Ground shadow for 3D elevation
    final shadowRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(3, 4, w - 3, h - 3),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      shadowRRect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // 2) Lower chassis / side skirts (darker shade for 3D depth)
    final darker = HSLColor.fromColor(bodyColor)
        .withLightness(
          (HSLColor.fromColor(bodyColor).lightness - 0.16).clamp(0.08, 0.9),
        )
        .toColor();
    final lighter = HSLColor.fromColor(bodyColor)
        .withLightness(
          (HSLColor.fromColor(bodyColor).lightness + 0.12).clamp(0.1, 0.95),
        )
        .toColor();

    final chassisRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2.5, 2, w - 5, h - 4),
      const Radius.circular(7),
    );
    canvas.drawRRect(chassisRect, Paint()..color = darker);

    // Side mirrors near front (top of sprite since 0 deg = North)
    final mirrorPaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0.5, 8, 2.5, 5),
        const Radius.circular(1),
      ),
      mirrorPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 3, 8, 2.5, 5),
        const Radius.circular(1),
      ),
      mirrorPaint,
    );

    // 3) Main 3D roof body with gradient highlight
    final roofRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 3, w - 8, h - 7),
      const Radius.circular(5.5),
    );
    final roofPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [lighter, bodyColor, darker],
      ).createShader(roofRect.outerRect);
    canvas.drawRRect(roofRect, roofPaint);

    // Crisp white roof rim highlight
    canvas.drawRRect(
      roofRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.65),
    );

    // 4) Panoramic front windshield (top edge = forward direction)
    final windshieldPath = Path()
      ..moveTo(5.5, 4.5)
      ..lineTo(w - 5.5, 4.5)
      ..lineTo(w - 6.5, 11.5)
      ..lineTo(6.5, 11.5)
      ..close();
    canvas.drawPath(
      windshieldPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
        ).createShader(Rect.fromLTWH(5, 4, w - 10, 8)),
    );
    // Windshield glass reflection streak
    canvas.drawLine(
      const Offset(8, 6.2),
      Offset(w * 0.45, 9.8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );

    // 5) Side window strips (left & right)
    final sideWinPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3.0, 12.5, 1.5, h - 20),
        const Radius.circular(1),
      ),
      sideWinPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 4.5, 12.5, 1.5, h - 20),
        const Radius.circular(1),
      ),
      sideWinPaint,
    );

    // 6) Roof AC Pod & Skylight hatch for realistic 3D bus detail
    final acRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(7.2, 15, w - 14.4, 9.5),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(
      acRect,
      Paint()..color = Colors.white.withValues(alpha: 0.88),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(9.2, 17, w - 18.4, 5.5),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFCBD5E1),
    );

    // Rear roof hatch
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8.5, h - 13.5, w - 17, 5),
        const Radius.circular(1.5),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    // 7) Bright front headlights & rear brake taillights
    final headlightPaint = Paint()..color = const Color(0xFFFEF08A);
    canvas.drawCircle(const Offset(6.5, 3.2), 1.6, headlightPaint);
    canvas.drawCircle(Offset(w - 6.5, 3.2), 1.6, headlightPaint);

    final taillightPaint = Paint()..color = const Color(0xFFEF4444);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5.2, h - 4.2, 3.6, 1.8),
        const Radius.circular(0.8),
      ),
      taillightPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - 8.8, h - 4.2, 3.6, 1.8),
        const Radius.circular(0.8),
      ),
      taillightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _Bus3DPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor;
}
