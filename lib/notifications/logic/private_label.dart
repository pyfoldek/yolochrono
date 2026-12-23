import 'package:clock_app/settings/data/settings_schema.dart';

/// The label to use in a notification: empty when the user hides labels.
String getNotificationLabel(String label) {
  final bool hidden =
      appSettings.getGroup("Privacy").getSetting("Hide Labels").value;
  return hidden ? "" : label;
}
