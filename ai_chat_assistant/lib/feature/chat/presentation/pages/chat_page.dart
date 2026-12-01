import 'package:ai_chat_assistant/core/common_widget/app_snackbar.dart';
import 'package:ai_chat_assistant/core/common_widget/chat_background.dart';
import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_bloc.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_event.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_state.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/chat_input_bar.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/context_notice.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/empty_chat_view.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/glowing_avatar.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/message_bubble.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/widgets/resend_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  static const _toolbarHeight = 68.0;

  final _scrollController = ScrollController();
  final _showJumpButton = ValueNotifier<bool>(false);
  bool _stickToBottom = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;

      final position = _scrollController.position;

      final canScrollMore = position.maxScrollExtent - position.pixels > 80;

      _stickToBottom = !canScrollMore;
      _showJumpButton.value = canScrollMore;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    _showJumpButton.dispose();
    super.dispose();
  }

  // Called when the usable screen area changes, for example when the
  // keyboard opens or closes. Keeps the last message visible, but only if
  // the user was already at the bottom.
  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      final position = _scrollController.position;

      final canScrollMore = position.maxScrollExtent - position.pixels > 80;

      _showJumpButton.value = canScrollMore;

      _stickToBottom = !canScrollMore;

      if (_stickToBottom) {
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_stickToBottom || !_scrollController.hasClients) return;
      if (_scrollController.position.isScrollingNotifier.value) return;

      final maxExtent = _scrollController.position.maxScrollExtent;
      final current = _scrollController.offset;
      if ((maxExtent - current).abs() < 1.0) return;

      _scrollController.jumpTo(maxExtent);
    });
  }

  void _jumpToBottom() {
    if (!_scrollController.hasClients) return;
    _stickToBottom = true;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _send(BuildContext context, String text) {
    _stickToBottom = true;
    context.read<ChatBloc>().add(SendMessageEvent(text));
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bloc = context.read<ChatBloc>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 22,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Clear conversation?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This removes your current chat history from this device.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Clear'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed == true) bloc.add(const ClearHistoryEvent());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ChatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(_toolbarHeight),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: AppBar(
              toolbarHeight: _toolbarHeight,
              titleSpacing: 20,
              title: Row(
                children: [
                  BlocBuilder<ChatBloc, ChatState>(
                    buildWhen: (prev, curr) =>
                        prev.isStreaming != curr.isStreaming,
                    builder: (context, state) =>
                        GlowingAvatar(isActive: state.isStreaming),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Saran AI',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              actions: [
                BlocBuilder<ChatBloc, ChatState>(
                  buildWhen: (prev, curr) =>
                      prev.messages.isEmpty != curr.messages.isEmpty,
                  builder: (context, state) {
                    return IconButton(
                      tooltip: 'Clear chat',
                      icon: const Icon(Icons.delete_outline_rounded, size: 22),
                      color: theme.colorScheme.onSurfaceVariant,
                      disabledColor: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.30),
                      onPressed: state.messages.isEmpty
                          ? null
                          : () => _confirmClear(context),
                    );
                  },
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        body: BlocListener<ChatBloc, ChatState>(
          listenWhen: (prev, curr) => prev.messages != curr.messages,
          listener: (context, state) {
            if (state.messages.isEmpty) {
              // Nothing to scroll: reset so a stale arrow can't linger.
              _stickToBottom = true;
              _showJumpButton.value = false;
              return;
            }
            _scrollToBottom();
          },
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: Stack(
                    children: [
                      BlocBuilder<ChatBloc, ChatState>(
                        builder: (context, state) {
                          if (state.messages.isEmpty) {
                            return EmptyChatView(
                              onSuggestion: (text) => _send(context, text),
                            );
                          }
                          return ListView.builder(
                            controller: _scrollController,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount:
                                state.messages.length +
                                (state.canResendLast ? 1 : 0),
                            itemBuilder: (context, index) {
                              // Extra last item: the resend row under the unanswered message.
                              if (index == state.messages.length) {
                                return ResendNotice(
                                  onResend: () => context.read<ChatBloc>().add(
                                    const RetryEvent(),
                                  ),
                                );
                              }
                              final message = state.messages[index];
                              final isLast = index == state.messages.length - 1;
                              final isAssistant =
                                  message.role == MessageRole.assistant;
                              final streamingThis = isLast && state.isStreaming;

                              // In ChatPage ListView.builder:
                              return MessageBubble(
                                key: ValueKey(message.id),
                                message: message,
                                isStreaming: streamingThis && isAssistant,
                                isWaiting:
                                    streamingThis &&
                                    isAssistant &&
                                    message.text.isEmpty,
                                showActions:
                                    isAssistant &&
                                    message.text.isNotEmpty &&
                                    !streamingThis,
                              );
                            },
                          );
                        },
                      ),
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _showJumpButton,
                            builder: (context, show, _) {
                              return IgnorePointer(
                                ignoring: !show,
                                child: AnimatedScale(
                                  scale: show ? 1 : 0,
                                  duration: const Duration(milliseconds: 150),
                                  child: IconButton.filledTonal(
                                    tooltip: 'Scroll to latest',
                                    onPressed: _jumpToBottom,
                                    icon: const Icon(
                                      Icons.arrow_downward_rounded,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Hint shown when the AI no longer reads the whole chat.
              BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (prev, curr) =>
                    prev.isContextTrimmed != curr.isContextTrimmed,
                builder: (context, state) {
                  return ContextNotice(visible: state.isContextTrimmed);
                },
              ),
              // Stays visible after a failed request until it is resolved.
              BlocListener<ChatBloc, ChatState>(
                listenWhen: (prev, curr) =>
                    prev.status != curr.status &&
                    (curr.status == ChatStatus.failure ||
                        curr.status == ChatStatus.streaming),
                listener: (context, state) {
                  if (state.status == ChatStatus.streaming) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    return;
                  }
                  AppSnackBar.show(
                    context,
                    message: state.errorMessage ?? 'Something went wrong.',
                    icon: Icons.error_outline_rounded,
                    duration: const Duration(seconds: 6),
                    actionLabel: state.canRetry ? 'Retry' : null,
                    onAction: state.canRetry
                        ? () => context.read<ChatBloc>().add(const RetryEvent())
                        : null,
                  );
                },
              ),
              BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (prev, curr) => prev.isStreaming != curr.isStreaming,
                builder: (context, state) {
                  return ChatInputBar(
                    isStreaming: state.isStreaming,
                    onSend: (text) => _send(context, text),
                    onStop: () => context.read<ChatBloc>().add(
                      const StopGenerationEvent(),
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
