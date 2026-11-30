import 'package:ai_chat_assistant/core/network/connection_monitor.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityPlusConnectionMonitor implements ConnectionMonitor {
  final Connectivity _connectivity;

  ConnectivityPlusConnectionMonitor([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  @override
  Stream<bool> get onChanged =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();

  // The plugin gives a list, for example [wifi] or [none].
  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}