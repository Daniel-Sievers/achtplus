part of '../main.dart';

const bg = Color(0xff171a1f);
const surface = Color(0xff22262d);
const line = Color(0xff333a43);
const muted = Color(0xffa6afb9);
const green = Color(0xff83d3a4);
const blue = Color(0xff92bcf4);
const violet = Color(0xffc1a7f2);
const gold = Color(0xffe6c27e);
const red = Color(0xfff39a98);
const maxAppWidth = 400.0;
const months = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember'
];
String dateLabel(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime shiftDay(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
String money(int cents) {
  final abs = cents.abs();
  final whole = (abs ~/ 100)
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${cents < 0 ? '−' : ''}$whole,${(abs % 100).toString().padLeft(2, '0')} €';
}

int? parseCents(String input) {
  final s = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(s)) return null;
  final parts = s.split('.');
  return int.parse(parts[0]) * 100 +
      (parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0);
}
