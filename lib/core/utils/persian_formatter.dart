import 'package:intl/intl.dart';

/// Utilities for Persian digits, currency formatting, and Jalali dates.
abstract final class PersianFormatter {
  static const List<String> _persianDigits = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  static const List<String> _jalaliMonths = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static final NumberFormat _decimalFormat = NumberFormat('#,###', 'en_US');

  /// Converts ASCII digits in [input] to Persian digits.
  static String toPersianDigits(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(_persianDigits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  /// Converts Persian (`۰-۹`) and Arabic-Indic (`٠-٩`) digits to ASCII.
  static String toEnglishDigits(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 0x06F0 && code <= 0x06F9) {
        buffer.writeCharCode(48 + (code - 0x06F0));
      } else if (code >= 0x0660 && code <= 0x0669) {
        buffer.writeCharCode(48 + (code - 0x0660));
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  /// Formats an integer with thousand separators and Persian digits.
  static String formatNumber(int value) {
    return toPersianDigits(_decimalFormat.format(value));
  }

  /// Formats an amount in Toman with Persian digits (e.g. `۲۵۰,۰۰۰ تومان`).
  static String formatToman(int value) {
    return '${formatNumber(value)} تومان';
  }

  /// Formats a recording [duration] as `MM:SS` in ASCII digits.
  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 3599);
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Formats [dateTime] relative to [now] (e.g. `امروز • ۱۳:۲۰`).
  static String formatRelativeTime(DateTime dateTime, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final dayDiff = today.difference(target).inDays;

    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final timePart = toPersianDigits('$hour:$minute');

    if (dayDiff == 0) {
      return 'امروز • $timePart';
    }
    if (dayDiff == 1) {
      return 'دیروز • $timePart';
    }
    if (dayDiff > 1 && dayDiff <= 6) {
      return '${toPersianDigits(dayDiff.toString())} روز پیش';
    }
    final jalali = toJalali(dateTime);
    final monthName = _jalaliMonths[jalali.month - 1];
    return '${toPersianDigits(jalali.day.toString())} $monthName';
  }

  /// Returns the Persian month and year label (e.g. `آذر ۱۴۰۵`).
  static String persianMonthYear(DateTime dateTime) {
    final jalali = toJalali(dateTime);
    final monthName = _jalaliMonths[jalali.month - 1];
    return '$monthName ${toPersianDigits(jalali.year.toString())}';
  }

  /// Converts a Gregorian [DateTime] to a Jalali `(year, month, day)` record.
  static ({int year, int month, int day}) toJalali(DateTime date) {
    final gy = date.year;
    final gm = date.month;
    final gd = date.day;

    const gdm = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    final gy2 = (gm > 2) ? (gy + 1) : gy;
    var days = 355666 +
        (365 * gy) +
        ((gy2 + 3) ~/ 4) -
        ((gy2 + 99) ~/ 100) +
        ((gy2 + 399) ~/ 400) +
        gd +
        gdm[gm - 1];

    var jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }

    final int jm;
    final int jd;
    if (days < 186) {
      jm = 1 + (days ~/ 31);
      jd = 1 + (days % 31);
    } else {
      jm = 7 + ((days - 186) ~/ 30);
      jd = 1 + ((days - 186) % 30);
    }
    return (year: jy, month: jm, day: jd);
  }
}

