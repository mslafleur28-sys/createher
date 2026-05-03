/// Ready Player Me Web Avatar Creator URLs.
///
/// Replace [subdomain] with your app subdomain from the RPM Developer Dashboard
/// when you publish (e.g. `mycompany` → `https://mycompany.readyplayer.me/avatar`).
abstract final class ReadyPlayerMeConfig {
  /// Public demo subdomain — fine for development; switch for production branding.
  static const String subdomain = "demo";

  /// Shown in RPM analytics alongside web integrations (`source=react-avatar-creator`).
  static const String iframeSource = "createher-flutter";

  /// Enables Frame API `postMessage` flow (`v1.frame.ready`, `v1.avatar.exported`, …).
  static Uri get avatarCreatorUri => Uri.parse(
        "https://$subdomain.readyplayer.me/avatar"
        "?frameApi&source=$iframeSource",
      );
}
