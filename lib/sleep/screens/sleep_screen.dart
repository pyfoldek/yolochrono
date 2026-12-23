import 'package:clock_app/common/types/time.dart';
import 'package:clock_app/common/utils/time_format.dart';
import 'package:clock_app/common/widgets/card_container.dart';
import 'package:clock_app/common/widgets/clock_ticker.dart';
import 'package:clock_app/common/widgets/icon_tile.dart';
import 'package:clock_app/common/widgets/list/static_list_view.dart';
import 'package:clock_app/common/widgets/time_picker.dart';
import 'package:clock_app/navigation/widgets/app_top_bar.dart';
import 'package:clock_app/sleep/logic/sleep_cycles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:get_storage/get_storage.dart';

const String _fallAsleepKey = 'sleep_fall_asleep_minutes';
const String _wakeMinutesKey = 'sleep_wake_minutes';

/// Suggests times that fall between sleep cycles. Pops with the [Time] of the
/// alarm the user picked.
class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  final GetStorage _storage = GetStorage();
  late int _fallAsleepMinutes = _storage.read<int>(_fallAsleepKey) ?? 15;
  late TimeOfDay _wakeTime = _readWakeTime();
  bool _wakeMode = false;

  TimeOfDay _readWakeTime() {
    final int minutes = _storage.read<int>(_wakeMinutesKey) ?? 7 * 60;
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  Future<void> _pickWakeTime() async {
    final result = await showTimePickerDialog(
      context: context,
      initialTime: _wakeTime,
      title: AppLocalizations.of(context)!.selectTime,
      cancelText: AppLocalizations.of(context)!.cancelButton,
      confirmText: AppLocalizations.of(context)!.saveButton,
      useSimple: true,
    );
    if (result == null || !mounted) return;
    setState(() => _wakeTime = result.value);
    _storage.write(_wakeMinutesKey, _wakeTime.hour * 60 + _wakeTime.minute);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppTopBar(title: l10n.sleepTitle),
      body: ClockTicker(
        builder: (context) {
          final DateTime now = DateTime.now();
          return StaticListView(
            children: [
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    textStyle: theme.textTheme.labelMedium,
                  ),
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.sleepNow)),
                    ButtonSegment(value: true, label: Text(l10n.sleepWakeAt)),
                  ],
                  selected: {_wakeMode},
                  onSelectionChanged: (value) =>
                      setState(() => _wakeMode = value.first),
                ),
              ),
              const SizedBox(height: 8),
              if (_wakeMode) _buildWakeTime(theme),
              for (final int cycles in sleepCycleCounts)
                _buildOption(theme, l10n, now, cycles),
              _buildFallAsleep(theme, l10n),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.sleepHint,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWakeTime(ThemeData theme) {
    final ColorScheme colorScheme = theme.colorScheme;
    return CardContainer(
      color: colorScheme.primaryContainer,
      onTap: _pickWakeTime,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            formatTime(
                context, DateTime(2000, 1, 1, _wakeTime.hour, _wakeTime.minute)),
            textAlign: TextAlign.center,
            style: theme.textTheme.displayLarge
                ?.copyWith(color: colorScheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }

  Widget _buildOption(
      ThemeData theme, AppLocalizations l10n, DateTime now, int cycles) {
    final ColorScheme colorScheme = theme.colorScheme;
    final Duration fallAsleep = Duration(minutes: _fallAsleepMinutes);
    final DateTime wake = _wakeMode
        ? nextOccurrence(now, _wakeTime.hour, _wakeTime.minute)
        : wakeTimeFor(now, cycles, fallAsleep);
    final DateTime shown =
        _wakeMode ? bedtimeFor(wake, cycles, fallAsleep) : wake;
    // It is already too late to get this many cycles.
    if (_wakeMode && shown.isBefore(now)) return const SizedBox.shrink();

    final Duration asleep = sleepCycle * cycles;
    final String hours = l10n.shortHoursString(asleep.inHours);
    final int minutes = asleep.inMinutes % 60;
    final String length =
        minutes == 0 ? hours : "$hours ${l10n.shortMinutesString(minutes)}";

    return CardContainer(
      onTap: () => Navigator.of(context)
          .pop(Time(hour: wake.hour, minute: wake.minute)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconTile(
              _wakeMode ? Icons.bedtime_rounded : Icons.alarm_rounded,
              size: 52,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatTime(context, shown),
                    style: theme.textTheme.displayMedium,
                  ),
                  Text(
                    "${l10n.sleepCycles(cycles)} · $length",
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.add_alarm_rounded, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildFallAsleep(ThemeData theme, AppLocalizations l10n) {
    return CardContainer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l10n.sleepFallAsleep,
                      style: theme.textTheme.headlineMedium),
                ),
                Text(l10n.shortMinutesString(_fallAsleepMinutes),
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Slider(
              value: _fallAsleepMinutes.toDouble(),
              max: 60,
              divisions: 12,
              onChanged: (value) =>
                  setState(() => _fallAsleepMinutes = value.round()),
              onChangeEnd: (value) =>
                  _storage.write(_fallAsleepKey, value.round()),
            ),
          ],
        ),
      ),
    );
  }
}
