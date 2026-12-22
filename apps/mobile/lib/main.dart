import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'api/client.dart';
import 'api/maalem_api.dart';
import 'api/token_store.dart';
import 'app.dart';
import 'config.dart';
import 'state/language.dart';
import 'state/session.dart';

/// Starts the app: loads date formats, the saved language and the saved session, then shows
/// the first screen while the session is restored.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([initializeDateFormatting('fr_MA'), initializeDateFormatting('ar_MA')]);

  final api = MaalemApi(ApiClient(baseUrl: AppConfig.apiUrl, tokens: SecureTokenStore()));
  final language = await LanguageController.load();
  final session = Session(api);

  runApp(MaalemApp(api: api, session: session, language: language));
  await session.restore();
}
