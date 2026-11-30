import 'package:ai_chat_assistant/core/config/app_assets.dart';
import 'package:flutter/material.dart';

/// Small round app logo shown at the start of every assistant reply.
/// [size] is the total outer diameter in logical pixels, ring included.
class AssistantLogo extends StatelessWidget {
  final double size;

  const AssistantLogo({super.key, this.size = 25});

  static const _ringWidth = 1.0;
  static const _gap = 1.5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Space taken on each side by the ring and the gap inside it.
    const inset = _ringWidth + _gap;
    final imageSize = size - inset * 2;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(_gap),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.5),
          width: _ringWidth,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          AppAssets.logoFor(imageSize),
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}