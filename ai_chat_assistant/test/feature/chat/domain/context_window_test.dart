import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/domain/policy/context_window.dart';
import 'package:flutter_test/flutter_test.dart';

/// Message number [i]: even numbers are the user, odd numbers the assistant,
/// so a chat built from 0 always starts with a user message.
MessageEntity _msg(int i, {String? text}) => MessageEntity(
      id: 'm$i',
      role: i.isEven ? MessageRole.user : MessageRole.assistant,
      text: text ?? 'message $i',
    );

List<MessageEntity> _chat(int count, {String? text}) =>
    List.generate(count, (i) => _msg(i, text: text));

int _totalChars(List<MessageEntity> messages) =>
    messages.fold(0, (sum, m) => sum + m.text.length);

void main() {
  group('ContextWindow.trim', () {
    test('returns an empty list for an empty chat', () {
      expect(ContextWindow.trim(const []), isEmpty);
    });

    test('leaves a short chat unchanged', () {
      final chat = _chat(5);

      expect(ContextWindow.trim(chat), chat);
    });

    test('keeps a chat of exactly the maximum size unchanged', () {
      final chat = _chat(ContextWindow.maxMessages);

      expect(ContextWindow.trim(chat), chat);
    });

    test('cuts a long chat to the message limit and starts with the user', () {
      // 61 messages: numbers 0..60, the newest (60) is a user message.
      final chat = _chat(61);

      final result = ContextWindow.trim(chat);

      expect(result.length, lessThanOrEqualTo(ContextWindow.maxMessages));
      expect(result.last, chat.last);
      expect(result.first.role, MessageRole.user);
    });

    test('cuts a chat that is too long in characters', () {
      // Each message is a quarter of the limit, so only a few can fit.
      final size = ContextWindow.maxChars ~/ 4;
      final chat = _chat(7, text: 'x' * size); // newest (6) is a user message

      final result = ContextWindow.trim(chat);

      expect(_totalChars(result), lessThanOrEqualTo(ContextWindow.maxChars));
      expect(result.length, lessThan(chat.length));
      expect(result.last, chat.last);
      expect(result.first.role, MessageRole.user);
    });

    test('always keeps the newest message, even if it alone is too long', () {
      final huge = _msg(0, text: 'x' * (ContextWindow.maxChars + 1));

      expect(ContextWindow.trim([huge]), [huge]);
    });
  });

  group('ContextWindow.isTrimmed', () {
    test('is false for a short chat', () {
      expect(ContextWindow.isTrimmed(_chat(5)), isFalse);
    });

    test('is true once the chat is longer than the window', () {
      expect(ContextWindow.isTrimmed(_chat(61)), isTrue);
    });

    test('ignores the empty placeholder shown while the AI is thinking', () {
      // A chat of exactly the maximum size plus the empty placeholder
      // must not count as trimmed: the placeholder is never sent.
      final placeholder = MessageEntity(
        id: 'placeholder',
        role: MessageRole.assistant,
        text: '',
      );
      final chat = [..._chat(ContextWindow.maxMessages), placeholder];

      expect(ContextWindow.isTrimmed(chat), isFalse);
    });
  });
}