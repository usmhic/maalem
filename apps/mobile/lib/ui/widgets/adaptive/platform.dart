import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Whether to take the shapes of an iPhone. Screens never ask: they use the pieces of this folder.
bool isApple(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

/// Small taps under the finger. Phones without them, or with them turned off, ignore the call.
abstract final class Haptics {
  /// A choice changed: a tab, a chip, a star.
  static void select() => unawaited(HapticFeedback.selectionClick());

  /// Something was saved or sent.
  static void success() => unawaited(HapticFeedback.successNotification());

  /// Something didn't work.
  static void error() => unawaited(HapticFeedback.errorNotification());
}
