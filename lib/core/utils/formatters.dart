import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _currency =
      NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  static final _compact = NumberFormat.compactCurrency(symbol: r'$');

  static String money(double value) => _currency.format(value);

  static String signedMoney(double value) =>
      '${value >= 0 ? '+' : '-'}${_currency.format(value.abs())}';

  static String compact(double value) => _compact.format(value);

  static String day(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEE, d MMM').format(date);
  }

  static String time(DateTime date) => DateFormat('h:mm a').format(date);

  static String cardNumber(String last4) => '••••  ••••  ••••  $last4';
}
