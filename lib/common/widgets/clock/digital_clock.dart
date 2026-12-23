import 'package:clock_app/common/widgets/clock/digital_clock_display.dart';
import 'package:clock_app/navigation/types/alignment.dart';
import 'package:flutter/material.dart';
import 'package:clock_app/common/widgets/clock_ticker.dart';
import 'package:timezone/timezone.dart' as timezone;

enum ClockType {
  digital,
  analog,
}

class DigitalClock extends StatelessWidget {
  const DigitalClock({
    super.key,
    this.scale = 1,
    this.shouldShowDate = false,
    this.shouldShowSeconds = false,
    this.color,
    this.weight = 700,
    this.timezoneLocation,
    this.horizontalAlignment = ElementAlignment.start,
  });

  final ElementAlignment horizontalAlignment;
  final double scale;
  final bool shouldShowDate;
  final bool shouldShowSeconds;
  final Color? color;

  /// Weight of the digits, from 300 to 900.
  final double weight;
  final timezone.Location? timezoneLocation;

  @override
  Widget build(BuildContext context) {
    return ClockTicker(
        seconds: shouldShowSeconds,
        builder: (context) {
      DateTime dateTime;
      if (timezoneLocation != null) {
        dateTime = timezone.TZDateTime.now(timezoneLocation!);
      } else {
        dateTime = DateTime.now();
      }
      return DigitalClockDisplay(
        scale: scale,
        shouldShowDate: shouldShowDate,
        color: color,
        weight: weight,
        shouldShowSeconds: shouldShowSeconds,
        dateTime: dateTime,
        horizontalAlignment: horizontalAlignment,
      );
    });
  }
}
