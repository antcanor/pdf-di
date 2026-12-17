import 'package:intl/intl.dart';

/// Formatos en español compartidos por la interfaz y los informes PDF.
///
/// Las fechas necesitan `initializeDateFormatting('es_ES')` antes de usarse
/// (se hace en `main()` y en el `setUpAll` de las pruebas).
abstract final class Fmt {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'es_ES',
    symbol: '€',
    decimalDigits: 2,
  );
  static final NumberFormat _integer = NumberFormat.decimalPattern('es_ES');

  /// 1234.5 → «1.234,50 €»
  static String currency(num value) => _currency.format(value);

  /// 12345 → «12.345»
  static String integer(num value) => _integer.format(value);

  /// 2027-01-31 → «31/01/2027»
  static String date(DateTime value) =>
      DateFormat('dd/MM/yyyy', 'es_ES').format(value);

  /// 2027-01-31 18:30 → «31/01/2027 18:30»
  static String dateTime(DateTime value) =>
      DateFormat('dd/MM/yyyy HH:mm', 'es_ES').format(value);
}
