import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/logic/inventory_filter.dart';
import 'package:informes_tienda/models/product.dart';

const _products = [
  Product(
    code: 'A',
    name: 'a',
    category: 'Portátiles',
    stock: 1,
    unitPrice: 10,
    minStock: 5,
  ),
  Product(
    code: 'B',
    name: 'b',
    category: 'Portátiles',
    stock: 9,
    unitPrice: 10,
    minStock: 5,
  ),
  Product(
    code: 'C',
    name: 'c',
    category: 'Periféricos',
    stock: 2,
    unitPrice: 10,
    minStock: 5,
  ),
  Product(
    code: 'D',
    name: 'd',
    category: 'Periféricos',
    stock: 5,
    unitPrice: 10,
    minStock: 5,
  ),
];

void main() {
  test('sin filtros devuelve todos los productos', () {
    expect(const InventoryFilter().apply(_products), hasLength(4));
  });

  test('filtra por categoría', () {
    final result = const InventoryFilter(category: 'Portátiles')
        .apply(_products);
    expect(result.map((p) => p.code), ['A', 'B']);
  });

  test('«Solo stock bajo» exige estar por debajo del mínimo (no igual)', () {
    final result = const InventoryFilter(onlyLowStock: true).apply(_products);
    expect(result.map((p) => p.code), ['A', 'C']);
  });

  test('los dos filtros se combinan', () {
    final result = const InventoryFilter(
      category: 'Periféricos',
      onlyLowStock: true,
    ).apply(_products);
    expect(result.map((p) => p.code), ['C']);
  });
}
