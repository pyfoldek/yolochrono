import 'package:clock_app/developer/logic/log_policy.dart';
import 'package:logger/logger.dart';

class FileLogFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    return keepLogs || event.level.value >= Level.error.value;
  }
}
