import "dart:async";
import "dart:convert";

import "package:createher/config/rpm_avatar_moods.dart";
import "package:createher/config/ready_player_me_config.dart";
import "package:createher/state/avatar_animation_commands.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";
import "package:webview_flutter/webview_flutter.dart";

/// Full-screen Web Avatar Creator; pops with the exported `.glb` URL when done.
///
/// Subscribes to Frame API events (`v1.**`) after `v1.frame.ready`, matching the
/// official web integration pattern so `v1.avatar.exported` is delivered.
///
/// Mood buttons publish `v1.avatar.animation.play` only after `v1.frame.ready`
/// (same readiness gate as the subscription bootstrap inside the iframe listener).
class ReadyPlayerMeAvatarScreen extends StatefulWidget {
  const ReadyPlayerMeAvatarScreen({super.key});

  @override
  State<ReadyPlayerMeAvatarScreen> createState() =>
      _ReadyPlayerMeAvatarScreenState();
}

class _ReadyPlayerMeAvatarScreenState extends State<ReadyPlayerMeAvatarScreen> {
  late final WebViewController _controller;
  var _loading = true;
  var _completed = false;
  var _frameReady = false;
  var _defaultMoodPlayed = false;

  final List<String> _animationQueue = [];

  StreamSubscription<String>? _remoteAnimSub;

  static const _bridgeName = "RpmBridge";

  /// Installs listener + Frame API subscription (same flow as RPM React iframe helper).
  static String get _listenerInstallScript => """
(function() {
  if (window.__createherRpmInstalled) return;
  window.__createherRpmInstalled = true;

  function subscribe() {
    try {
      window.postMessage(JSON.stringify({
        target: 'readyplayerme',
        type: 'subscribe',
        eventName: 'v1.**'
      }), '*');
    } catch (e) {}
  }

  function forward(raw) {
    try {
      $_bridgeName.postMessage(typeof raw === 'string' ? raw : JSON.stringify(raw));
    } catch (e) {}
  }

  window.addEventListener('message', function(event) {
    try {
      var raw = event.data;
      if (raw == null) return;
      var obj = typeof raw === 'string' ? JSON.parse(raw) : raw;
      if (!obj || obj.source !== 'readyplayerme') return;
      if (obj.eventName === 'v1.frame.ready') subscribe();
      forward(raw);
    } catch (e) {}
  });

  subscribe();
  var tries = 0;
  var timer = setInterval(function() {
    subscribe();
    if (++tries >= 10) clearInterval(timer);
  }, 400);
})();""";

  @override
  void initState() {
    super.initState();
    _remoteAnimSub =
        AvatarAnimationCommands.onPlayRequested.listen(_requestAnimation);
    for (final key in AvatarAnimationCommands.takeQueuedWhileDetached()) {
      _requestAnimation(key);
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel(
        _bridgeName,
        onMessageReceived: _onJsMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) async {
            await _controller.runJavaScript(_listenerInstallScript);
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (!mounted || _completed) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Could not load avatar editor (${error.description}). "
                  "Check your connection.",
                ),
              ),
            );
          },
        ),
      )
      ..loadRequest(ReadyPlayerMeConfig.avatarCreatorUri);
  }

  @override
  void dispose() {
    _remoteAnimSub?.cancel();
    super.dispose();
  }

  void _popWithAvatar(String url) {
    if (_completed || !mounted) return;
    _completed = true;
    Navigator.of(context).pop<String>(url);
  }

  void _onJsMessage(JavaScriptMessage message) {
    Map<String, dynamic>? decoded;
    try {
      final parsed = jsonDecode(message.message);
      if (parsed is Map<String, dynamic>) {
        decoded = parsed;
      } else if (parsed is Map) {
        decoded = Map<String, dynamic>.from(parsed);
      }
    } catch (_) {
      return;
    }
    if (decoded == null) return;
    if (decoded["source"] != "readyplayerme") return;

    final eventName = decoded["eventName"] as String?;

    if (eventName == "v1.frame.ready") {
      _handleFrameReady();
      return;
    }

    if (eventName != "v1.avatar.exported") return;

    final url = _readExportedUrl(decoded);
    if (url == null || url.isEmpty) return;
    _popWithAvatar(url);
  }

  void _handleFrameReady() {
    if (_frameReady) return;
    _frameReady = true;
    if (mounted) setState(() {});

    Future<void>(() async {
      await _playDefaultMoodIfNeeded();
      await _drainAnimationQueue();
    }());
  }

  Future<void> _playDefaultMoodIfNeeded() async {
    if (_defaultMoodPlayed || !mounted || !_frameReady) return;
    final key = ProfileSession.instance.profile.defaultAvatarMoodKey;
    if (key == null || !RpmAvatarMoods.isAllowed(key)) return;
    _defaultMoodPlayed = true;
    await _publishAnimationPlay(key);
  }

  Future<void> _drainAnimationQueue() async {
    while (_animationQueue.isNotEmpty && mounted && _frameReady) {
      final key = _animationQueue.removeAt(0);
      if (!RpmAvatarMoods.isAllowed(key)) continue;
      await _publishAnimationPlay(key);
      await Future<void>.delayed(const Duration(milliseconds: 90));
    }
  }

  void _requestAnimation(String animationKey) {
    final key = animationKey.trim();
    if (!RpmAvatarMoods.isAllowed(key)) return;

    if (!_frameReady) {
      _animationQueue.add(key);
      return;
    }

    Future<void>(() async {
      await _publishAnimationPlay(key);
    }());
  }

  Future<void> _publishAnimationPlay(String animationKey) async {
    final envelope = jsonEncode({
      "target": "readyplayerme",
      "type": "publish",
      "eventName": "v1.avatar.animation.play",
      "data": {"animation": animationKey},
    });
    final js =
        "try { window.postMessage(${jsonEncode(envelope)}, \"*\"); } catch (e) {}";
    await _controller.runJavaScript(js);
  }

  String? _readExportedUrl(Map<String, dynamic> decoded) {
    final data = decoded["data"];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data as Map);
      final u = map["url"];
      if (u is String && u.isNotEmpty) return u;
    }
    final top = decoded["url"];
    if (top is String && top.isNotEmpty) return top;
    return null;
  }

  void _toggleDefaultMood(RpmAvatarMoodOption mood) {
    final base = ProfileSession.instance.profile;
    final isCurrent = base.defaultAvatarMoodKey == mood.key;
    ProfileSession.instance.profile = isCurrent
        ? base.copyWith(clearDefaultAvatarMoodKey: true)
        : base.copyWith(defaultAvatarMoodKey: mood.key);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isCurrent
              ? "Default mood cleared"
              : "Default mood: ${mood.label} (persists across restarts)",
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultKey = ProfileSession.instance.profile.defaultAvatarMoodKey;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ready Player Me"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop<String?>(null),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const ColoredBox(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          if (!_loading)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(14),
                color: Colors.black.withValues(alpha: 0.72),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Moods",
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            _frameReady ? Icons.check_circle : Icons.hourglass_top,
                            size: 18,
                            color: _frameReady
                                ? Colors.lightGreenAccent
                                : Colors.white54,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _frameReady ? "Frame ready" : "Waiting for frame…",
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final mood in RpmAvatarMoods.options)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Tooltip(
                                  message: defaultKey == mood.key
                                      ? "Long-press to clear default mood"
                                      : "Tap: play · Long-press: save as default",
                                  child: GestureDetector(
                                    onLongPress: () => _toggleDefaultMood(mood),
                                    behavior: HitTestBehavior.opaque,
                                    child: ActionChip(
                                      avatar: Icon(
                                        defaultKey == mood.key
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        size: 18,
                                        color: defaultKey == mood.key
                                            ? Colors.amberAccent
                                            : Colors.white54,
                                      ),
                                      label: Text(mood.label),
                                      labelStyle:
                                          theme.textTheme.labelLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                      onPressed: _frameReady
                                          ? () => _requestAnimation(mood.key)
                                          : null,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        side: BorderSide(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      backgroundColor:
                                          theme.colorScheme.primary.withValues(
                                        alpha: 0.22,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
