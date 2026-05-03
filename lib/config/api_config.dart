/// Remote chat backend (Node server in `/server`).
///
/// Run the app with:
/// `flutter run --dart-define=REMOTE_CHAT=true`
///
/// Override when needed:
/// `--dart-define=API_BASE_URL=http://10.0.2.2:8787` (Android emulator → host)
abstract final class ApiConfig {
  static const bool useRemoteBackend =
      bool.fromEnvironment("REMOTE_CHAT", defaultValue: false);

  static const String baseUrl = String.fromEnvironment(
    "API_BASE_URL",
    defaultValue: "http://10.0.0.191:8787",
  );
}
