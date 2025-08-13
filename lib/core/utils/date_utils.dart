import 'package:intl/intl.dart';

/// Date Utilities
/// Contains all date/time formatting and manipulation functions
class DateUtils {
  // Common date formats
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _timeFormat12 = DateFormat('h:mm a');
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _fullDateFormat = DateFormat('EEEE, MMMM dd, yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MMM dd');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM');
  
  /// Get current timestamp
  static DateTime now() => DateTime.now();
  
  /// Get current timestamp in milliseconds
  static int nowMillis() => DateTime.now().millisecondsSinceEpoch;
  
  /// Format time for chat messages (e.g., "14:30" or "2:30 PM")
  static String formatMessageTime(DateTime dateTime, {bool use24Hour = true}) {
    return use24Hour 
        ? _timeFormat.format(dateTime)
        : _timeFormat12.format(dateTime);
  }
  
  /// Format date for chat headers (e.g., "Today", "Yesterday", "Dec 25")
  static String formatChatDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (messageDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (messageDate.isAtSameMomentAs(yesterday)) {
      return 'Yesterday';
    } else if (messageDate.year == now.year) {
      return _shortDateFormat.format(dateTime);
    } else {
      return _dayMonthFormat.format(dateTime);
    }
  }
  
  /// Format last seen time (e.g., "last seen 2 hours ago")
  static String formatLastSeen(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'last seen just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'last seen ${minutes} ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'last seen ${hours} ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return 'last seen ${days} ${days == 1 ? 'day' : 'days'} ago';
    } else {
      return 'last seen ${_shortDateFormat.format(dateTime)}';
    }
  }
  
  /// Format call duration (e.g., "01:23", "1h 23m")
  static String formatCallDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '00:${seconds.toString().padLeft(2, '0')}';
    }
  }
  
  /// Format relative time (e.g., "2 minutes ago", "3 hours ago")
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '${minutes} ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '${hours} ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 30) {
      final days = difference.inDays;
      return '${days} ${days == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months} ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years} ${years == 1 ? 'year' : 'years'} ago';
    }
  }
  
  /// Format timestamp for notifications
  static String formatNotificationTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return _shortDateFormat.format(dateTime);
    }
  }
  
  /// Check if date is today
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
           dateTime.month == now.month &&
           dateTime.day == now.day;
  }
  
  /// Check if date is yesterday
  static bool isYesterday(DateTime dateTime) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    return dateTime.year == yesterday.year &&
           dateTime.month == yesterday.month &&
           dateTime.day == yesterday.day;
  }
  
  /// Check if date is this week
  static bool isThisWeek(DateTime dateTime) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    return dateTime.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
           dateTime.isBefore(endOfWeek.add(const Duration(days: 1)));
  }
  
  /// Check if date is this month
  static bool isThisMonth(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }
  
  /// Check if date is this year
  static bool isThisYear(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year;
  }
  
  /// Get start of day
  static DateTime startOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }
  
  /// Get end of day
  static DateTime endOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day, 23, 59, 59, 999);
  }
  
  /// Get start of week (Monday)
  static DateTime startOfWeek(DateTime dateTime) {
    final daysFromMonday = dateTime.weekday - 1;
    return startOfDay(dateTime.subtract(Duration(days: daysFromMonday)));
  }
  
  /// Get end of week (Sunday)
  static DateTime endOfWeek(DateTime dateTime) {
    final daysToSunday = 7 - dateTime.weekday;
    return endOfDay(dateTime.add(Duration(days: daysToSunday)));
  }
  
  /// Get start of month
  static DateTime startOfMonth(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, 1);
  }
  
  /// Get end of month
  static DateTime endOfMonth(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month + 1, 0, 23, 59, 59, 999);
  }
  
  /// Get age from birth date
  static int getAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }
  
  /// Convert timestamp to DateTime
  static DateTime fromTimestamp(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
  
  /// Convert DateTime to timestamp
  static int toTimestamp(DateTime dateTime) {
    return dateTime.millisecondsSinceEpoch;
  }
  
  /// Parse date string with fallback
  static DateTime? parseDate(String? dateString, {String? format}) {
    if (dateString == null || dateString.isEmpty) return null;
    
    try {
      if (format != null) {
        return DateFormat(format).parse(dateString);
      }
      
      // Try common formats
      final formats = [
        'yyyy-MM-dd HH:mm:ss',
        'yyyy-MM-dd',
        'dd/MM/yyyy',
        'MM/dd/yyyy',
        'dd-MM-yyyy',
        'yyyy-MM-ddTHH:mm:ss.SSSZ',
        'yyyy-MM-ddTHH:mm:ssZ',
      ];
      
      for (final fmt in formats) {
        try {
          return DateFormat(fmt).parse(dateString);
        } catch (e) {
          // Continue to next format
        }
      }
      
      // Try DateTime.parse as last resort
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }
  
  /// Format date with custom format
  static String formatCustom(DateTime dateTime, String format) {
    try {
      return DateFormat(format).format(dateTime);
    } catch (e) {
      return dateTime.toString();
    }
  }
  
  /// Get day of week name
  static String getDayName(DateTime dateTime, {bool abbreviated = false}) {
    final format = abbreviated ? DateFormat('EEE') : DateFormat('EEEE');
    return format.format(dateTime);
  }
  
  /// Get month name
  static String getMonthName(DateTime dateTime, {bool abbreviated = false}) {
    final format = abbreviated ? DateFormat('MMM') : DateFormat('MMMM');
    return format.format(dateTime);
  }
  
  /// Check if two dates are on the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
  
  /// Get time zone offset
  static String getTimeZoneOffset() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final hours = offset.inHours;
    final minutes = offset.inMinutes.remainder(60).abs();
    
    final sign = hours >= 0 ? '+' : '-';
    return '${sign}${hours.abs().toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }
  
  /// Get business days between two dates
  static int getBusinessDaysBetween(DateTime startDate, DateTime endDate) {
    int businessDays = 0;
    DateTime current = startDate;
    
    while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
      if (current.weekday < 6) { // Monday = 1, Friday = 5
        businessDays++;
      }
      current = current.add(const Duration(days: 1));
    }
    
    return businessDays;
  }
  
  /// Check if date is weekend
  static bool isWeekend(DateTime dateTime) {
    return dateTime.weekday == 6 || dateTime.weekday == 7; // Saturday or Sunday
  }
  
  /// Get next business day
  static DateTime getNextBusinessDay(DateTime dateTime) {
    DateTime nextDay = dateTime.add(const Duration(days: 1));
    
    while (isWeekend(nextDay)) {
      nextDay = nextDay.add(const Duration(days: 1));
    }
    
    return nextDay;
  }
  
  /// Get previous business day
  static DateTime getPreviousBusinessDay(DateTime dateTime) {
    DateTime previousDay = dateTime.subtract(const Duration(days: 1));
    
    while (isWeekend(previousDay)) {
      previousDay = previousDay.subtract(const Duration(days: 1));
    }
    
    return previousDay;
  }
  
  /// Format date range
  static String formatDateRange(DateTime startDate, DateTime endDate) {
    if (isSameDay(startDate, endDate)) {
      return _fullDateFormat.format(startDate);
    } else if (startDate.year == endDate.year && startDate.month == endDate.month) {
      return '${DateFormat('dd').format(startDate)} - ${DateFormat('dd MMM yyyy').format(endDate)}';
    } else if (startDate.year == endDate.year) {
      return '${DateFormat('dd MMM').format(startDate)} - ${DateFormat('dd MMM yyyy').format(endDate)}';
    } else {
      return '${DateFormat('dd MMM yyyy').format(startDate)} - ${DateFormat('dd MMM yyyy').format(endDate)}';
    }
  }
  
  // Prevent instantiation
  const DateUtils._();
}