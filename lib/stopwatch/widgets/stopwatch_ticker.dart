import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/types/setting.dart';
import 'package:clock_app/settings/types/setting_group.dart';
import 'package:clock_app/stopwatch/types/stopwatch.dart';
import 'package:clock_app/stopwatch/widgets/lap_comparer.dart';
import 'package:clock_app/timer/types/time_duration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class StopwatchTicker extends StatefulWidget {
  const StopwatchTicker({super.key, required this.stopwatch});

  final ClockStopwatch stopwatch;

  @override
  State<StopwatchTicker> createState() => _StopwatchTickerState();
}

class _StopwatchTickerState extends State<StopwatchTicker> {
  late Setting _showMillisecondsSetting;
  late Setting _showPreviousLapBarSetting;
  late Setting _showFastestLapBarSetting;
  late Setting _showSlowestLapBarSetting;
  late Setting _showAverageLapBarSetting;
  late Ticker ticker;

  /// Draws every frame only while the stopwatch is running.
  void _syncTicker() {
    if (widget.stopwatch.isRunning == ticker.isActive) return;
    widget.stopwatch.isRunning ? ticker.start() : ticker.stop();
  }

  @override
  void didUpdateWidget(StopwatchTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  void update(dynamic value) {
    setState(() {});
  }

  void tick(Duration elapsed) {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    ticker = Ticker(tick);
    _syncTicker();

    _showMillisecondsSetting = appSettings
        .getGroup("Stopwatch")
        .getGroup("Time Format")
        .getSetting("Show Milliseconds");
    _showMillisecondsSetting.addListener(update);

    SettingGroup lapComparisonSettings =
        appSettings.getGroup("Stopwatch").getGroup("Comparison Lap Bars");

    _showPreviousLapBarSetting =
        lapComparisonSettings.getSetting("Show Previous Lap");
    _showFastestLapBarSetting =
        lapComparisonSettings.getSetting("Show Fastest Lap");
    _showSlowestLapBarSetting =
        lapComparisonSettings.getSetting("Show Slowest Lap");
    _showAverageLapBarSetting =
        lapComparisonSettings.getSetting("Show Average Lap");
    _showPreviousLapBarSetting.addListener(update);
    _showFastestLapBarSetting.addListener(update);
    _showSlowestLapBarSetting.addListener(update);
    _showAverageLapBarSetting.addListener(update);
  }

  @override
  void dispose() {
    _showMillisecondsSetting.removeListener(update);
    _showPreviousLapBarSetting.removeListener(update);
    _showFastestLapBarSetting.removeListener(update);
    _showSlowestLapBarSetting.removeListener(update);
    _showAverageLapBarSetting.removeListener(update);

    ticker.stop();
    ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    // ColorScheme colorScheme = theme.colorScheme;
    TextTheme textTheme = theme.textTheme;
    // There is nothing to compare with until the first lap is finished.
    final bool hasLaps = widget.stopwatch.finishedLaps.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SizedBox(
                width: double.infinity,
                height: 96,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    TimeDuration.fromMilliseconds(
                            widget.stopwatch.elapsedMilliseconds)
                        .toTimeString(
                            showMilliseconds: _showMillisecondsSetting.value),
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: 80,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            if (hasLaps && _showPreviousLapBarSetting.value) ...[
              const SizedBox(height: 4),
              LapComparer(
                stopwatch: widget.stopwatch,
                comparisonLap: widget.stopwatch.previousLap,
                label: AppLocalizations.of(context)!.stopwatchPrevious,
                color: Colors.blue,
              ),
            ],
            if (hasLaps && _showFastestLapBarSetting.value) ...[
              const SizedBox(height: 4),
              LapComparer(
                stopwatch: widget.stopwatch,
                comparisonLap: widget.stopwatch.fastestLap,
                label: AppLocalizations.of(context)!.stopwatchFastest,
                color: Colors.red,
              ),
            ],
            if (hasLaps && _showSlowestLapBarSetting.value) ...[
              const SizedBox(height: 4),
              LapComparer(
                stopwatch: widget.stopwatch,
                comparisonLap: widget.stopwatch.slowestLap,
                label: AppLocalizations.of(context)!.stopwatchSlowest,
                color: Colors.orange,
              ),
            ],
            if (hasLaps && _showAverageLapBarSetting.value) ...[
              const SizedBox(height: 4),
              LapComparer(
                stopwatch: widget.stopwatch,
                comparisonLap: widget.stopwatch.averageLap,
                label: AppLocalizations.of(context)!.stopwatchAverage,
                color: Colors.green,
                showLapNumber: false,
              ),
            ]
          ],
        ),
      ),
    );
  }
}
