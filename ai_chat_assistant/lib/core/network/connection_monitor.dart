/// Tells the app when a network connection appears or disappears.
/// The chat code depends on this, never on a specific package.
abstract class ConnectionMonitor {
  /// true = some network is available, false = none. Emits only changes.
  Stream<bool> get onChanged;
}