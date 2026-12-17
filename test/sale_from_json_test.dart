import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/data/sales_repository.dart';
import 'package:informes_tienda/models/sale.dart';

void main() {
  group('Sale.fromJson', () {
    test('lee el formato de ventas.json', () {
      final sale = Sale.fromJson({
        'id': 7,
        'fecha': '2027-01-31T18:30:00',
        'cliente': 'Academia Peñalara',
        'producto': 'Monitor LG UltraGear 27" QHD',
        'categoria': 'Periféricos',
        'unidades': 2,
        'precioUnitario': 279.0,
      });
      expect(sale.id, 7);
      expect(sale.date, DateTime(2027, 1, 31, 18, 30));
      expect(sale.category, 'Periféricos');
      expect(sale.amount, 558.0);
    });

    test('admite nombres en inglés, números como texto y fecha española', () {
      final sale = Sale.fromJson({
        'date': '05/01/2027 09:15',
        'customer': ' Talleres Ibáñez S.L. ',
        'product': 'SSD',
        'category': 'Almacenamiento',
        'quantity': '3',
        'price': '1.234,50',
      });
      expect(sale.date, DateTime(2027, 1, 5, 9, 15));
      expect(sale.customer, 'Talleres Ibáñez S.L.');
      expect(sale.units, 3);
      expect(sale.unitPrice, 1234.5);
      expect(sale.amountCents, 370350);
    });

    test('informa del campo que falta o no es válido', () {
      expect(
        () => Sale.fromJson({'fecha': '2027-01-01', 'cliente': 'x'}),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => Sale.fromJson({
          'fecha': 'ayer',
          'cliente': 'x',
          'producto': 'y',
          'categoria': 'z',
          'unidades': 1,
          'precio': 1,
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('fecha'),
          ),
        ),
      );
    });
  });

  group('SalesRepository.parseSales', () {
    test('acepta la lista envuelta en un objeto', () {
      final body = jsonEncode({
        'ventas': [
          {
            'fecha': '2027-01-02',
            'cliente': 'a',
            'producto': 'b',
            'categoria': 'c',
            'unidades': 1,
            'precio': 10,
          },
        ],
      });
      expect(SalesRepository.parseSales(body), hasLength(1));
    });

    test('indica el número de la venta incorrecta', () {
      expect(
        () => SalesRepository.parseSales('[{"fecha": "2027-01-02"}]'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            startsWith('Venta n.º 1'),
          ),
        ),
      );
    });

    test('el archivo assets/data/ventas.json es válido', () {
      final body = File('assets/data/ventas.json').readAsStringSync();
      final sales = SalesRepository.parseSales(body);
      expect(sales.length, greaterThanOrEqualTo(10));
      expect(
        sales.map((s) => s.category).toSet().length,
        greaterThanOrEqualTo(3),
      );
    });
  });
}
