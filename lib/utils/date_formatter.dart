import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String date(DateTime d) => DateFormat('MMM d, y').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);
  static String dateTime(DateTime d) =>
      DateFormat('MMM d, y • h:mm a').format(d);
  static String shortDate(DateTime d) => DateFormat('MMM d').format(d);
  static String full(DateTime d) => DateFormat('EEEE, MMM d, y • h:mm a').format(d);

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(d);
  }
}
