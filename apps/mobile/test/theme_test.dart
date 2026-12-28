import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/theme.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG's contrast between two colours, from 1 to 21.
double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    final theme = buildTheme(brightness);
    final scheme = theme.colorScheme;
    final tones = theme.extension<Tones>()!;
    final card = theme.cardTheme.color!;

    test('text is easy to read, ${brightness.name}', () {
      final pairs = {
        'info': (tones.info.foreground, tones.info.background),
        'done': (tones.done.foreground, tones.done.background),
        'waiting': (tones.waiting.foreground, tones.waiting.background),
        'problem': (tones.problem.foreground, tones.problem.background),
        'quiet': (tones.quiet.foreground, tones.quiet.background),
        'button': (scheme.onPrimary, scheme.primary),
        'error button': (scheme.onError, scheme.error),
        'error on a card': (scheme.error, card),
        'error on the page': (scheme.error, theme.scaffoldBackgroundColor),
        'quiet text on a card': (scheme.onSurfaceVariant, card),
        'quiet text on the page': (scheme.onSurfaceVariant, theme.scaffoldBackgroundColor),
        'done on a card': (tones.done.foreground, card),
        'link on a card': (scheme.primary, card),
      };
      for (final MapEntry(key: name, value: (text, background)) in pairs.entries) {
        expect(_contrast(text, background), greaterThanOrEqualTo(4.5), reason: name);
      }
    });

    test('small pictures stand out, ${brightness.name}', () {
      expect(_contrast(tones.star, card), greaterThanOrEqualTo(3));
      expect(_contrast(tones.verified, card), greaterThanOrEqualTo(3));
    });
  }
}
