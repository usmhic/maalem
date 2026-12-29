import 'package:material_ui/material_ui.dart';

import '../../state/language.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import 'adaptive.dart';

/// The four languages of the app, each named in itself.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  Future<void> _set(BuildContext context, String code) async {
    final language = context.language;
    final session = context.session;
    final api = context.api;
    await language.set(code);
    // Notifications and emails follow the saved language too.
    if (session.isSignedIn) {
      try {
        session.update(await api.updateMe(language: code));
      } on Exception {
        // The app language changed; the server copy can catch up later.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Segments<String>(
      oneLine: true,
      options: {for (final code in LanguageController.supported) code: LanguageController.names[code]!},
      // From the texts on screen, so the choice moves when they change.
      value: context.lang,
      onChanged: (code) => _set(context, code),
    );
  }
}
