import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/logic/axis_scale.dart';
import 'package:informes_tienda/logic/sales_summary.dart';
import 'package:informes_tienda/models/sale.dart';

Sale _sale(
  String category,
  DateTime date, {
  int units = 1,
  double price = 10,
  int? id,
}) => Sale(
  id: id,
  date: date,
  customer: 'Cliente',
  product: 'Producto',
  category: category,
  units: units,
  unitPrice: price,
);

void main() {
  group('Agrupación y orden', () {
    final sales = [
      _sale('Periféricos', DateTime(2027, 1, 10), units: 2, price: 50), // 100
      _sale('Portátiles', DateTime(2027, 1, 12), price: 600), // 600
      _sale('Software', DateTime(2027, 1, 5), units: 3, price: 20), // 60
      _sale('Periféricos', DateTime(2027, 1, 3), units: 5, price: 30), // 150
      _sale('Software', DateTime(2027, 1, 2), units: 1, price: 40), // 40
    ];

    test('agrupa por categoría y ordena de mayor a menor importe', () {
      final summary = SalesSummary.of(sales);
      expect(summary.groups.map((g) => g.category), [
        'Portátiles', // 600 €
        'Periféricos', // 250 €
        'Software', // 100 €
      ]);
      expect(summary.categoryCount, 3);
    });

    test('calcula los subtotales de cada grupo', () {
      final perifericos = SalesSummary.of(sales).groups[1];
      expect(perifericos.lineCount, 2);
      expect(perifericos.units, 7);
      expect(perifericos.amount, 250.0);
    });

    test('ordena el detalle de cada grupo por fecha', () {
      final software = SalesSummary.of(sales).groups.last;
      expect(software.sales.map((s) => s.date.day), [2, 5]);
    });

    test('si dos grupos empatan en importe se ordenan por nombre', () {
      final summary = SalesSummary.of([
        _sale('Zeta', DateTime(2027, 1, 1)),
        _sale('Alfa', DateTime(2027, 1, 1)),
      ]);
      expect(summary.groups.map((g) => g.category), ['Alfa', 'Zeta']);
    });
  });

  group('Base imponible, IVA y total', () {
    test('aplica el 21 % sobre la base y suma el total', () {
      final summary = SalesSummary.of([
        _sale('A', DateTime(2027, 1, 1), units: 2, price: 649.00), // 1298,00
        _sale('B', DateTime(2027, 1, 2), units: 3, price: 11.99), // 35,97
        _sale('B', DateTime(2027, 1, 3), units: 1, price: 0.10), // 0,10
      ]);
      expect(summary.lineCount, 3);
      expect(summary.units, 6);
      expect(summary.taxBaseCents, 133407); // 1.334,07 €
      expect(summary.vatCents, 28015); // 280,1547 → 280,15 €
      expect(summary.totalCents, 161422); // 1.614,22 €
      expect(summary.total, 1614.22);
    });

    test('suma en céntimos sin errores de coma flotante', () {
      // 0,1 + 0,2 en double da 0.30000000000000004
      final summary = SalesSummary.of([
        _sale('A', DateTime(2027, 1, 1), price: 0.1),
        _sale('A', DateTime(2027, 1, 1), price: 0.2),
      ]);
      expect(summary.taxBase, 0.3);
    });

    test('sin ventas todo vale cero', () {
      final summary = SalesSummary.of(const []);
      expect(summary.isEmpty, isTrue);
      expect(summary.totalCents, 0);
    });
  });

  group('Filtro de fechas en el límite', () {
    final sales = [
      _sale('A', DateTime(2026, 12, 31, 23, 59), id: 1), // fuera (antes)
      _sale('A', DateTime(2027, 1, 1), id: 2), // dentro (primer instante)
      _sale('A', DateTime(2027, 1, 31, 18, 30), id: 3), // dentro (último día)
      _sale('A', DateTime(2027, 1, 31, 23, 59, 59), id: 4), // dentro
      _sale('A', DateTime(2027, 2, 1), id: 5), // fuera (día siguiente)
    ];

    test('el periodo incluye el primer y el último día completos', () {
      // showDateRangePicker devuelve el final a las 00:00 del último día.
      final period = DatePeriod(DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      final ids = SalesSummary.filterByPeriod(sales, period).map((s) => s.id);
      expect(ids, [2, 3, 4]);
    });

    test('una venta del último día a las 18:30 entra en el informe', () {
      final period = DatePeriod(DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      expect(period.contains(DateTime(2027, 1, 31, 18, 30)), isTrue);
      expect(period.contains(DateTime(2027, 2, 1)), isFalse);
    });

    test('un periodo de un solo día incluye todo ese día', () {
      final day = DatePeriod(DateTime(2027, 1, 31), DateTime(2027, 1, 31));
      expect(SalesSummary.of(sales, period: day).lineCount, 2);
    });

    test('sin periodo se incluyen todas las ventas', () {
      expect(SalesSummary.of(sales).lineCount, sales.length);
    });

    test('el periodo atraviesa el cambio de hora sin perder el último día', () {
      final period = DatePeriod(DateTime(2027, 3, 1), DateTime(2027, 3, 28));
      expect(period.contains(DateTime(2027, 3, 28, 22)), isTrue);
      expect(period.contains(DateTime(2027, 3, 29)), isFalse);
    });

    test('rechaza un periodo con el final anterior al inicio', () {
      expect(
        () => DatePeriod(DateTime(2027, 2, 1), DateTime(2027, 1, 1)),
        throwsArgumentError,
      );
    });
  });

  group('Escala del eje Y', () {
    test('usa pasos redondos y cubre el valor máximo', () {
      final scale = AxisScale.nice(14352.39);
      expect(scale.step, 2500);
      expect(scale.max, 15000);
      expect(scale.ticks.first, 0);
      expect(scale.ticks.last, 15000);
    });

    test('funciona con valores pequeños y con cero', () {
      expect(AxisScale.nice(87).step, 20);
      expect(AxisScale.nice(87).max, 100);
      expect(AxisScale.nice(0).ticks, [0, 1]);
    });
  });
}
