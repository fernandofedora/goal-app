import 'package:intl/intl.dart';

import 'currencies.dart';

/// Formatea un monto con el símbolo de la moneda del usuario delante (como
/// la web) y los separadores del idioma activo: `$1,245.30` / `$1.245,30`.
String formatMoney(
  num amount, {
  required String currencyCode,
  required String locale,
  bool showSign = false,
}) {
  final currency = currencyFor(currencyCode);
  final format = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 2,
  );
  final text = '${currency.symbol}${format.format(amount.abs())}';
  if (amount < 0) return '− $text';
  if (showSign && amount > 0) return '+ $text';
  return text;
}

/// Interpreta lo que escribe el usuario (`12,5`, `1.234,50`, `12.5`).
/// Devuelve `null` si no es un número.
double? parseAmount(String input) {
  var s = input.trim().replaceAll(RegExp(r'[^\d,.\-]'), '');
  if (s.isEmpty) return null;
  final lastComma = s.lastIndexOf(',');
  final lastDot = s.lastIndexOf('.');
  if (lastComma > lastDot) {
    // La coma es el separador decimal: los puntos son de miles.
    s = s.replaceAll('.', '').replaceAll(',', '.');
  } else {
    s = s.replaceAll(',', '');
  }
  return double.tryParse(s);
}

/// Monto para mostrar en un campo editable, sin símbolo (`1245.5` → `1245.50`).
String amountForInput(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(2);
