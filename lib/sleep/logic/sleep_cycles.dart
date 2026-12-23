const Duration sleepCycle = Duration(minutes: 90);

/// Cycle counts worth offering, from a full night down to a short one.
const List<int> sleepCycleCounts = [6, 5, 4, 3];

/// When to wake up after going to bed at [bedtime].
DateTime wakeTimeFor(DateTime bedtime, int cycles, Duration fallAsleep) =>
    bedtime.add(fallAsleep + sleepCycle * cycles);

/// When to go to bed to wake up at [wakeTime].
DateTime bedtimeFor(DateTime wakeTime, int cycles, Duration fallAsleep) =>
    wakeTime.subtract(fallAsleep + sleepCycle * cycles);

/// The first moment after [now] when the clock shows [hour]:[minute].
DateTime nextOccurrence(DateTime now, int hour, int minute) {
  final DateTime today = DateTime(now.year, now.month, now.day, hour, minute);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour, minute);
}
