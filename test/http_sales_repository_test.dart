import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informes_tienda/data/http_sales_repository.dart';

void main() {
  final endpoint = Uri.parse('https://api.example.test/ventas');

  test('convierte la respuesta 200 de la API en ventas', () async {
    final client = MockClient((request) async {
      expect(request.url, endpoint);
      final body = jsonEncode([
        {
          'fecha': '2027-01-31T18:30:00',
          'cliente': 'Academia Peñalara',
          'producto': 'Monitor',
          'categoria': 'Periféricos',
          'unidades': 2,
          'precioUnitario': 279,
        },
      ]);
      return http.Response.bytes(utf8.encode(body), 200);
    });
    final sales = await HttpSalesRepository(
      endpoint,
      client: client,
    ).fetchSales();
    expect(sales.single.customer, 'Academia Peñalara');
    expect(sales.single.amount, 558);
  });

  test('un código de error se convierte en un mensaje legible', () async {
    final client = MockClient((_) async => http.Response('', 503));
    expect(
      HttpSalesRepository(endpoint, client: client).fetchSales(),
      throwsA(
        isA<SalesApiException>().having(
          (e) => e.message,
          'message',
          contains('503'),
        ),
      ),
    );
  });
}
