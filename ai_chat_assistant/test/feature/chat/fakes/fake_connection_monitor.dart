import 'dart:async';

import 'package:ai_chat_assistant/core/network/connection_monitor.dart';

class FakeConnectionMonitor implements ConnectionMonitor {
  final _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onChanged {
    // ignore: avoid_print
    print('MARK fake ${identityHashCode(this)}: onChanged read');
    return _controller.stream;
  }

  void emit(bool online) {
    // ignore: avoid_print
    print('MARK fake ${identityHashCode(this)}: emit $online, '
        'hasListener=${_controller.hasListener}');
    _controller.add(online);
  }

  void dispose() => _controller.close();
}