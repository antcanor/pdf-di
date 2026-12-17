import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/product.dart';
import '../utils/formatters.dart';
import 'report_fonts.dart';

/// Informe PDF del inventario.
///
/// Estructura: cabecera (repetida en cada página), línea de filtro, detalle
/// en tabla, cuadro de resumen y pie con «Página X de Y».
class InventoryReport {
  InventoryReport({
    required this.products,
    required this.fonts,
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();

  final List<Product> products;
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
          pw.Text('Filtro aplicado: ninguno'),
          pw.SizedBox(height: 10),
          _buildTable(context),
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

  /// Primera versión de la tabla, tal como aparece en la documentación del
  /// paquete pdf: datos en crudo con TableHelper.fromTextArray.
  pw.Widget _buildTable(pw.Context context) {
    return pw.TableHelper.fromTextArray(
      context: context,
      data: <List<String>>[
        <String>['Código', 'Producto', 'Categoría', 'Stock', 'Precio', 'Mín.'],
        for (final p in products)
          [
            p.code,
            p.name,
            p.category,
            '${p.stock}',
            '${p.unitPrice}',
            '${p.minStock}',
          ],
      ],
    );
  }

  pw.Widget _buildSummary() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(border: pw.Border.all()),
      child: pw.Text('Productos: ${products.length}'),
    );
  }
}
