/// Build-time configuration, passed with `--dart-define` (or `--dart-define-from-file`).
///
/// ```sh
/// flutter run --dart-define=API_URL=http://10.0.2.2:8000
/// ```
abstract final class AppConfig {
  /// Base URL of the Maalem API, without a trailing slash.
  ///
  /// The default reaches a development server on the host machine from the
  /// Android emulator (`10.0.2.2`). On the iOS simulator use `http://localhost:8000`.
  /// Any other address must be `https`: see `checkedAddress` in `api/address.dart`.
  static const String apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');

  /// Public URL of the web app, used for links that only exist on the web.
  static const String webUrl = String.fromEnvironment('WEB_URL', defaultValue: 'http://localhost:5173');

  /// Every date and time is shown in Moroccan time, whatever the device's zone.
  static const String timeZone = 'Africa/Casablanca';
}
