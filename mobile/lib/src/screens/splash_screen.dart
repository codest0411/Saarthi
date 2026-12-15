import 'dart:async';
import 'dart:math';

import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Animated custom splash screen showcasing EchoGuard sonar, RoadSense lanes,
/// and VaaniKhata voice core in Saarthi's obsidian-marigold-teal palette.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _introController;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    _navTimer = Timer(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      final completed = ref.read(consentProvider).onboardingCompleted;
      context.go(completed ? '/home' : '/consent');
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _pulseController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );
    final scale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );

    return Scaffold(
      backgroundColor: SaarthiColors.obsidianBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              SaarthiColors.obsidianBg,
              Color(0xFF131D33),
              Color(0xFF1A1829),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Ambient glow orbs
            Positioned(
              top: -90,
              right: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      SaarthiColors.marigold.withValues(alpha: 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      SaarthiColors.mintTeal.withValues(alpha: 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: FadeTransition(
                    opacity: fade,
                    child: ScaleTransition(
                      scale: scale,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 190,
                            height: 190,
                            child: AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: _SaarthiEmblemPainter(
                                    progress: _pulseController.value,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 22),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                SaarthiColors.chalkText,
                                SaarthiColors.marigoldGlow,
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'SAARTHI',
                              style: TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4.0,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Listens to the engine • Feels the road • Keeps the books',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: SaarthiColors.slateMuted,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: SaarthiColors.navyElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: SaarthiColors.mintTeal.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.offline_bolt_rounded,
                                  size: 16,
                                  color: SaarthiColors.mintTeal,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'OFFLINE-FIRST ON-DEVICE AI',
                                  style: TextStyle(
                                    color: SaarthiColors.mintTeal,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          SizedBox(
                            width: 140,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: const LinearProgressIndicator(
                                minHeight: 4,
                                backgroundColor: SaarthiColors.navyElevated,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  SaarthiColors.marigold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaarthiEmblemPainter extends CustomPainter {
  const _SaarthiEmblemPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.46;

    // 1. Expanding EchoGuard acoustic radar rings
    for (var i = 0; i < 2; i++) {
      final t = (progress + i * 0.5) % 1.0;
      final radius = maxR * (0.55 + t * 0.45);
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = SaarthiColors.mintTeal.withValues(alpha: (1.0 - t) * 0.45);
      canvas.drawCircle(center, radius, ringPaint);
    }

    // 2. Outer metallic cockpit ring
    final baseCirclePaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          SaarthiColors.navyElevated,
          SaarthiColors.obsidianBg,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.66));
    canvas.drawCircle(center, maxR * 0.66, baseCirclePaint);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..shader = const SweepGradient(
        colors: [
          SaarthiColors.marigold,
          SaarthiColors.mintTeal,
          SaarthiColors.marigoldGlow,
          SaarthiColors.marigold,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.66));
    canvas.drawCircle(center, maxR * 0.66, rimPaint);

    // 3. RoadSense converging highway lane arc
    final roadPaint = Paint()
      ..color = SaarthiColors.marigold.withValues(alpha: 0.9)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftLane = Path()
      ..moveTo(center.dx - 24, center.dy + 34)
      ..quadraticBezierTo(center.dx - 10, center.dy + 12, center.dx - 5, center.dy - 4);
    final rightLane = Path()
      ..moveTo(center.dx + 24, center.dy + 34)
      ..quadraticBezierTo(center.dx + 10, center.dy + 12, center.dx + 5, center.dy - 4);
    canvas.drawPath(leftLane, roadPaint);
    canvas.drawPath(rightLane, roadPaint);

    // 4. VaaniKhata voice equalizer crest inside upper half
    final barPaint = Paint()
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    const heights = [12.0, 22.0, 30.0, 22.0, 12.0];
    for (var i = 0; i < heights.length; i++) {
      final offsetIdx = i - 2;
      final wave = 0.75 + 0.25 * sin((progress * 2 * pi) + i * 0.9);
      final h = heights[i] * wave;
      final x = center.dx + offsetIdx * 9.5;
      barPaint.color = i == 2 ? SaarthiColors.marigoldGlow : SaarthiColors.mintTeal;
      canvas.drawLine(
        Offset(x, center.dy - 14 - h / 2),
        Offset(x, center.dy - 14 + h / 2),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SaarthiEmblemPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
