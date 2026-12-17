// Genera los PDF de entrega con el mismo código de informe que usa la app.
//
//   flutter test tool/generar_pdfs_test.dart
//
// Los archivos se escriben en entregables/. No forma parte de `flutter test`
// (que solo ejecuta la carpeta test/).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/data/product_data.dart';
import 'package:informes_tienda/logic/inventory_filter.dart';
import 'package:informes_tienda/reports/inventory_report.dart';
import 'package:informes_tienda/reports/report_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

ReportFonts _fontsFromFiles() => ReportFonts(
  regular: pw.Font.ttf(
    File('assets/fonts/Roboto-Regular.ttf')
        .readAsBytesSync()
        .buffer
        .asByteData(),
  ),
  bold: pw.Font.ttf(
    File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync().buffer.asByteData(),
  ),
);

Future<void> _write(String path, List<int> bytes) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes);
  // ignore: avoid_print
  print('PDF generado: ${file.path}');
}

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  test('Actividad 1: informe de inventario', () async {
    final fonts = _fontsFromFiles();
    final sinFiltros = InventoryReport(
      source: inventoryProducts,
      filter: const InventoryFilter(),
      fonts: fonts,
    );
    await _write(
      'entregables/actividad1/informe_inventario_sin_filtros.pdf',
      await sinFiltros.build(PdfPageFormat.a4),
    );
    final stockBajo = InventoryReport(
      source: inventoryProducts,
      filter: const InventoryFilter(onlyLowStock: true),
      fonts: fonts,
    );
    await _write(
      'entregables/actividad1/informe_inventario_stock_bajo.pdf',
      await stockBajo.build(PdfPageFormat.a4),
    );
  });
}
