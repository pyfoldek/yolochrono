import 'package:clock_app/notifications/logic/private_label.dart';
import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/widgets/settings_home.dart';
import 'package:clock_app/theme/logic/yolo_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('labels are hidden from notifications only when asked', () {
    final setting = appSettings.getGroup("Privacy").getSetting("Hide Labels");
    expect(getNotificationLabel("Doctor"), "Doctor");
    setting.setValueWithoutNotify(true);
    expect(getNotificationLabel("Doctor"), "");
    setting.setValueWithoutNotify(false);
  });

  test('no log is kept by default', () {
    expect(appSettings.getGroup("Privacy").getSetting("Keep Logs").value,
        isFalse);
  });

  test('every top level setting is shown on the settings page once', () {
    final shown = getSettingSections(appSettings.settingItems)
        .expand((section) => section)
        .toList();
    expect(shown.length, appSettings.settingItems.length);
    expect(shown.toSet(), appSettings.settingItems.toSet());
    expect(getSettingSections(appSettings.settingItems).length, 3);
  });

  test('pure black affects the background of the dark scheme', () {
    final dark = ColorScheme.fromSeed(
        seedColor: yoloSeed, brightness: Brightness.dark);
    expect(toYoloScheme(dark, pureBlack: true).background, Colors.black);
    expect(toYoloScheme(dark).background, isNot(Colors.black));
  });
}
