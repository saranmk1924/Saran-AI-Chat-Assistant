import 'package:ai_chat_assistant/core/common_widget/app_snackbar.dart';
import 'package:ai_chat_assistant/core/common_widget/assistant_logo.dart';
import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/markdown_math.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/thinking_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:url_launcher/url_launcher.dart';

class MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isStreaming;
  final bool isWaiting;
  final bool showActions;

  const MessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
    this.isWaiting = false,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: child,
        ),
      ),
      child: isUser
          ? _UserMessage(text: message.text)
          : _AssistantMessage(
              text: message.text,
              isStreaming: isStreaming,
              isWaiting: isWaiting,
              showActions: showActions,
            ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  final String text;

  const _UserMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.8,
            ),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(6),
              ),
            ),
            child: SelectableText(
              text,
              style: TextStyle(
                color: scheme.onPrimaryContainer,
                fontSize: 16,
                height: 1.4,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Copy',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            color: scheme.onSurfaceVariant,
            icon: const Icon(Icons.content_copy_outlined),
            onPressed: () => _copyText(context, text),
          ),
        ],
      ),
    );
  }
}

class _AssistantMessage extends StatelessWidget {
  final String text;
  final bool isStreaming;
  final bool isWaiting;
  final bool showActions;

  const _AssistantMessage({
    required this.text,
    required this.isStreaming,
    required this.isWaiting,
    required this.showActions,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AssistantLogo(),
          const SizedBox(height: 8),
          if (isWaiting)
            const ThinkingIndicator()
          else
            _AssistantMarkdown(text: text, isStreaming: isStreaming),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topLeft,
            child: showActions
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: IconButton(
                      tooltip: 'Copy',
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      color: scheme.onSurfaceVariant,
                      icon: const Icon(Icons.content_copy_outlined),
                      onPressed: () => _copyText(context, text),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _AssistantMarkdown extends StatelessWidget {
  final String text;
  final bool isStreaming;

  const _AssistantMarkdown({required this.text, this.isStreaming = false});

  // Matches [label](url) but not images, which look like ![alt](url).
  static final _linkPattern = RegExp(r'(?<!!)\[([^\]]+)\]\(([^)\s]+)\)');

  static final _horizontalRuleLine = RegExp(
    r'^\s{0,3}(?:(?:-+\s*){3,}|(?:\*+\s*){3,}|(?:_+\s*){3,})$',
  );

  static String _sanitizeForStreaming(
    String source, {
    required bool isStreaming,
  }) {
    if (!isStreaming) return source;

    final lines = source.split('\n');
    var inFence = false;
    final cleaned = <String>[];

    for (final line in lines) {
      if (line.trimLeft().startsWith('```')) {
        inFence = !inFence;
        cleaned.add(line);
        continue;
      }
      if (!inFence && _horizontalRuleLine.hasMatch(line)) {
        // Avoid flashing a horizontal divider until the stream finishes.
        continue;
      }
      cleaned.add(line);
    }
    return cleaned.join('\n');
  }

  /// Adds a marker after every link (outside code blocks) and returns the
  /// link targets, so the icon can open the right one when tapped.
  static ({String text, List<String> hrefs}) _addLinkMarkers(String source) {
    final hrefs = <String>[];
    final lines = <String>[];
    var inFence = false;

    for (final line in source.split('\n')) {
      if (line.trimLeft().startsWith('```')) {
        inFence = !inFence;
        lines.add(line);
        continue;
      }
      lines.add(
        inFence
            ? line
            : line.replaceAllMapped(_linkPattern, (m) {
                hrefs.add(m[2]!);
                // \u00A0 keeps the icon on the same line as the link.
                return '${m[0]}\u00A0⟦link:${hrefs.length - 1}⟧';
              }),
      );
    }
    return (text: lines.join('\n'), hrefs: hrefs);
  }

  Future<void> _openLink(BuildContext context, String? href) async {
    final uri = href == null ? null : Uri.tryParse(href);

    // The AI's text is untrusted input: only open normal web links.
    final isWebLink =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');

    var opened = false;
    if (isWebLink) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }

    if (opened || !context.mounted) return;
    AppSnackBar.show(
      context,
      message: 'Could not open this link',
      icon: Icons.link_off_rounded,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final body = TextStyle(color: scheme.onSurface, fontSize: 16, height: 1.55);

    final linkColor = theme.brightness == Brightness.dark
        ? const Color(0xFF7CC4FF)
        : const Color(0xFF0B66C3);

    final styleSheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      strong: body.copyWith(fontWeight: FontWeight.w700),
      em: body.copyWith(fontStyle: FontStyle.italic),
      a: body.copyWith(
        color: linkColor,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dotted,
        decorationColor: linkColor.withValues(alpha: 0.7),
      ),
      h1: body.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
      h2: body.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      h3: body.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      listBullet: body,
      listIndent: 20,
      blockSpacing: 12,
      code: body.copyWith(fontFamily: 'monospace', fontSize: 14),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      blockquotePadding: const EdgeInsets.only(left: 12),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: scheme.primary.withValues(alpha: 0.6),
            width: 3,
          ),
        ),
      ),
    );

    final displayText = _sanitizeForStreaming(text, isStreaming: isStreaming);
    final prepared = _addLinkMarkers(displayText);

    return SelectionArea(
      child: MarkdownBody(
        data: prepared.text,
        styleSheet: styleSheet,
        onTapLink: (linkText, href, title) => _openLink(context, href),
        inlineSyntaxes: [MathInlineSyntax(), _LinkIconSyntax()],
        builders: {
          'math': MathBuilder(
            textStyle: TextStyle(color: scheme.onSurface, fontSize: 17),
          ),
          'linkicon': _LinkIconBuilder(
            hrefs: prepared.hrefs,
            color: linkColor,
            onOpen: (href) => _openLink(context, href),
          ),
        },
      ),
    );
  }
}

/// Recognises the invisible marker added after each link.
class _LinkIconSyntax extends md.InlineSyntax {
  _LinkIconSyntax() : super(r'⟦link:(\d+)⟧');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.text('linkicon', match[1]!));
    return true;
  }
}

/// Draws the small "open link" icon and makes it tappable.
class _LinkIconBuilder extends MarkdownElementBuilder {
  final List<String> hrefs;
  final Color color;
  final void Function(String href) onOpen;

  _LinkIconBuilder({
    required this.hrefs,
    required this.color,
    required this.onOpen,
  });

  static const _iconSize = 13.0; // change this to resize the icon

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final index = int.tryParse(element.textContent);
    if (index == null || index < 0 || index >= hrefs.length) {
      return const SizedBox.shrink();
    }
    final href = hrefs[index];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onOpen(href),
      child: Padding(
        padding: const EdgeInsets.only(left: 1, right: 2),
        child: Icon(Icons.open_in_new_rounded, size: _iconSize, color: color),
      ),
    );
  }
}

Future<void> _copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  AppSnackBar.show(
    context,
    message: 'Copied to clipboard',
    icon: Icons.check_circle_outline_rounded,
    duration: const Duration(seconds: 2),
  );
}
