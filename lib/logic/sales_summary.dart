import '../models/sale.dart';

/// Periodo de fechas inclusivo en los dos extremos (por días).
///
/// `showDateRangePicker` devuelve el último día a las 00:00, así que una
/// comparación directa dejaría fuera una venta del 31/01 a las 18:30. Por eso
/// el final se convierte en el inicio del día siguiente y se compara con «<».
class DatePeriod {
  DatePeriod(DateTime start, DateTime end)
    : start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('El final del periodo es anterior al inicio');
    }
  }

  /// Primer día del periodo (a las 00:00).
  final DateTime start;

  /// Último día del periodo (a las 00:00; se incluye el día completo).
  final DateTime end;

  /// Primer instante que ya queda fuera del periodo. Se usa el constructor
  /// por campos (día + 1) en vez de sumar 24 h para no fallar con el cambio
  /// de hora.
  DateTime get endExclusive => DateTime(end.year, end.month, end.day + 1);

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(endExclusive);

  @override
  bool operator ==(Object other) =>
      other is DatePeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Ventas de una categoría con sus subtotales.
class CategoryGroup {
  CategoryGroup(this.category, List<Sale> sales)
    : sales = List.unmodifiable(sales),
      units = sales.fold(0, (sum, s) => sum + s.units),
      amountCents = sales.fold(0, (sum, s) => sum + s.amountCents);

  final String category;

  /// Líneas de detalle ordenadas por fecha.
  final List<Sale> sales;
  final int units;
  final int amountCents;

  int get lineCount => sales.length;
  double get amount => amountCents / 100;
}

/// Cálculos del informe de ventas en Dart puro (sin Flutter ni pdf), para
/// poder probarlos con pruebas unitarias.
///
/// Todos los importes se suman en céntimos (enteros) y solo se convierten a
/// euros al mostrarlos, así la base, el IVA y el total cuadran al céntimo.
class SalesSummary {
  SalesSummary._(this.period, this.groups, this.vatPercent);

  /// Filtra [sales] por [period] (si lo hay), las agrupa por categoría y
  /// ordena los grupos de mayor a menor importe.
  factory SalesSummary.of(
    Iterable<Sale> sales, {
    DatePeriod? period,
    int vatPercent = 21,
  }) {
    final byCategory = <String, List<Sale>>{};
    for (final sale in filterByPeriod(sales, period)) {
      byCategory.putIfAbsent(sale.category, () => []).add(sale);
    }
    final groups = [
      for (final entry in byCategory.entries)
        CategoryGroup(entry.key, entry.value..sort(_byDate)),
    ]..sort(_byAmountDesc);
    return SalesSummary._(period, List.unmodifiable(groups), vatPercent);
  }

  /// `null` significa «todas las ventas».
  final DatePeriod? period;
  final List<CategoryGroup> groups;
  final int vatPercent;

  static List<Sale> filterByPeriod(Iterable<Sale> sales, DatePeriod? period) =>
      period == null
      ? sales.toList()
      : sales.where((s) => period.contains(s.date)).toList();

  bool get isEmpty => groups.isEmpty;
  int get categoryCount => groups.length;
  int get lineCount => groups.fold(0, (sum, g) => sum + g.lineCount);
  int get units => groups.fold(0, (sum, g) => sum + g.units);

  int get taxBaseCents => groups.fold(0, (sum, g) => sum + g.amountCents);
  int get vatCents => (taxBaseCents * vatPercent / 100).round();
  int get totalCents => taxBaseCents + vatCents;

  /// Base imponible (suma de importes sin IVA).
  double get taxBase => taxBaseCents / 100;
  double get vat => vatCents / 100;
  double get total => totalCents / 100;

  static int _byDate(Sale a, Sale b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : (a.id ?? 0).compareTo(b.id ?? 0);
  }

  /// Mayor importe primero; si empatan, por nombre para que el orden sea
  /// estable.
  static int _byAmountDesc(CategoryGroup a, CategoryGroup b) {
    final byAmount = b.amountCents.compareTo(a.amountCents);
    return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
  }
}
