import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/inventory_filter.dart';
import '../logic/inventory_summary.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import 'report_fonts.dart';

/// Informe PDF del inventario.
///
/// Estructura: cabecera (repetida en cada página), línea de filtro, detalle
/// en tabla, cuadro de resumen y pie con «Página X de Y».
///
/// Recibe todos los productos de la fuente de datos y el filtro; el informe
/// solo muestra los que cumplen el filtro.
class InventoryReport {
  InventoryReport({
    required List<Product> source,
    required this.filter,
    required this.fonts,
    DateTime? generatedAt,
  }) : products = filter.apply(source),
       generatedAt = generatedAt ?? DateTime.now() {
    summary = InventorySummary.of(products);
  }

  final InventoryFilter filter;
  final List<Product> products;
  late final InventorySummary summary;
  final ReportFonts fonts;
  final DateTime generatedAt;

  static const title = 'Informe de inventario';

  Future<Uint8List> build(PdfPageFormat format) async {
    final doc = pw.Document(
      title: title,
      author: 'Tienda de informática',
      theme: fonts.theme,
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 32),
        header: _buildHeader,
        footer: _buildFooter,
        build: (context) => [
          _buildFilterLine(),
          pw.SizedBox(height: 10),
          if (products.isEmpty) _buildNoData() else _buildTable(context),
          if (summary.lowStockCount > 0) _buildLegend(),
          pw.SizedBox(height: 16),
          _buildSummary(),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _buildHeader(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('Generado el ${Fmt.dateTime(generatedAt)}'),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Text(
        'Página ${context.pageNumber} de ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9),
      ),
    );
  }

  pw.Widget _buildFilterLine() {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: 'Filtro aplicado: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(text: filter.description),
        ],
      ),
    );
  }

  /// Mensaje en lugar de una tabla vacía.
  pw.Widget _buildNoData() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border.all(color: PdfColors.grey500),
      ),
      child: pw.Text(
        'Ningún producto cumple el filtro seleccionado.',
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 12),
      ),
    );
  }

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
      headerStyle: pw.TextStyle(
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo700),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
        bottom: pw.BorderSide(color: PdfColors.grey600),
      ),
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

  /// Cuadro de resumen con los recuentos y totales del filtro aplicado.
  pw.Widget _buildSummary() {
    final rows = <(String, String)>[
      ('Número de productos', Fmt.integer(summary.productCount)),
      ('Unidades totales', Fmt.integer(summary.totalUnits)),
      ('Productos con stock bajo', Fmt.integer(summary.lowStockCount)),
      ('Valor total del inventario', Fmt.currency(summary.totalValue)),
    ];
    return pw.Container(
      width: 260,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.indigo50,
        border: pw.Border.all(color: PdfColors.indigo700),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Resumen',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          for (final (label, value) in rows)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(label),
                  pw.Text(
                    value,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
