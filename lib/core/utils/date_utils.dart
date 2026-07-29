/// Date formatting utilities.
class AppDateUtils {
  AppDateUtils._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Formats date to a human readable format: e.g. "Oct 24, 2023"
  static String formatDate(DateTime date) {
    final month = _months[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  /// Formats time to 12-hour AM/PM format: e.g. "09:30 AM"
  static String formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final formattedHourStr = formattedHour.toString().padLeft(2, '0');
    return '$formattedHourStr:$minute $period';
  }

  /// Formats datetime: e.g. "Wednesday, 22 May • 04:30 PM"
  static String formatDateTime(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final day = date.day;
    final monthName = _months[date.month - 1];
    final timeStr = formatTime(date);
    return '$weekday, $day $monthName • $timeStr';
  }

  /// Returns a relative status like "2 mins ago", "1 hour ago", etc.
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? "min" : "mins"} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? "hour" : "hours"} ago';
    } else {
      final days = difference.inDays;
      if (days == 1) return 'yesterday';
      return formatDate(date);
    }
  }
}
