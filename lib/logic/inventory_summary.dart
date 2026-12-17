import '../models/product.dart';

/// Recuentos y totales del informe de inventario (Dart puro, sin Flutter).
class InventorySummary {
  const InventorySummary({
    required this.productCount,
    required this.totalUnits,
    required this.lowStockCount,
    required this.totalValue,
  });

  factory InventorySummary.of(Iterable<Product> products) {
    var units = 0;
    var lowStock = 0;
    var value = 0.0;
    var count = 0;
    for (final p in products) {
      count++;
      units += p.stock;
      value += p.stockValue;
      if (p.isLowStock) lowStock++;
    }
    return InventorySummary(
      productCount: count,
      totalUnits: units,
      lowStockCount: lowStock,
      totalValue: value,
    );
  }

  /// Número de productos listados.
  final int productCount;

  /// Suma de unidades en stock.
  final int totalUnits;

  /// Productos por debajo de su stock mínimo.
  final int lowStockCount;

  /// Valor total del inventario: Σ stock × precio.
  final double totalValue;
}
