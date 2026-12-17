import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sale.dart';

/// Origen de las ventas. El informe y la pantalla solo conocen esta
/// abstracción, así que pasar a una API real consiste en dar otra
/// implementación al crear la pantalla.
abstract class SalesRepository {
  const SalesRepository();

  Future<List<Sale>> fetchSales();

  /// Convierte la respuesta JSON de la API en ventas.
  ///
  /// Acepta una lista de ventas o un objeto que la envuelva en `ventas`,
  /// `sales` o `data`. Si un registro no es válido indica cuál.
  static List<Sale> parseSales(String body) {
    final decoded = jsonDecode(body);
    final list = switch (decoded) {
      List<dynamic> l => l,
      {'ventas': final List<dynamic> l} => l,
      {'sales': final List<dynamic> l} => l,
      {'data': final List<dynamic> l} => l,
      _ => throw const FormatException(
        'La respuesta no contiene una lista de ventas',
      ),
    };
    return [for (var i = 0; i < list.length; i++) _parseAt(list[i], i)];
  }

  static Sale _parseAt(Object? item, int index) {
    if (item is! Map<String, dynamic>) {
      throw FormatException('La venta n.º ${index + 1} no es un objeto JSON');
    }
    try {
      return Sale.fromJson(item);
    } on FormatException catch (e) {
      throw FormatException('Venta n.º ${index + 1}: ${e.message}');
    }
  }
}

/// Lee las ventas de `assets/data/ventas.json`, que simula la respuesta de la
/// API mientras el servicio no está disponible.
class AssetSalesRepository extends SalesRepository {
  /// [bundle] permite inyectar otro AssetBundle en las pruebas.
  const AssetSalesRepository({
    this.bundle,
    this.assetPath = 'assets/data/ventas.json',
  });

  final AssetBundle? bundle;
  final String assetPath;

  @override
  Future<List<Sale>> fetchSales() async {
    final body = await (bundle ?? rootBundle).loadString(
      assetPath,
      cache: false,
    );
    return SalesRepository.parseSales(body);
  }
}
