import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/presentation/bloc/chat_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = MessageEntity(id: '1', role: MessageRole.user, text: 'hi');
  const assistant =
      MessageEntity(id: '2', role: MessageRole.assistant, text: 'hello');

  test('empty chat has nothing to resend', () {
    expect(const ChatState().canResendLast, isFalse);
  });

  test('an answered chat has nothing to resend', () {
    const state =
        ChatState(messages: [user, assistant], status: ChatStatus.success);
    expect(state.canResendLast, isFalse);
  });

  test('a user message with no reply can be resent (stopped or reopened)', () {
    const state = ChatState(messages: [user], status: ChatStatus.success);
    expect(state.canResendLast, isTrue);
  });

  test('a failure that can be retried shows resend', () {
    const state = ChatState(
      messages: [user],
      status: ChatStatus.failure,
      canRetry: true,
    );
    expect(state.canResendLast, isTrue);
  });

  test('a failure that cannot be retried hides resend', () {
    const state = ChatState(messages: [user], status: ChatStatus.failure);
    expect(state.canResendLast, isFalse);
  });

  test('nothing to resend while streaming', () {
    const state = ChatState(messages: [user], status: ChatStatus.streaming);
    expect(state.canResendLast, isFalse);
  });
}