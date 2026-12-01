import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';

/// A user message followed directly by another user message never got an
/// answer (for example it was sent while offline). Those messages are not
/// sent to the AI, otherwise it merges them into one confusing question.
class UnansweredMessages {
  UnansweredMessages._();

  static List<MessageEntity> drop(List<MessageEntity> history) {
    final result = <MessageEntity>[];

    for (var i = 0; i < history.length; i++) {
      final message = history[i];
      final isLast = i == history.length - 1;
      final nextIsUser = !isLast && history[i + 1].role == MessageRole.user;
      final unanswered = message.role == MessageRole.user && nextIsUser;

      if (!unanswered) result.add(message);
    }
    return result;
  }
}