import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:flutter/material.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_color_utilities/palettes/tonal_palette.dart';

/// Seed used when the phone does not provide its own Material You colors.
const Color yoloSeed = Color(0xFF7B5CD6);

/// Repaints a scheme: a bright wall, white cards and a black line around them.
///
/// This runs once per theme, not once per card.
ColorScheme toYoloScheme(ColorScheme base, {bool pureBlack = false}) {
  if (YoloPaints.material) return _calm(base, pureBlack);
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

/// The Material look: background and card tones derived from the accent.
ColorScheme _calm(ColorScheme base, bool pureBlack) {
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
