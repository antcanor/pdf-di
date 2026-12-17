import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/sale.dart';
import 'sales_repository.dart';

/// Lee las ventas de una API REST (ampliación opcional de la actividad 2).
///
/// Espera un `GET` que responda 200 con el mismo JSON que ventas.json. Se
/// activa sin tocar la pantalla ni el informe:
///
///     flutter run --dart-define=SALES_API_URL=http://localhost:8080/ventas
class HttpSalesRepository extends SalesRepository {
  HttpSalesRepository(
    this.endpoint, {
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final Uri endpoint;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<List<Sale>> fetchSales() async {
    final http.Response response;
    try {
      response = await _client
          .get(endpoint, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw SalesApiException('La API de ventas no respondió a tiempo');
    } on http.ClientException catch (e) {
      throw SalesApiException('No se pudo conectar con la API: ${e.message}');
    }
    if (response.statusCode != 200) {
      throw SalesApiException(
        'La API de ventas respondió con el código ${response.statusCode}',
      );
    }
    // bodyBytes + utf8 para no estropear tildes si falta el charset.
    return SalesRepository.parseSales(utf8.decode(response.bodyBytes));
  }
}

/// Error de comunicación con la API, con un mensaje legible para el usuario.
class SalesApiException implements Exception {
  SalesApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
