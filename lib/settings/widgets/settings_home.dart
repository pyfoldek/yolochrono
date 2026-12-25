import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:clock_app/common/widgets/card_container.dart';
import 'package:clock_app/settings/types/setting_group.dart';
import 'package:clock_app/settings/types/setting_item.dart';
import 'package:clock_app/settings/types/setting_link.dart';
import 'package:clock_app/settings/widgets/setting_group_card.dart';
import 'package:clock_app/settings/widgets/setting_page_link_card.dart';
import 'package:clock_app/system/data/app_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

const List<List<String>> _sections = [
  ["Appearance", "General", "Privacy"],
  ["Alarm", "clock", "Timer", "Stopwatch", "Widgets"],
  ["Accessibility", "Backup", "Developer Options", "About"],
];

/// Splits the top level settings into the cards shown on the first page.
/// Items that no section names go last, so a new group cannot disappear.
List<List<SettingItem>> getSettingSections(List<SettingItem> items) {
  final Set<String> known = _sections.expand((names) => names).toSet();
  return [
    for (final names in _sections)
      [
        for (final name in names) ...items.where((item) => item.name == name),
      ],
    items.where((item) => !known.contains(item.name)).toList(),
  ].where((section) => section.isNotEmpty).toList();
}

class SettingsHome extends StatelessWidget {
  const SettingsHome({
    super.key,
    required this.settings,
    required this.onReturn,
  });

  final SettingGroup settings;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Image.asset('assets/images/logo.png', width: 88, height: 88),
        ),
        const SizedBox(height: 14),
        Text(packageInfo?.appName ?? 'YoloChrono',
            style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          "${packageInfo?.version ?? ''} · ${AppLocalizations.of(context)!.offlineBadge}",
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (final section in getSettingSections(settings.settingItems))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: CardContainer(
              child: Column(
                children: [
                  for (final item in section) ...[
                    if (item != section.first && !YoloPaints.material)
                      Divider(
                        height: 2,
                        thickness: 2,
                        color: theme.colorScheme.outline,
                      ),
                    if (item is SettingGroup)
                      SettingGroupCard(
                        settingGroup: item,
                        asRow: true,
                        checkDependentEnableConditions: onReturn,
                      )
                    else if (item is SettingPageLink)
                      SettingPageLinkCard(setting: item, showAsCard: false),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
