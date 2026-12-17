import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/inventory_filter.dart';
import '../logic/inventory_summary.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import 'report_template.dart';

/// Informe PDF del inventario, construido sobre [ReportTemplate].
///
/// La plantilla aporta la cabecera (con el filtro aplicado como subtítulo),
/// el pie «Página X de Y», las fuentes y los márgenes; este informe solo
/// define el título, el subtítulo y el cuerpo: detalle en tabla, leyenda y
/// cuadro de resumen.
///
/// Recibe todos los productos de la fuente de datos y el filtro; el informe
/// solo muestra los que cumplen el filtro.
class InventoryReport extends ReportTemplate {
  InventoryReport({
    required List<Product> source,
    required this.filter,
    required super.fonts,
    super.generatedAt,
  }) : products = filter.apply(source) {
    summary = InventorySummary.of(products);
  }

  final InventoryFilter filter;
  final List<Product> products;
  late final InventorySummary summary;

  @override
  String get title => 'Informe de inventario';

  @override
  String get subtitle => 'Filtro aplicado: ${filter.description}';

  @override
  List<pw.Widget> buildContent(pw.Context context) => [
    if (products.isEmpty)
      noDataMessage('Ningún producto cumple el filtro seleccionado.')
    else
      _buildTable(context),
    if (summary.lowStockCount > 0) _buildLegend(),
    pw.SizedBox(height: 16),
    summaryBox('Resumen', [
      ('Número de productos', Fmt.integer(summary.productCount)),
      ('Unidades totales', Fmt.integer(summary.totalUnits)),
      ('Productos con stock bajo', Fmt.integer(summary.lowStockCount)),
      ('Valor total del inventario', Fmt.currency(summary.totalValue)),
    ]),
  ];

  /// Columnas numéricas: Stock, Mín., Precio y Valor.
  static const _numericColumns = {3, 4, 5, 6};
  static const _lowStockBackground = PdfColor.fromInt(0xFFFDE2E2);
  static const _lowStockText = PdfColor.fromInt(0xFF9B1C1C);

  /// Tabla de detalle.
  ///
  /// Parte de la versión base de la documentación (fromTextArray con los datos
  /// en crudo) y la modifica:
  /// * títulos en `headers` con fondo de color (se siguen repitiendo);
  /// * filas con stock bajo en rojo claro y su stock en negrita, para que se
  ///   distingan también al imprimir en blanco y negro;
  /// * columnas numéricas alineadas a la derecha;
  /// * precio y valor con formato de moneda y unidades con separador de miles.
  pw.Widget _buildTable(pw.Context context) {
    return pw.TableHelper.fromTextArray(
      context: context,
      headers: const [
        'Código',
        'Producto',
        'Categoría',
        'Stock',
        'Mín.',
        'Precio',
        'Valor',
      ],
      data: [
        for (final p in products)
          [
            p.code,
            p.name,
            p.category,
            Fmt.integer(p.stock),
            Fmt.integer(p.minStock),
            Fmt.currency(p.unitPrice),
            Fmt.currency(p.stockValue),
          ],
      ],
      headerStyle: tableHeaderStyle,
      headerDecoration: const pw.BoxDecoration(color: ReportTemplate.accent),
      cellStyle: tableCellStyle,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      border: tableBorder,
      columnWidths: const {
        0: pw.FixedColumnWidth(52),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(1.7),
        3: pw.FixedColumnWidth(36),
        4: pw.FixedColumnWidth(32),
        5: pw.FixedColumnWidth(62),
        6: pw.FixedColumnWidth(70),
      },
      headerAlignment: pw.Alignment.centerLeft,
      cellAlignment: pw.Alignment.centerLeft,
      headerAlignments: {
        for (final c in _numericColumns) c: pw.Alignment.centerRight,
      },
      cellAlignments: {
        for (final c in _numericColumns) c: pw.Alignment.centerRight,
      },
      // rowNum cuenta la fila de títulos: la primera fila de datos es la 1.
      cellDecoration: (column, data, rowNum) => products[rowNum - 1].isLowStock
          ? const pw.BoxDecoration(color: _lowStockBackground)
          : const pw.BoxDecoration(),
      textStyleBuilder: (column, data, rowNum) =>
          column == 3 && products[rowNum - 1].isLowStock
          ? pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _lowStockText,
            )
          : null,
    );
  }

  /// Leyenda del resaltado (solo si hay alguna fila resaltada).
  pw.Widget _buildLegend() {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
        children: [
          pw.Container(
            width: 10,
            height: 10,
            decoration: pw.BoxDecoration(
              color: _lowStockBackground,
              border: pw.Border.all(color: _lowStockText, width: 0.5),
            ),
          ),
          pw.SizedBox(width: 6),
          pw.Text(
            'Fila resaltada y stock en negrita: producto por debajo de su '
            'stock mínimo.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
          ),
        ],
      ),
    );
  }
}
