

import 'package:intl/intl.dart';

class Helpers {
  static String formatTimestamp(DateTime timestamp) {
    return DateFormat('hh:mm a').format(timestamp);
  }
}
