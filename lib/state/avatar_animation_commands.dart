import "dart:async";

import "package:createher/config/rpm_avatar_moods.dart";

/// Remote operators (via WebSocket) request RPM animations on the device.
///
/// Uses a short queue when no listener is attached (e.g. user is in chat, RPM
/// WebView not open) so commands replay when [ReadyPlayerMeAvatarScreen] mounts.
abstract final class AvatarAnimationCommands {
  static final StreamController<String> _ctrl =
      StreamController<String>.broadcast();

  static final List<String> _missedWhileDetached = [];

  static Stream<String> get onPlayRequested => _ctrl.stream;

  static void emit(String moodKey) {
    final k = moodKey.trim();
    if (k.isEmpty || !RpmAvatarMoods.isAllowed(k)) return;
    if (_ctrl.hasListener) {
      _ctrl.add(k);
      return;
    }
    _missedWhileDetached.add(k);
    while (_missedWhileDetached.length > 12) {
      _missedWhileDetached.removeAt(0);
    }
  }

  /// Replay human-triggered moods that arrived before the RPM screen subscribed.
  static List<String> takeQueuedWhileDetached() {
    final copy = List<String>.from(_missedWhileDetached);
    _missedWhileDetached.clear();
    return copy;
  }
}
