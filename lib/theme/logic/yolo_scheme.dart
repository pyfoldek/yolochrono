import 'package:flutter/material.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_color_utilities/palettes/tonal_palette.dart';

/// Seed used when the phone does not provide its own Material You colors.
const Color yoloSeed = Color(0xFF7B5CD6);

/// Derives the background and card tones from the accent, so that cards stay
/// quiet and evenly separated from the background in every palette.
///
/// This runs once per theme, not once per card.
ColorScheme toYoloScheme(ColorScheme base, {bool pureBlack = false}) {
  final bool dark = base.brightness == Brightness.dark;
  final TonalPalette neutral =
      TonalPalette.of(Hct.fromInt(base.primary.value).hue, 8);
  Color tone(int value) => Color(neutral.get(value));

  final Color background = dark
      ? pureBlack
          ? Colors.black
          : tone(7)
      : tone(94);
  final Color onBackground = tone(dark ? 92 : 10);

  return base.copyWith(
    background: background,
    onBackground: onBackground,
    surface: tone(dark
        ? pureBlack
            ? 10
            : 14
        : 99),
    onSurface: onBackground,
    onSurfaceVariant: tone(dark ? 78 : 35),
    surfaceContainerHigh: tone(dark ? 20 : 90),
    outline: tone(dark ? 40 : 70),
    shadow: Colors.black,
    surfaceTint: Colors.transparent,
  );
}
