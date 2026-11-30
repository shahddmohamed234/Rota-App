abstract final class DateTimeHelper {
  DateTimeHelper._();

  static const List<String> _shortMonths = <String>[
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

  static String formatShortDate(DateTime date) {
    final String month = _shortMonths[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  static String formatDateWithTime(DateTime date) {
    final String hour = _twoDigits(date.hour);
    final String minute = _twoDigits(date.minute);
    return '${formatDateWithTime(date)} • $hour:$minute';
  }

  static String formatRelativeTime(DateTime date, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();
    final Duration diff = reference.difference(date);

    if (diff.isNegative || diff.inMinutes < 1) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return formatShortDate(date);
  }

  static String getTimeOfDayGreeting({DateTime? now}) {
    final int hour = (now ?? DateTime.now()).hour;

    if (hour >= 5 && hour <= 11) {
      return 'Good Morning';
    }
    if (hour >= 12 && hour <= 17) {
      return 'Good Afternoon';
    }
    if (hour >= 18 && hour <= 21) {
      return 'Good Evening';
    }
    return 'Happ Studying';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
