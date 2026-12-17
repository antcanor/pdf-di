import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/formatters.dart';
import 'report_fonts.dart';

/// Plantilla común de los informes PDF de la aplicación.
///
/// Fija lo que tienen en común todos los informes: fuentes, márgenes, colores,
/// cabecera (título, subtítulo y fecha de generación, repetida en cada página)
/// y pie con «Página X de Y». Cada informe concreto solo aporta [title],
/// [subtitle] y [buildContent]; [build] es la «plantilla» que los combina.
///
/// También ofrece bloques reutilizables ([summaryBox], [noDataMessage]...)
/// para que los informes tengan el mismo aspecto sin repetir código.
abstract class ReportTemplate {
  ReportTemplate({required this.fonts, DateTime? generatedAt})
    : generatedAt = generatedAt ?? DateTime.now();

  final ReportFonts fonts;
  final DateTime generatedAt;

  // ---------------------------------------------------------------------
  // Lo que aporta cada informe concreto.
  // ---------------------------------------------------------------------

  /// Título del informe (cabecera y metadatos del PDF).
  String get title;

  /// Segunda línea de la cabecera: filtro o periodo del informe.
  String get subtitle;

  /// Cuerpo del informe. MultiPage lo reparte entre las páginas necesarias.
  List<pw.Widget> buildContent(pw.Context context);

  // ---------------------------------------------------------------------
  // Lo que fija la plantilla.
  // ---------------------------------------------------------------------

  static const organization = 'Tienda de informática';
  static const pageMargin = pw.EdgeInsets.fromLTRB(36, 32, 36, 32);
  static const accent = PdfColors.indigo700;
  static const accentLight = PdfColors.indigo50;
  static const muted = PdfColors.grey700;

  /// Genera el documento. No se sobrescribe: es el esqueleto común.
  @nonVirtual
  Future<Uint8List> build(PdfPageFormat format) {
    final doc = pw.Document(
      title: title,
      subject: subtitle,
      author: organization,
      creator: 'informes_tienda (Flutter + pdf)',
      theme: fonts.theme,
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: pageMargin,
        header: _buildHeader,
        footer: _buildFooter,
        build: buildContent,
      ),
    );
    return doc.save();
  }

  pw.Widget _buildHeader(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: accent, width: 1.5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Generado el ${Fmt.dateTime(generatedAt)}',
                style: const pw.TextStyle(fontSize: 9, color: muted),
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          pw.Text(subtitle, style: const pw.TextStyle(fontSize: 10.5)),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    const style = pw.TextStyle(fontSize: 8.5, color: muted);
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('$organization · $title', style: style),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: style,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Bloques reutilizables para los informes concretos.
  // ---------------------------------------------------------------------

  /// Estilo de los títulos de las tablas de detalle.
  @protected
  pw.TextStyle get tableHeaderStyle => pw.TextStyle(
    fontSize: 9,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.white,
  );

  /// Estilo de las celdas de las tablas de detalle.
  @protected
  pw.TextStyle get tableCellStyle => const pw.TextStyle(fontSize: 9);

  /// Bordes de las tablas de detalle: solo líneas horizontales.
  @protected
  pw.TableBorder get tableBorder => const pw.TableBorder(
    horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
    bottom: pw.BorderSide(color: PdfColors.grey600),
  );

  /// Título de sección.
  @protected
  pw.Widget sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 4, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: accent,
      ),
    ),
  );

  /// Cuadro de resumen con pares etiqueta/valor. La última fila puede
  /// resaltarse (p. ej. el total).
  @protected
  pw.Widget summaryBox(
    String heading,
    List<(String, String)> rows, {
    double width = 260,
    bool highlightLast = false,
  }) {
    return pw.Container(
      width: width,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: accentLight,
        border: pw.Border.all(color: accent),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            heading,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          for (var i = 0; i < rows.length; i++)
            _summaryRow(rows[i], highlightLast && i == rows.length - 1),
        ],
      ),
    );
  }

  pw.Widget _summaryRow((String, String) row, bool highlight) {
    final (label, value) = row;
    final size = highlight ? 12.0 : 10.0;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      margin: highlight ? const pw.EdgeInsets.only(top: 3) : null,
      decoration: highlight
          ? const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: accent)),
            )
          : null,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: size,
              fontWeight: highlight ? pw.FontWeight.bold : null,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Aviso que sustituye a una tabla vacía.
  @protected
  pw.Widget noDataMessage(String text) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border.all(color: PdfColors.grey500),
      ),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 12),
      ),
    );
  }
}
