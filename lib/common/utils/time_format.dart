import 'package:clock_app/clock/types/time.dart';
import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The time format chosen in the settings.
TimeFormat getAppTimeFormat() => appSettings
    .getGroup('General')
    .getGroup('Display')
    .getSetting('Time Format')
    .value;

String formatTime(BuildContext context, DateTime time) =>
    DateFormat(getTimeFormatString(context, getAppTimeFormat())).format(time);

String getTimeFormatString(BuildContext context, TimeFormat timeFormat,
    {bool showMeridiem = true, String separator = "default"}) {
  if (timeFormat == TimeFormat.device) {
    if (MediaQuery.of(context).alwaysUse24HourFormat) {
      timeFormat = TimeFormat.h24;
    } else {
      timeFormat = TimeFormat.h12;
    }
  }

if (separator == "default") {
  separator = ":";
}

  return timeFormat == TimeFormat.h12
      ? "h${separator}mm${showMeridiem ? " a" : ""}"
      : "HH${separator}mm";
}
