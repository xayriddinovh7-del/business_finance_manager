import 'package:intl/intl.dart';

abstract class CurrencyFormatter {
  static final NumberFormat _uzs = NumberFormat.currency(
    locale: 'uz_UZ',
    symbol: "so'm ",
    decimalDigits: 0,
  );

  static final NumberFormat _plain = NumberFormat('#,###', 'uz_UZ');

  static String format(double amount) => _uzs.format(amount);

  static String formatCompact(double amount) {
    if (amount.abs() >= 1000000000) {
      return "so'm ${(amount / 1000000000).toStringAsFixed(1)}B";
    }
    if (amount.abs() >= 1000000) {
      return "so'm ${(amount / 1000000).toStringAsFixed(1)}M";
    }
    if (amount.abs() >= 1000) {
      return "so'm ${(amount / 1000).toStringAsFixed(0)}K";
    }
    return format(amount);
  }

  static String formatPlain(double amount) => _plain.format(amount);

  static String formatChange(double percentChange) {
    final sign = percentChange >= 0 ? '+' : '';
    return '$sign${percentChange.toStringAsFixed(1)}%';
  }
}

abstract class DateFormatter {
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'uz_UZ');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'uz_UZ');
  static final DateFormat _full = DateFormat('d MMMM yyyy', 'uz_UZ');
  static final DateFormat _short = DateFormat('dd.MM.yyyy');
  static final DateFormat _time = DateFormat('HH:mm');

  static String monthYear(DateTime date) => _monthYear.format(date);
  static String dayMonth(DateTime date) => _dayMonth.format(date);
  static String full(DateTime date) => _full.format(date);
  static String short(DateTime date) => _short.format(date);
  static String time(DateTime date) => _time.format(date);

  static String relative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Bugun';
    if (diff == 1) return 'Kecha';
    if (diff < 7) return '${diff} kun oldin';
    return short(date);
  }
}
