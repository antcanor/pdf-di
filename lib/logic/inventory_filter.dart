import '../models/product.dart';

/// Filtro del informe de inventario: categoría (o todas) y «Solo stock bajo».
///
/// Es inmutable y comparable para poder usarlo como clave de la vista previa:
/// cuando cambia el filtro, cambia la clave y el PDF se regenera.
class InventoryFilter {
  const InventoryFilter({this.category, this.onlyLowStock = false});

  /// Texto de la opción que no filtra por categoría.
  static const allCategoriesLabel = 'Todas';

  /// `null` significa «Todas».
  final String? category;
  final bool onlyLowStock;

  bool get isEmpty => category == null && !onlyLowStock;

  bool matches(Product product) =>
      (category == null || product.category == category) &&
      (!onlyLowStock || product.isLowStock);

  /// Los dos filtros se combinan (Y lógico).
  List<Product> apply(Iterable<Product> products) =>
      products.where(matches).toList();

  /// Descripción legible que se imprime en el informe.
  String get description =>
      'Categoría: ${category ?? allCategoriesLabel} · '
      'Solo stock bajo: ${onlyLowStock ? 'sí' : 'no'}';

  InventoryFilter copyWith({
    String? Function()? category,
    bool? onlyLowStock,
  }) => InventoryFilter(
    category: category != null ? category() : this.category,
    onlyLowStock: onlyLowStock ?? this.onlyLowStock,
  );

  @override
  bool operator ==(Object other) =>
      other is InventoryFilter &&
      other.category == category &&
      other.onlyLowStock == onlyLowStock;

  @override
  int get hashCode => Object.hash(category, onlyLowStock);
}
