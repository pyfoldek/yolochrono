/// Whether the app keeps a history of alarms and events on disk.
///
/// This is a plain variable and not a settings lookup, because the logger is
/// used while the settings themselves are being loaded.
bool keepLogs = false;
