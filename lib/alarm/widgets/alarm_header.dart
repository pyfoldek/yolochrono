import 'package:clock_app/alarm/logic/new_alarm_snackbar.dart';
import 'package:clock_app/alarm/types/alarm.dart';
import 'package:clock_app/common/widgets/card_container.dart';
import 'package:clock_app/common/widgets/clock_ticker.dart';
import 'package:clock_app/common/widgets/icon_tile.dart';
import 'package:clock_app/theme/types/theme_extension.dart';
import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

const List<Duration> quickAlarmDurations = [
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(hours: 1),
  Duration(hours: 2),
  Duration(hours: 8),
];

/// The time left until the next alarm, and one-tap alarms below it.
class AlarmHeader extends StatelessWidget {
  const AlarmHeader({
    super.key,
    required this.nextAlarm,
    required this.onQuickAlarm,
    required this.onOpenSleep,
  });

  final Alarm? nextAlarm;
  final void Function(Duration) onQuickAlarm;
  final VoidCallback onOpenSleep;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final double gap = theme.extension<ThemeSettingExtension>()!.gap;

    Widget chip(String label, VoidCallback onPressed, {IconData? icon}) =>
        Padding(
          padding: EdgeInsets.only(right: gap * 2),
          child: ActionChip(
            avatar: icon == null
                ? null
                : Icon(icon, size: 18, color: colorScheme.onPrimaryContainer),
            label: Text(label),
            onPressed: onPressed,
            side: BorderSide(
              color: YoloPaints.line(theme.brightness),
              width: 2,
            ),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            backgroundColor: icon == null
                ? colorScheme.surface
                : colorScheme.primaryContainer,
            labelStyle: theme.textTheme.labelMedium?.copyWith(
              color: icon == null
                  ? colorScheme.onSurface
                  : colorScheme.onPrimaryContainer,
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (nextAlarm?.currentScheduleDateTime != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CardContainer(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    IconTile(
                      Icons.alarm_on_rounded,
                      size: 52,
                      color: colorScheme.onPrimaryContainer.withOpacity(0.14),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ClockTicker(
                        builder: (context) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.nextAlarmTitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onPrimaryContainer
                                      .withOpacity(0.8)),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                getShortRemainingAlarmTimeText(
                                    context, nextAlarm!),
                                style: theme.textTheme.displayMedium?.copyWith(
                                    color: colorScheme.onPrimaryContainer),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 8 + gap, vertical: gap),
          child: Row(
            children: [
              chip(l10n.sleepTitle, onOpenSleep, icon: Icons.bedtime_rounded),
              for (final Duration duration in quickAlarmDurations)
                chip(
                  "+${duration.inHours > 0 ? l10n.shortHoursString(duration.inHours) : l10n.shortMinutesString(duration.inMinutes)}",
                  () => onQuickAlarm(duration),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
