import 'dart:io';

import 'package:clock_app/alarm/types/alarm_event.dart';
import 'package:clock_app/common/data/paths.dart';
import 'package:clock_app/common/utils/list_storage.dart';
import 'package:clock_app/common/utils/snackbar.dart';
import 'package:clock_app/developer/logic/log_policy.dart';
import 'package:clock_app/settings/types/setting.dart';
import 'package:clock_app/settings/types/setting_action.dart';
import 'package:clock_app/settings/types/setting_group.dart';
import 'package:clock_app/system/logic/window_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Future<void> clearHistory() async {
  await saveList<AlarmEvent>('alarm_events', []);
  final File logs = File(await getLogsFilePath());
  if (await logs.exists()) await logs.delete();
}

SettingGroup privacySettingsSchema = SettingGroup(
  "Privacy",
  (context) => AppLocalizations.of(context)!.privacySettingGroup,
  getDescription: (context) =>
      AppLocalizations.of(context)!.privacySettingGroupDescription,
  icon: Icons.shield_rounded,
  showExpandedView: false,
  searchTags: ["privacy", "security", "lock screen", "logs"],
  [
    SwitchSetting(
      "Hide Labels",
      (context) => AppLocalizations.of(context)!.hideLabelsSetting,
      false,
      getDescription: (context) =>
          AppLocalizations.of(context)!.hideLabelsSettingDescription,
      searchTags: ["notification", "lock screen", "label"],
    ),
    SwitchSetting(
      "Block Screenshots",
      (context) => AppLocalizations.of(context)!.blockScreenshotsSetting,
      false,
      getDescription: (context) =>
          AppLocalizations.of(context)!.blockScreenshotsSettingDescription,
      onChange: (context, value) => WindowControl.setSecure(value),
      searchTags: ["screenshot", "recents"],
    ),
    SwitchSetting(
      "Keep Logs",
      (context) => AppLocalizations.of(context)!.keepLogsSetting,
      false,
      getDescription: (context) =>
          AppLocalizations.of(context)!.keepLogsSettingDescription,
      onChange: (context, value) => keepLogs = value,
      searchTags: ["logs", "history", "events"],
    ),
    SettingAction(
      "Clear History",
      (context) => AppLocalizations.of(context)!.clearHistorySetting,
      (context) async {
        await clearHistory();
        if (context.mounted) {
          showSnackBar(context, AppLocalizations.of(context)!.historyCleared);
        }
      },
      searchTags: ["logs", "history", "delete"],
    ),
  ],
);
