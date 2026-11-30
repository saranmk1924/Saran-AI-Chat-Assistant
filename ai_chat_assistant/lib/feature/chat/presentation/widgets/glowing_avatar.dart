import 'dart:math' as math;

import 'package:ai_chat_assistant/core/config/app_assets.dart';
import 'package:flutter/material.dart';

/// App bar avatar that glows while the AI is thinking or responding.
class GlowingAvatar extends StatefulWidget {
  final bool isActive;

  const GlowingAvatar({super.key, required this.isActive});

  @override
  State<GlowingAvatar> createState() => _GlowingAvatarState();
}

class _GlowingAvatarState extends State<GlowingAvatar>
    with TickerProviderStateMixin {
  static const _size = 42.0;

  // Drives the rotating ring and the pulse. Runs only while active.
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  // Fades the whole effect in and out (0 = idle look, 1 = full glow).
  late final AnimationController _fade =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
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
        // Two soft pulses per full rotation of the ring.
        final pulse = 0.5 + 0.5 * math.sin(_spin.value * math.pi * 4);
        final glow = intensity * (0.55 + 0.45 * pulse);

        final idle = scheme.primary.withValues(alpha: 0.7);
        final colorA = Color.lerp(idle, scheme.primary, intensity)!;
        final colorB = Color.lerp(idle, scheme.tertiary, intensity)!;

        return Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.45 * glow),
                blurRadius: 5 + 5 * glow,
                spreadRadius: 0.5 + 1 * glow,
              ),
              BoxShadow(
                color: scheme.tertiary.withValues(alpha: 0.28 * glow),
                blurRadius: 8 + 4 * glow,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _RingPainter(
              colorA: colorA,
              colorB: colorB,
              rotation: _spin.value * 2 * math.pi,
              strokeWidth: 1.2 + 0.8 * intensity,
            ),
            child: child,
          ),
        );
      },
    );
  }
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
