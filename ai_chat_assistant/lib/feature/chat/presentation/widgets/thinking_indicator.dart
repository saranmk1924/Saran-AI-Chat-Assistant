import 'dart:async';

import 'package:flutter/material.dart';

/// Shown while the AI is preparing its first words: a shimmering status
/// phrase that changes every couple of seconds, over two skeleton lines.
class ThinkingIndicator extends StatefulWidget {
  const ThinkingIndicator({super.key});

  @override
  State<ThinkingIndicator> createState() => _ThinkingIndicatorState();
}

class _ThinkingIndicatorState extends State<ThinkingIndicator>
    with SingleTickerProviderStateMixin {
  static const _phrases = [
    'Thinking…',
    'Connecting the dots…',
    'Putting it together…',
  ];

  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..repeat();

  late final Timer _phraseTimer;
  int _phraseIndex = 0;

  @override
  void initState() {
    super.initState();
    _phraseTimer = Timer.periodic(const Duration(milliseconds: 1900), (_) {
      if (!mounted) return;
      setState(() => _phraseIndex = (_phraseIndex + 1) % _phrases.length);
    });
  }

  @override
  void dispose() {
    _phraseTimer.cancel();
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = Color.lerp(scheme.primary, Colors.white, 0.45)!;

    final phrase = AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      child: Row(
        key: ValueKey(_phraseIndex),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 16,
            color: Colors.white, // colour comes from the shimmer mask
          ),
          const SizedBox(width: 8),
          Text(
            _phrases[_phraseIndex],
            style: const TextStyle(
              color: Colors.white, // colour comes from the shimmer mask
              fontSize: 16,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _shimmer,
      child: phrase,
      builder: (context, phraseWidget) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inside AnimatedBuilder -> Column:
            _Shimmer(
              progress: Curves.easeInOut.transform(_shimmer.value),
              base: scheme.onSurfaceVariant.withValues(alpha: 0.78),
              highlight: highlight,
              child: phraseWidget!,
            ),
            const SizedBox(height: 14),
            _Shimmer(
              progress: Curves.easeInOut.transform(
                (_shimmer.value - 0.12) % 1.0,
              ),
              base: scheme.onSurfaceVariant.withValues(alpha: 0.24),
              highlight: highlight.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SkeletonBar(widthFactor: 0.94, height: 12),
                  SizedBox(height: 11),
                  _SkeletonBar(widthFactor: 0.74, height: 12),
                  SizedBox(height: 11),
                  _SkeletonBar(widthFactor: 0.48, height: 12),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  final double widthFactor;
  final double height;

  const _SkeletonBar({required this.widthFactor, this.height = 12});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white, // colour comes from the shimmer mask
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }
}

/// Paints [child] in [base] colour with a [highlight] band sliding across it.
class _Shimmer extends StatelessWidget {
  final double progress; // 0..1, loops
  final Color base;
  final Color highlight;
  final Widget child;

  const _Shimmer({
    required this.progress,
    required this.base,
    required this.highlight,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(
        colors: [base, highlight, base],
        stops: const [0.35, 0.5, 0.65],
        transform: _SlideGradient(-1 + 2 * progress),
      ).createShader(bounds),
      child: child,
    );
  }
}

class _SlideGradient extends GradientTransform {
  final double percent;

  const _SlideGradient(this.percent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * percent, 0, 0);
  }
}
