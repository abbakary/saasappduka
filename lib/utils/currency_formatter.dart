import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _formatter = NumberFormat.currency(
    locale: 'en_US', // Use en_US for standard comma/dot format
    symbol: 'Tsh ',
    decimalDigits: 0,
  );

  static String format(dynamic amount) {
    if (amount == null) return 'Tsh 0';
    return _formatter.format(amount);
  }

  static String formatShort(dynamic amount) {
    if (amount == null) return '0';
    double value = double.tryParse(amount.toString()) ?? 0.0;
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}
