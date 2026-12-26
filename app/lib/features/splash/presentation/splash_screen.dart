import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';

/// Animated launch screen that expands the circular BusSync emblem backdrop,
/// drives the bus along the perspective road off-screen, and reveals the
/// BusSync brand screen before routing to Onboarding / Login / Home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _completeTimer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _completeTimer = Timer(const Duration(milliseconds: 450), _finish);
      }
    });
    _controller.forward();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    ref.read(splashCompleteProvider.notifier).markComplete();
  }

  @override
  void dispose() {
    _completeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final emblemSize = math.min(size.width * 0.60, 240.0);
    final circleBaseDiameter = emblemSize * 0.82;
    final screenDiagonal = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final maxCircleScale = (screenDiagonal * 1.18) / circleBaseDiameter;

    // Exact alignment ratios matching 768x768 emblem & 600x380 bus cutout
    final busWidth = emblemSize * (600.0 / 768.0);
    final busHeight = emblemSize * (380.0 / 768.0);
    final busRestOffsetY = emblemSize * (4.0 / 768.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Scaffold(
        backgroundColor: const Color(0xFFEBF3F5),
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;

            // Phase 1 (400ms -> 1450ms): Background dark-teal circle expands to fill screen
            final expandRaw = ((t - 0.114) / 0.30).clamp(0.0, 1.0);
            final expandEase = Curves.easeInOutCubic.transform(expandRaw);
            final circleScale = 1.0 + (maxCircleScale - 1.0) * expandEase;

            // Outer white ring + mint Wi-Fi arcs fade cleanly as circle expands
            final emblemFadeRaw = ((t - 0.129) / 0.129).clamp(0.0, 1.0);
            final emblemOpacity = 1.0 - Curves.easeOut.transform(emblemFadeRaw);
            final emblemScale = 1.0 + 0.35 * emblemFadeRaw;

            // Phase 2 (600ms -> 1800ms): Bus drives along diagonal road off right edge
            final driveRaw = ((t - 0.171) / 0.343).clamp(0.0, 1.0);
            final driveEase = Curves.easeInCubic.transform(driveRaw);
            final driveDistanceX = size.width * 0.92;
            final driveDistanceY = size.width * 0.16;
            final busDx = driveEase * driveDistanceX;
            final busDy = busRestOffsetY + driveEase * driveDistanceY;
            final busOpacity = driveRaw > 0.90
                ? (1.0 - ((driveRaw - 0.90) / 0.10)).clamp(0.0, 1.0)
                : 1.0;

            // Subtle road visibility while expanding & driving
            final roadOpacity = driveRaw < 0.05
                ? (expandRaw * 0.65).clamp(0.0, 0.65)
                : (0.65 * (1.0 - ((t - 0.457) / 0.143).clamp(0.0, 1.0)));

            // Phase 3 (2100ms -> 3000ms / 2800ms -> 3350ms): App name appears 1s later
            final revealRaw = ((t - 0.600) / 0.257).clamp(0.0, 1.0);
            final revealEase = Curves.easeOutCubic.transform(revealRaw);
            final badgeRaw = ((t - 0.800) / 0.157).clamp(0.0, 1.0);
            final badgeEase = Curves.easeOut.transform(badgeRaw);

            return Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                // 1. Expanding deep charcoal-teal circle backdrop
                Center(
                  child: Transform.scale(
                    scale: circleScale,
                    child: Container(
                      width: circleBaseDiameter,
                      height: circleBaseDiameter,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(0.35, -0.35),
                          radius: 0.95,
                          colors: [
                            Color(0xFF134E48),
                            Color(0xFF103234),
                            Color(0xFF0C1C20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Extending perspective road across the expanded circle
                if (roadOpacity > 0.01)
                  Opacity(
                    opacity: roadOpacity,
                    child: CustomPaint(
                      size: size,
                      painter: _PerspectiveRoadPainter(
                        dashOffset: driveEase * 120.0,
                      ),
                    ),
                  ),

                // 3. Brand reveal ("BusSync") unveiled behind the departing bus
                if (revealEase > 0.01)
                  Center(
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: revealEase.clamp(0.01, 1.0),
                        child: SizedBox(
                          width: size.width,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.2,
                                    height: 1.05,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Bus',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    TextSpan(
                                      text: 'Sync',
                                      style: TextStyle(
                                        color: AppColors.busAmber,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Opacity(
                                opacity: badgeEase,
                                child: Transform.translate(
                                  offset: Offset(0, (1 - badgeEase) * 8),
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Real-time city & campus transit',
                                        style: TextStyle(
                                          color: Color(0xFFCBD5E1),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.running.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: AppColors.running.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              size: 8,
                                              color: AppColors.secondaryDark,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'LIVE FLEET SYNC',
                                              style: TextStyle(
                                                color: AppColors.secondaryDark,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.9,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // 4. Initial circular emblem (fades smoothly into expanding circle)
                if (emblemOpacity > 0.01)
                  Center(
                    child: Opacity(
                      opacity: emblemOpacity,
                      child: Transform.scale(
                        scale: emblemScale,
                        child: Image.asset(
                          'assets/images/bussync_emblem.png',
                          width: emblemSize,
                          height: emblemSize,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                // 5. Moving Bus layer driving down the road & out of screen
                if (busOpacity > 0.01)
                  Center(
                    child: Opacity(
                      opacity: busOpacity,
                      child: Transform.translate(
                        offset: Offset(busDx, busDy),
                        child: Image.asset(
                          'assets/images/bussync_bus_layer.png',
                          width: busWidth,
                          height: busHeight,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                // 6. Subtle bottom loading indicator after title appears
                Positioned(
                  bottom: 40,
                  child: Opacity(
                    opacity: badgeEase,
                    child: const Text(
                      'Connecting to live fleet…',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PerspectiveRoadPainter extends CustomPainter {
  const _PerspectiveRoadPainter({required this.dashOffset});

  final double dashOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.50;
    final slopeY = size.width * 0.16;

    // Angled road ribbon matching the logo road slope
    final roadPath = Path()
      ..moveTo(-20, cy + 12 - slopeY * 0.55)
      ..lineTo(size.width + 20, cy + 28 + slopeY * 0.55)
      ..lineTo(size.width + 20, cy + 115 + slopeY * 0.55)
      ..lineTo(-20, cy + 60 - slopeY * 0.55)
      ..close();

    final roadPaint = Paint()
      ..color = const Color(0xFF0A171A).withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    canvas.drawPath(roadPath, roadPaint);

    // Subtle top edge highlight
    final edgePaint = Paint()
      ..color = AppColors.busAmber.withValues(alpha: 0.30)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(-20, cy + 12 - slopeY * 0.55),
      Offset(size.width + 20, cy + 28 + slopeY * 0.55),
      edgePaint,
    );

    // Dashed lane line
    final dashPaint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.38)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final start = Offset(-40, cy + 38 - slopeY * 0.55);
    final end = Offset(size.width + 40, cy + 72 + slopeY * 0.55);
    final totalDx = end.dx - start.dx;
    final totalDy = end.dy - start.dy;
    final len = math.sqrt(totalDx * totalDx + totalDy * totalDy);
    final ux = totalDx / len;
    final uy = totalDy / len;

    const dashLen = 28.0;
    const gapLen = 24.0;
    const stride = dashLen + gapLen;
    var dist = -(dashOffset % stride);

    while (dist < len) {
      final d0 = math.max(0.0, dist);
      final d1 = math.min(len, dist + dashLen);
      if (d1 > d0) {
        canvas.drawLine(
          Offset(start.dx + ux * d0, start.dy + uy * d0),
          Offset(start.dx + ux * d1, start.dy + uy * d1),
          dashPaint,
        );
      }
      dist += stride;
    }
  }

  @override
  bool shouldRepaint(covariant _PerspectiveRoadPainter oldDelegate) {
    return oldDelegate.dashOffset != dashOffset;
  }
}
