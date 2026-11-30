import 'dart:math' as math;

import 'package:ai_chat_assistant/core/config/app_assets.dart';
import 'package:flutter/material.dart';

/// App bar avatar with a compact, deep-toned glow while the AI is active.
class GlowingAvatar extends StatefulWidget {
  final bool isActive;

  const GlowingAvatar({super.key, required this.isActive});

  @override
  State<GlowingAvatar> createState() => _GlowingAvatarState();
}

class _GlowingAvatarState extends State<GlowingAvatar>
    with TickerProviderStateMixin {
  static const _size = 42.0;
  static const _bleed = 8.0;

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  late final AnimationController _fade =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed) _spin.stop();
      });

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _start();
  }

  @override
  void didUpdateWidget(GlowingAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;
    widget.isActive ? _start() : _fade.reverse();
  }

  void _start() {
    _spin.repeat();
    _fade.forward();
  }

  @override
  void dispose() {
    _spin.dispose();
    _fade.dispose();
    super.dispose();
  }

  /// Darkens a color slightly so the glow stays saturated and visible instead of milky.
  Color _deepen(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.15, 0.85))
        .withSaturation((hsl.saturation + 0.1).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: _size,
      height: _size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _fade]),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: ClipOval(
            child: Image.asset(
              AppAssets.logoSmall,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        builder: (context, child) {
          final intensity = Curves.easeInOut.transform(_fade.value);
          final pulse = 0.5 + 0.5 * math.sin(_spin.value * math.pi * 4);
          final glow = intensity * (0.55 + 0.45 * pulse);

          final deepA = _deepen(scheme.primary, 0.14);
          final deepB = _deepen(scheme.tertiary, 0.14);
          final idle = deepA.withValues(alpha: 0.75);
          final colorA = Color.lerp(idle, deepA, intensity)!;
          final colorB = Color.lerp(idle, deepB, intensity)!;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: -_bleed,
                top: -_bleed,
                right: -_bleed,
                bottom: -_bleed,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GlowHaloPainter(
                      colorA: colorA,
                      colorB: colorB,
                      rotation: _spin.value * 2 * math.pi,
                      glow: glow,
                      avatarRadius: _size / 2,
                    ),
                  ),
                ),
              ),
              CustomPaint(
                painter: _RingPainter(
                  colorA: colorA,
                  colorB: colorB,
                  rotation: _spin.value * 2 * math.pi,
                  strokeWidth: 1.5 + 1.0 * intensity,
                ),
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GlowHaloPainter extends CustomPainter {
  final Color colorA;
  final Color colorB;
  final double rotation;
  final double glow;
  final double avatarRadius;

  const _GlowHaloPainter({
    required this.colorA,
    required this.colorB,
    required this.rotation,
    required this.glow,
    required this.avatarRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (glow <= 0.01) return;

    final center = Offset(size.width / 2, size.height / 2);
    // Snug radius right outside the 21px avatar radius.
    final radius = avatarRadius + 1.5 + (1.5 * glow);
    final rect = Rect.fromCircle(center: center, radius: radius + 6);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 + (2.0 * glow)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.5 + (2.5 * glow))
      ..shader = SweepGradient(
        colors: [
          colorA.withValues(alpha: 0.9 * glow),
          colorB.withValues(alpha: 0.85 * glow),
          colorA.withValues(alpha: 0.9 * glow),
        ],
        transform: GradientRotation(rotation),
      ).createShader(rect);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_GlowHaloPainter old) =>
      old.colorA != colorA ||
      old.colorB != colorB ||
      old.rotation != rotation ||
      old.glow != glow ||
      old.avatarRadius != avatarRadius;
}

class _RingPainter extends CustomPainter {
  final Color colorA;
  final Color colorB;
  final double rotation;
  final double strokeWidth;

  const _RingPainter({
    required this.colorA,
    required this.colorB,
    required this.rotation,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        colors: [colorA, colorB, colorA],
        transform: GradientRotation(rotation),
      ).createShader(rect);

    canvas.drawCircle(
      rect.center,
      (size.shortestSide - strokeWidth) / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.colorA != colorA ||
      old.colorB != colorB ||
      old.rotation != rotation ||
      old.strokeWidth != strokeWidth;
}
