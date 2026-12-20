import 'package:intl/intl.dart';

String formatCents(int cents) {
  final NumberFormat format = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 2,
  );
  return format.format(cents / 100);
}
