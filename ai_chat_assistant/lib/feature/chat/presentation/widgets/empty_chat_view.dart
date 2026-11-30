import 'package:ai_chat_assistant/core/common_widget/assistant_logo.dart';
import 'package:flutter/material.dart';

class EmptyChatView extends StatelessWidget {
  final ValueChanged<String> onSuggestion;

  const EmptyChatView({super.key, required this.onSuggestion});

  static const _suggestions = <_Suggestion>[
    _Suggestion(
      Icons.lightbulb_outline,
      'Explain BLoC and Cubit in simple words',
    ),
    _Suggestion(Icons.compare_arrows, 'Compare REST and GraphQL'),
    _Suggestion(
      Icons.rocket_launch_outlined,
      'Suggest a Flutter project idea for my portfolio',
    ),
  ];

  // On big screens the content stays in a column of this width.
  static const _maxContentWidth = 720.0;
  static const _desktopSuggestionMaxWidth = 460.0;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final headline = theme.textTheme.headlineLarge?.copyWith(
      fontWeight: FontWeight.w300,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Two columns only when the area is short AND wider than tall
          // (a phone held sideways). A desktop window is tall enough for
          // the normal layout.
          final isTwoColumn =
              constraints.maxWidth > constraints.maxHeight &&
              constraints.maxHeight < 480;

          final isDesktopWidth = constraints.maxWidth >= 700 && !isTwoColumn;

          // A bigger logo only on large screens (never on phones).
          final isLargeScreen =
              constraints.maxWidth >= 700 && constraints.maxHeight >= 700;
          final logoSize = isTwoColumn ? 88.0 : (isLargeScreen ? 140.0 : 120.0);

          final hero = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AssistantLogo(size: logoSize),
                SizedBox(height: isTwoColumn ? 12 : 20),
                Text(_greeting(), textAlign: TextAlign.center, style: headline),
                Text(
                  'What can I help with?',
                  textAlign: TextAlign.center,
                  style: headline?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          );

          final suggestionsList = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isDesktopWidth
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
            children: [
              for (final s in _suggestions)
                _SuggestionRow(
                  suggestion: s,
                  centered: isDesktopWidth,
                  onTap: () => onSuggestion(s.text),
                ),
            ],
          );

          final suggestions = isDesktopWidth
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _desktopSuggestionMaxWidth,
                    ),
                    child: suggestionsList,
                  ),
                )
              : suggestionsList;

          final content = isTwoColumn
              ? Row(
                  children: [
                    Expanded(child: Center(child: hero)),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: suggestions,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: Center(child: hero)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: suggestions,
                    ),
                  ],
                );

          // Centered column on big screens; fills the width on phones.
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTwoColumn ? double.infinity : _maxContentWidth,
              ),
              // Fills the screen when there is room, scrolls when there isn't.
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(child: content),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Suggestion {
  final IconData icon;
  final String text;

  const _Suggestion(this.icon, this.text);
}

class _SuggestionRow extends StatelessWidget {
  final _Suggestion suggestion;
  final bool centered;
  final VoidCallback onTap;

  const _SuggestionRow({
    required this.suggestion,
    required this.onTap,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisSize: centered ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: centered
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                suggestion.icon,
                size: 22,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 16),
              if (centered)
                Flexible(
                  child: Text(
                    suggestion.text,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              else
                Expanded(
                  child: Text(
                    suggestion.text,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
