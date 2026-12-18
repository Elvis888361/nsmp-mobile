import 'package:intl/intl.dart';

String kes(int cents) => 'KES ${NumberFormat.decimalPattern('en_KE').format((cents / 100).round())}';
String temp(double? v) => v == null ? '–' : '${v.toStringAsFixed(1)} °C';
String clock(DateTime d) => DateFormat('HH:mm').format(d);
String dayLabel(DateTime d) => DateFormat('d MMM').format(d);

String ago(DateTime? d) {
  if (d == null) return 'never';
  final m = DateTime.now().difference(d).inMinutes;
  if (m < 1) return 'just now';
  if (m < 60) return '$m min ago';
  final h = m ~/ 60;
  return h < 24 ? '$h h ${m % 60} min ago' : '${h ~/ 24} d ago';
}

String since(DateTime? d) {
  if (d == null) return '';
  final m = DateTime.now().difference(d).inMinutes;
  return m < 60 ? '$m min' : '${m ~/ 60} h ${m % 60} min';
}
