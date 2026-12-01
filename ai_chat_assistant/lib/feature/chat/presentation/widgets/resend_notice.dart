import 'package:flutter/material.dart';

/// Small row under the user's last message when it got no answer.
class ResendNotice extends StatelessWidget {
  final VoidCallback onResend;

  const ResendNotice({super.key, required this.onResend});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight, // same side as the user's bubble
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: TextButton.icon(
          onPressed: onResend,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('No reply yet · Resend'),
          style: TextButton.styleFrom(
            foregroundColor: scheme.primary,
            visualDensity: VisualDensity.compact,
          ),
        ),
      ),
    );
  }
}