import 'package:clock_app/alarm/types/alarm.dart';
import 'package:clock_app/alarm/utils/next_alarm.dart';
import 'package:clock_app/common/utils/time_format.dart';
import 'package:clock_app/common/widgets/clock_ticker.dart';
import 'package:clock_app/system/logic/window_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:get_storage/get_storage.dart';

const String _brightnessKey = 'night_clock_brightness';

/// Moves the clock a little every minute, so an OLED screen does not wear out
/// in one place.
Alignment nightClockAlignment(int minutes) {
  const List<double> steps = [-0.5, -0.25, 0, 0.25, 0.5, 0.25, 0, -0.25];
  return Alignment(steps[minutes % 8] * 0.4, steps[(minutes ~/ 8) % 8]);
}

/// A dim, black, always-on clock for the bedside table.
class NightClockScreen extends StatefulWidget {
  const NightClockScreen({super.key});

  @override
  State<NightClockScreen> createState() => _NightClockScreenState();
}

class _NightClockScreenState extends State<NightClockScreen> {
  static const double _minBrightness = 0.01;

  final GetStorage _storage = GetStorage();
  late double _brightness =
      (_storage.read<num>(_brightnessKey) ?? 0.15).toDouble();
  bool _showHint = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WindowControl.setKeepScreenOn(true);
    WindowControl.setBrightness(_brightness);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showHint = false);
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    WindowControl.setKeepScreenOn(false);
    WindowControl.setBrightness(null);
    super.dispose();
  }

  void _handleDrag(DragUpdateDetails details) {
    final double height = MediaQuery.sizeOf(context).height;
    setState(() {
      _brightness = (_brightness - details.delta.dy / height)
          .clamp(_minBrightness, 1.0);
    });
    WindowControl.setBrightness(_brightness);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    // The lowest screen brightness is still bright at night, so text dims too.
    final Color color = Color.lerp(theme.colorScheme.primary, Colors.white, 0.3)!
        .withOpacity(0.35 + 0.65 * _brightness);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        onVerticalDragUpdate: _handleDrag,
        onVerticalDragEnd: (_) => _storage.write(_brightnessKey, _brightness),
        child: Stack(
          children: [
            ClockTicker(
              builder: (context) {
                final DateTime now = DateTime.now();
                final DateTime? next = _nextAlarm()?.currentScheduleDateTime;
                return AnimatedAlign(
                  duration: const Duration(seconds: 2),
                  alignment: nightClockAlignment(
                      now.millisecondsSinceEpoch ~/ 60000),
                  child: FractionallySizedBox(
                    widthFactor: 0.78,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          child: Text(
                            formatTime(context, now),
                            style: theme.textTheme.displayLarge
                                ?.copyWith(fontSize: 160, color: color),
                          ),
                        ),
                        if (next != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.alarm_rounded, size: 20, color: color),
                              const SizedBox(width: 8),
                              Text(formatTime(context, next),
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(color: color)),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedOpacity(
                opacity: _showHint ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text(
                    l10n.nightClockHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Alarm? _nextAlarm() => getNextAlarm();
}
