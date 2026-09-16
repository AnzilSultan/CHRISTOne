import 'package:intl/intl.dart';

extension DateExtensions on DateTime {
  String get formatted => DateFormat('dd MMM yyyy').format(this);
  String get formattedShort => DateFormat('dd MMM').format(this);
  String get formattedTime => DateFormat('hh:mm a').format(this);
  String get formattedDateTime => DateFormat('dd MMM yyyy, hh:mm a').format(this);
  String get monthYear => DateFormat('MMMM yyyy').format(this);
  String get dayOfWeek => DateFormat('EEEE').format(this);
  String get dayOfWeekShort => DateFormat('EEE').format(this);
  
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
  
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }
  
  bool get isThisWeek {
    final now = DateTime.now();
    final difference = now.difference(this).inDays;
    return difference >= 0 && difference < 7 && now.weekday >= weekday;
  }
  
  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }
  
  String get relativeDate {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    return formatted;
  }
  
  DateTime get startOfDay => DateTime(year, month, day);
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);
  
  DateTime get startOfWeek {
    final difference = weekday - DateTime.monday;
    final start = subtract(Duration(days: difference));
    return DateTime(start.year, start.month, start.day);
  }
  
  DateTime get startOfMonth => DateTime(year, month, 1);
  DateTime get endOfMonth {
    final nextMonth = month < 12 ? month + 1 : 1;
    final nextYear = month < 12 ? year : year + 1;
    return DateTime(nextYear, nextMonth, 1).subtract(const Duration(milliseconds: 1));
  }
}
