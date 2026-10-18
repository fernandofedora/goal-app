import 'package:flutter/painting.dart';

/// Los DECIMAL de MySQL llegan como string (`"12.50"`); otros campos como número.
double toDouble(Object? value) => switch (value) {
  final num n => n.toDouble(),
  final String s => double.tryParse(s) ?? 0,
  _ => 0,
};

double? toDoubleOrNull(Object? value) => value == null ? null : toDouble(value);

int? toIntOrNull(Object? value) => switch (value) {
  final int n => n,
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

/// `#8b5cf6` → [Color]. Cae en gris si el valor no es válido.
Color parseHexColor(Object? value, {Color fallback = const Color(0xFF9CA3AF)}) {
  if (value is! String) return fallback;
  var hex = value.replaceFirst('#', '');
  if (hex.length == 3) hex = hex.split('').map((c) => '$c$c').join();
  if (hex.length != 6) return fallback;
  final v = int.tryParse(hex, radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

String toHexColor(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

/// Fechas DATEONLY del servidor (`YYYY-MM-DD`) como fecha local sin hora.
DateTime parseDateOnly(Object? value) {
  if (value is String && value.length >= 10) {
    final p = value.substring(0, 10).split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String formatDateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
