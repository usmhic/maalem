import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Each layer with the ones it may use. Screens know the API; the API knows nothing of screens.
const _layers = {
  'api': <String>{},
  'l10n': <String>{},
  'state': {'api', 'l10n'},
  'ui': {'api', 'l10n', 'state'},
  'routing': {'api', 'l10n', 'state', 'ui'},
};

void main() {
  final files = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart')) file,
  ];

  test('every folder is a known layer', () {
    final folders = {for (final file in files) _layerOf(file.path)}..remove(null);
    expect(folders, _layers.keys.toSet());
  });

  test('a layer only uses the ones below it', () {
    bool mayUse(String? layer, String? other) =>
        layer == null || other == null || other == layer || _layers[layer]!.contains(other);
    final wrong = [
      for (final file in files)
        for (final used in _imports(file))
          if (!mayUse(_layerOf(file.path), _layerOf(used))) '${file.path} uses $used',
    ];
    expect(wrong, isEmpty);
  });

  test('screens leave the differences between phones to the widgets', () {
    final wrong = [
      for (final file in files)
        if (file.path.startsWith('lib/ui/screens/'))
          if (RegExp(r'isApple\(|package:cupertino_ui|TargetPlatform').hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(wrong, isEmpty);
  });
}

/// `ui` for `lib/ui/...`; null for the files directly in `lib`.
String? _layerOf(String path) {
  final parts = path.split('/');
  return parts.length > 2 ? parts[1] : null;
}

/// The files of the app that [file] imports or exports, from `lib/`.
Iterable<String> _imports(File file) => RegExp(
  r"^(?:import|export) '([^':]+)'",
  multiLine: true,
).allMatches(file.readAsStringSync()).map((match) => Uri.parse(file.path).resolve(match.group(1)!).path);
