import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

class TimeDisplay extends StatelessWidget {
  const TimeDisplay({

    super.key,
    required this.format,
    required this.fontSize,
    this.height,
    this.color,
    this.weight = 700,
    required this.dateTime,
  });

  final DateTime dateTime;
  final String format;
  final double fontSize;
  final double? height;
  final Color? color;

  /// Weight of the digits, from 300 to 900.
  final double weight;

  @override
  Widget build(BuildContext context) {
    Locale locale = Localizations.localeOf(context);
    String formattedTime = DateFormat(format, locale.languageCode).format(dateTime);
    return Text(
      formattedTime,
      style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontSize: fontSize,
            height: height,
            color: color,
            fontVariations: [FontVariation('wght', weight)],
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
    );
  }
}
