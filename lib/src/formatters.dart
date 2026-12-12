import 'package:intl/intl.dart';

String taka(int amount) => '৳${NumberFormat('#,##0', 'en_US').format(amount)}';

String bnNumber(Object value) {
  const english = '0123456789';
  const bangla = '০১২৩৪৫৬৭৮৯';
  return value.toString().split('').map((c) {
    final i = english.indexOf(c);
    return i < 0 ? c : bangla[i];
  }).join();
}

String bnDate(DateTime date) =>
    '${bnNumber(date.day.toString().padLeft(2, '0'))}/${bnNumber(date.month.toString().padLeft(2, '0'))}/${bnNumber(date.year)}';

String bnDateTime(DateTime date) =>
    '${bnDate(date)} ${bnNumber(DateFormat('hh:mm a').format(date))}';
