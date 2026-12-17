import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// Fuentes TrueType embebidas en los informes.
///
/// Las fuentes estándar del PDF (Helvetica...) no garantizan tildes, eñes ni
/// el símbolo €, por eso se incrustan Roboto Regular y Bold.
class ReportFonts {
  const ReportFonts({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;

  static Future<ReportFonts>? _cache;

  /// Carga las fuentes desde los assets una sola vez y reutiliza el resultado.
  static Future<ReportFonts> load() => _cache ??= _loadFromAssets();

  static Future<ReportFonts> _loadFromAssets() async {
    final regular = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
    return ReportFonts(regular: pw.Font.ttf(regular), bold: pw.Font.ttf(bold));
  }

  /// Tema del documento: todos los textos usan Roboto.
  pw.ThemeData get theme => pw.ThemeData.withFont(base: regular, bold: bold);
}
