import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChatInputBar extends StatefulWidget {
  final bool isStreaming;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  const ChatInputBar({
    super.key,
    required this.isStreaming,
    required this.onSend,
    required this.onStop,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  // Height of the round send button, and the minimum height of the text area.
  static const _buttonSize = 48.0;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isStreaming) return;
    HapticFeedback.lightImpact();
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final focused = _focusNode.hasFocus;

    // Height of one line of text after the text scale is applied
    // (larger on web). The padding keeps one line as tall as the send
    // button. On Android the result is 12.
    final bodyStyle = theme.textTheme.bodyLarge;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(bodyStyle?.fontSize ?? 16) *
        (bodyStyle?.height ?? 1.5);
    final verticalPadding = ((_buttonSize - lineHeight) / 2).clamp(0.0, 12.0);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: focused
                  ? scheme.primary.withValues(alpha: 0.55)
                  : scheme.outlineVariant.withValues(alpha: 0.22),
              width: 1,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.10),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ]
                : [],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                // At least as tall as the button, with one line of text
                // centered in it. More lines make it grow upwards.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _buttonSize),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: verticalPadding),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 5,
                        maxLength: 10000,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        style: theme.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'Ask anything',
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.65,
                            ),
                          ),
                          border: InputBorder.none,
                          counterText: '',
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, _) {
                  final canSend = value.text.trim().isNotEmpty;
                  final active = widget.isStreaming || canSend;

                  // A fixed 48 x 48 circle, whatever the platform's default
                  // button size is.
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _buttonSize,
                    height: _buttonSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? scheme.primary
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.35,
                            ),
                    ),
                    child: Center(
                      child: IconButton(
                        onPressed: widget.isStreaming
                            ? widget.onStop
                            : (canSend ? _submit : null),
                        color: scheme.onPrimary,
                        disabledColor: scheme.onSurfaceVariant.withValues(
                          alpha: 0.45,
                        ),
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: Icon(
                            widget.isStreaming
                                ? Icons.stop_rounded
                                : Icons.arrow_upward_rounded,
                            key: ValueKey(widget.isStreaming),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
