import 'package:clock_app/clock/screens/night_clock_screen.dart';
import 'package:clock_app/common/widgets/clock_ticker.dart';
import 'package:clock_app/sleep/logic/sleep_cycles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fallAsleep = Duration(minutes: 15);

  test('wake time adds the cycles and the time to fall asleep', () {
    expect(wakeTimeFor(DateTime(2026, 1, 1, 23), 5, fallAsleep),
        DateTime(2026, 1, 2, 6, 45));
  });

  test('bedtime is the inverse of wake time', () {
    final wake = DateTime(2026, 1, 2, 7);
    for (final cycles in sleepCycleCounts) {
      final bedtime = bedtimeFor(wake, cycles, fallAsleep);
      expect(wakeTimeFor(bedtime, cycles, fallAsleep), wake);
    }
  });

  test('next occurrence is always in the future', () {
    final now = DateTime(2026, 1, 31, 7);
    expect(nextOccurrence(now, 7, 0), DateTime(2026, 2, 1, 7));
    expect(nextOccurrence(now, 7, 1), DateTime(2026, 1, 31, 7, 1));
  });

  test('the ticker waits exactly until the shown time changes', () {
    final now = DateTime(2026, 1, 1, 12, 0, 59, 250);
    expect(untilNextTick(now, seconds: true),
        const Duration(milliseconds: 750));
    expect(untilNextTick(now, seconds: false),
        const Duration(milliseconds: 750));
    expect(untilNextTick(DateTime(2026), seconds: false),
        const Duration(minutes: 1));
  });

  test('the night clock moves every minute and stays on screen', () {
    for (int minute = 0; minute < 200; minute++) {
      final position = nightClockAlignment(minute);
      expect(position, isNot(nightClockAlignment(minute + 1)));
      expect(position.x.abs(), lessThanOrEqualTo(1));
      expect(position.y.abs(), lessThanOrEqualTo(1));
    }
  });
}
