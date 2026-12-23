import 'dart:async';

import 'package:flutter/widgets.dart';

/// Rebuilds exactly when the shown time changes: at the start of every second,
/// or only at the start of every minute when seconds are hidden.
class ClockTicker extends StatefulWidget {
  const ClockTicker({super.key, required this.builder, this.seconds = false});

  final bool seconds;
  final WidgetBuilder builder;

  @override
  State<ClockTicker> createState() => _ClockTickerState();
}

/// Time left until the next second or minute begins.
Duration untilNextTick(DateTime now, {required bool seconds}) {
  final int elapsed = now.microsecond +
      now.millisecond * 1000 +
      (seconds ? 0 : now.second * Duration.microsecondsPerSecond);
  final int period =
      seconds ? Duration.microsecondsPerSecond : Duration.microsecondsPerMinute;
  return Duration(microseconds: period - elapsed);
}

class _ClockTickerState extends State<ClockTicker> with WidgetsBindingObserver {
  Timer? _timer;

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(untilNextTick(DateTime.now(), seconds: widget.seconds), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void didUpdateWidget(ClockTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds) _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The process may have been frozen, or the clock changed, in background.
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _schedule();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
