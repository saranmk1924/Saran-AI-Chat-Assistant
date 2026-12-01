import 'package:ai_chat_assistant/feature/chat/domain/entity/message_entity.dart';
import 'package:ai_chat_assistant/feature/chat/domain/policy/unanswered_messages.dart';
import 'package:flutter_test/flutter_test.dart';

MessageEntity _user(String id) =>
    MessageEntity(id: id, role: MessageRole.user, text: 'q$id');
MessageEntity _bot(String id) =>
    MessageEntity(id: id, role: MessageRole.assistant, text: 'a$id');

List<String> _ids(List<MessageEntity> messages) =>
    messages.map((m) => m.id).toList();

void main() {
  test('a normal chat is left unchanged', () {
    final history = [_user('1'), _bot('2'), _user('3')];
    expect(_ids(UnansweredMessages.drop(history)), ['1', '2', '3']);
  });

  test('only the last of several unanswered messages is kept', () {
    final history = [_user('1'), _user('2'), _user('3')];
    expect(_ids(UnansweredMessages.drop(history)), ['3']);
  });

  test('answered messages stay, earlier unanswered ones are dropped', () {
    final history = [_user('1'), _bot('2'), _user('3'), _user('4')];
    expect(_ids(UnansweredMessages.drop(history)), ['1', '2', '4']);
  });

  test('an empty history stays empty', () {
    expect(UnansweredMessages.drop(const []), isEmpty);
  });
}