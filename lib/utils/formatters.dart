import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final _currency = NumberFormat.currency(symbol: '₹ ', decimalDigits: 2);
  static final _date = DateFormat('dd MMM yyyy');
  static final _dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final _shortDate = DateFormat('dd/MM/yy');

  static String currency(double amount) => _currency.format(amount);

  static String date(DateTime dt) => _date.format(dt);

  static String dateTime(DateTime dt) => _dateTime.format(dt);

  static String shortDate(DateTime dt) => _shortDate.format(dt);
}
