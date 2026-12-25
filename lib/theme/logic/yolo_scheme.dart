import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:flutter/material.dart';

/// Seed used when the phone does not provide its own Material You colors.
const Color yoloSeed = Color(0xFF7B5CD6);

/// Repaints a scheme: a bright wall, white cards and a black line around them.
///
/// This runs once per theme, not once per card.
ColorScheme toYoloScheme(ColorScheme base, {bool pureBlack = false}) {
  final ColorScheme paints =
      YoloPaints.scheme(base, base.primary, pureBlack: pureBlack);
  return paints.copyWith(
    background: paints.surface,
    onBackground: paints.onSurface,
    // cards are drawn with the surface color
    surface: paints.surfaceContainer,
    outline: YoloPaints.line(base.brightness),
    shadow: Colors.black,
  );
}
