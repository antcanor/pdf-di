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

  /// Primera versión de la tabla, tal como aparece en la documentación del
  /// paquete pdf: datos en crudo con TableHelper.fromTextArray.
  pw.Widget _buildTable(pw.Context context) {
    return pw.TableHelper.fromTextArray(
      context: context,
      data: <List<String>>[
        <String>[
          'Código',
          'Producto',
          'Categoría',
          'Stock',
          'Precio',
          'Mín.',
          'Valor',
        ],
        for (final p in products)
          [
            p.code,
            p.name,
            p.category,
            '${p.stock}',
            '${p.unitPrice}',
            '${p.minStock}',
            '${p.stockValue}',
          ],
      ],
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
