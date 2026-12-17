import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/logic/inventory_summary.dart';
import 'package:informes_tienda/models/product.dart';

void main() {
  test('calcula recuentos, unidades, stock bajo y valor total', () {
    const products = [
      Product(
        code: 'A',
        name: 'a',
        category: 'X',
        stock: 2,
        unitPrice: 10.5,
        minStock: 5,
      ),
      Product(
        code: 'B',
        name: 'b',
        category: 'X',
        stock: 10,
        unitPrice: 3,
        minStock: 5,
      ),
      Product(
        code: 'C',
        name: 'c',
        category: 'Y',
        stock: 0,
        unitPrice: 99,
        minStock: 1,
      ),
    ];
    final summary = InventorySummary.of(products);
    expect(summary.productCount, 3);
    expect(summary.totalUnits, 12);
    expect(summary.lowStockCount, 2);
    expect(summary.totalValue, closeTo(2 * 10.5 + 10 * 3, 1e-9));
  });

  test('sin productos todo vale cero', () {
    final summary = InventorySummary.of(const []);
    expect(summary.productCount, 0);
    expect(summary.totalValue, 0);
  });
}
