/// Producto del almacén de la tienda de informática.
class Product {
  const Product({
    required this.code,
    required this.name,
    required this.category,
    required this.stock,
    required this.unitPrice,
    required this.minStock,
  });

  final String code;
  final String name;
  final String category;

  /// Unidades disponibles en el almacén.
  final int stock;

  /// Precio unitario en euros (sin IVA).
  final double unitPrice;

  /// Por debajo de esta cantidad hay que reponer.
  final int minStock;

  /// Valor calculado del stock: unidades × precio unitario.
  double get stockValue => stock * unitPrice;

  /// El producto está «por debajo de su stock mínimo».
  bool get isLowStock => stock < minStock;
}
