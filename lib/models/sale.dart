/// Línea de venta tal como la devuelve la API (o el archivo ventas.json).
class Sale {
  const Sale({
    this.id,
    required this.date,
    required this.customer,
    required this.product,
    required this.category,
    required this.units,
    required this.unitPrice,
  });

  /// Crea una venta a partir del JSON de la API.
  ///
  /// Es tolerante con el formato para no depender de un único proveedor:
  /// * admite los nombres de campo en español o en inglés (`fecha`/`date`,
  ///   `precioUnitario`/`precio`/`unitPrice`...);
  /// * los números pueden venir como número o como texto, con coma o punto
  ///   decimal (`"12,50"`);
  /// * la fecha puede ser ISO 8601, `dd/MM/yyyy [HH:mm]` o milisegundos.
  ///
  /// Si falta un campo obligatorio o un valor no es válido lanza una
  /// [FormatException] que explica qué campo falla.
  factory Sale.fromJson(Map<String, dynamic> json) {
    final date = _parseDate(_required(json, _dateKeys), 'fecha');
    final units = _parseNum(_required(json, _unitsKeys), 'unidades');
    final price = _parseNum(_required(json, _priceKeys), 'precio');
    if (units < 0 || units != units.roundToDouble()) {
      throw FormatException('«unidades» debe ser un entero positivo: $units');
    }
    if (price < 0) {
      throw FormatException('«precio» no puede ser negativo: $price');
    }
    final rawId = _optional(json, const ['id']);
    return Sale(
      id: rawId == null ? null : _parseNum(rawId, 'id').toInt(),
      date: date,
      customer: _parseText(_required(json, _customerKeys), 'cliente'),
      product: _parseText(_required(json, _productKeys), 'producto'),
      category: _parseText(_required(json, _categoryKeys), 'categoría'),
      units: units.toInt(),
      unitPrice: price.toDouble(),
    );
  }

  final int? id;
  final DateTime date;
  final String customer;
  final String product;
  final String category;
  final int units;

  /// Precio unitario sin IVA.
  final double unitPrice;

  /// Precio unitario en céntimos, para sumar importes sin errores de redondeo.
  int get unitPriceCents => (unitPrice * 100).round();

  /// Importe de la línea en céntimos (unidades × precio).
  int get amountCents => units * unitPriceCents;

  /// Importe de la línea en euros, sin IVA.
  double get amount => amountCents / 100;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'fecha': date.toIso8601String(),
    'cliente': customer,
    'producto': product,
    'categoria': category,
    'unidades': units,
    'precioUnitario': unitPrice,
  };

  static const _dateKeys = ['fecha', 'date', 'fechaVenta'];
  static const _customerKeys = ['cliente', 'customer', 'client'];
  static const _productKeys = ['producto', 'product', 'articulo'];
  static const _categoryKeys = ['categoria', 'categoría', 'category'];
  static const _unitsKeys = ['unidades', 'cantidad', 'units', 'quantity'];
  static const _priceKeys = [
    'precioUnitario',
    'precio_unitario',
    'precio',
    'unitPrice',
    'price',
  ];

  static Object? _optional(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) return value;
    }
    return null;
  }

  static Object _required(Map<String, dynamic> json, List<String> keys) =>
      _optional(json, keys) ??
      (throw FormatException('Falta el campo «${keys.first}» en $json'));

  static String _parseText(Object value, String field) {
    final text = value.toString().trim();
    if (text.isEmpty) throw FormatException('«$field» está vacío');
    return text;
  }

  static num _parseNum(Object value, String field) {
    if (value is num) return value;
    if (value is String) {
      var text = value.trim().replaceAll('€', '').replaceAll(' ', '');
      // «1.234,50» → «1234.50»; «12,5» → «12.5»
      if (text.contains(',')) {
        text = text.replaceAll('.', '').replaceAll(',', '.');
      }
      final parsed = num.tryParse(text);
      if (parsed != null) return parsed;
    }
    throw FormatException('«$field» no es un número válido: $value');
  }

  static final _spanishDate = RegExp(
    r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
  );

  static DateTime _parseDate(Object value, String field) {
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) {
      final text = value.trim();
      final iso = DateTime.tryParse(text);
      if (iso != null) return iso.isUtc ? iso.toLocal() : iso;
      final m = _spanishDate.firstMatch(text);
      if (m != null) {
        int g(int i) => int.parse(m.group(i) ?? '0');
        return DateTime(g(3), g(2), g(1), g(4), g(5), g(6));
      }
    }
    throw FormatException('«$field» no es una fecha válida: $value');
  }
}
