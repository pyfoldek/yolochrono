import 'package:clock_app/theme/text.dart';
import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'dart:math';

import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/types/setting_group.dart';
import 'package:clock_app/theme/bottom_sheet.dart';
import 'package:clock_app/theme/popup_menu.dart';
import 'package:clock_app/theme/slider.dart';
import 'package:clock_app/theme/switch.dart';
import 'package:clock_app/theme/theme.dart';
import 'package:clock_app/theme/types/color_scheme.dart';
import 'package:clock_app/theme/input.dart';
import 'package:clock_app/theme/radio.dart';
import 'package:clock_app/theme/snackbar.dart';
import 'package:clock_app/theme/types/style_theme.dart';
import 'package:clock_app/theme/types/theme_extension.dart';
import 'package:flutter/material.dart';

ColorSchemeData getColorSchemeData(ColorScheme colorScheme) {
  return ColorSchemeData(
    background: colorScheme.background,
    onBackground: colorScheme.onBackground,
    card: colorScheme.surface,
    onCard: colorScheme.onSurface,
    accent: colorScheme.primary,
    onAccent: colorScheme.onPrimary,
    error: colorScheme.error,
    onError: colorScheme.onError,
  );
}

// ThemeData getThemeFromColorScheme(ThemeData theme, ColorScheme colorScheme) {
//
//   ColorSchemeData colorSchemeData = getColorSchemeData(colorScheme);
//
//   return getThemeFromColorSchemeData(theme, colorSchemeData);
//
//
// }
//
ThemeData getTheme(
    {ColorScheme? colorScheme,
    ColorSchemeData? colorSchemeData,
    StyleTheme? styleTheme}) {
SettingGroup appearanceSettings = appSettings
      .getGroup("Appearance");
      SettingGroup colorSettings = appearanceSettings.getGroup("Colors");
      SettingGroup styleSettings = appearanceSettings.getGroup("Style");

  styleTheme ??= styleSettings.getSetting("Style Theme")
      .value;

  colorSchemeData ??= colorScheme != null
      ? getColorSchemeData(colorScheme)
      : colorSettings.getSetting("Color Scheme")
          .value;

  bool useMaterialYou = colorSettings.getSetting("Use Material You")
      .value;
  bool useMaterialStyle = styleSettings.getSetting("Use Material Style")
      .value;


  if (styleTheme == null || colorSchemeData == null) {
    return defaultTheme;
  }
  if (useMaterialStyle) {
    // Flat cards: depth comes from tone, and only the rounding is adjustable.
    styleTheme = StyleTheme(
      shadowElevation: 0,
      shadowOpacity: 0,
      shadowBlurRadius: 0,
      borderWidth: YoloPaints.material ? 0 : 2,
      borderRadius: styleSettings.getSetting("Corner Radius").value,
    );
  }
  RoundedRectangleBorder shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(styleTheme.borderRadius),
  );

  final ColorScheme scheme = colorScheme ?? getColorScheme(colorSchemeData);
  PopupMenuThemeData popupMenuTheme =
      getPopupMenuTheme(colorSchemeData, styleTheme);
  if (useMaterialStyle) {
    popupMenuTheme = popupMenuTheme.copyWith(
      color: scheme.surfaceContainerHigh,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(min(styleTheme.borderRadius, 24)),
      ),
    );
  }

  return defaultTheme.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: colorSchemeData.background,
    cardColor: colorSchemeData.card,
    radioTheme: getRadioTheme(colorSchemeData),
    dialogBackgroundColor: colorSchemeData.card,
    bottomSheetTheme: getBottomSheetTheme(colorSchemeData, styleTheme),
    textTheme: (YoloPaints.material
            ? plainTitles(defaultTheme.textTheme)
            : defaultTheme.textTheme)
        .apply(
      bodyColor: colorSchemeData.onBackground,
      displayColor: colorSchemeData.onBackground,
    ),
    splashColor: colorSchemeData.background,
    snackBarTheme: getSnackBarTheme(colorSchemeData, styleTheme),
    inputDecorationTheme: getInputTheme(colorSchemeData, styleTheme),
    popupMenuTheme: popupMenuTheme,
    switchTheme: getSwitchTheme(colorSchemeData),
    sliderTheme: getSliderTheme(colorSchemeData),
    cardTheme: defaultTheme.cardTheme.copyWith(shape: shape),
    timePickerTheme: defaultTheme.timePickerTheme.copyWith(
      shape: shape,
      dayPeriodShape: shape,
      hourMinuteShape: shape,
    ),
    toggleButtonsTheme: defaultTheme.toggleButtonsTheme.copyWith(
      borderRadius: BorderRadius.circular(styleTheme.borderRadius),
    ),
    extensions: [
      defaultTheme.extension<ThemeStyleExtension>()?.copyWith(
                borderRadius: styleTheme.borderRadius,
                shadowElevation: styleTheme.shadowElevation,
                shadowBlurRadius: styleTheme.shadowBlurRadius,
                shadowOpacity: styleTheme.shadowOpacity,
                shadowSpreadRadius: styleTheme.shadowSpreadRadius,
                borderWidth: styleTheme.borderWidth,
              ) ??
          const ThemeStyleExtension(),
          defaultTheme.extension<ThemeSettingExtension>()?.copyWith(
                gap: styleSettings.getSetting("Density").value,
                useMaterialYou: useMaterialYou,
                useMaterialStyle: useMaterialStyle,
              ) ?? 
              const ThemeSettingExtension(),
    ],
  );
}
