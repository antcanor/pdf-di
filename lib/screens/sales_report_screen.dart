import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import '../logic/sales_summary.dart';
import '../models/sale.dart';
import '../reports/report_fonts.dart';
import '../reports/sales_report.dart';
import '../utils/formatters.dart';
import '../widgets/report_viewer.dart';
import '../widgets/status_views.dart';

/// Pantalla del informe de ventas: selector de periodo y vista previa.
///
/// Recibe el [SalesRepository] desde fuera: para usar una API real basta con
/// pasarle otra implementación, sin tocar ni la pantalla ni el informe.
class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key, required this.repository});

  final SalesRepository repository;

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  List<Sale>? _sales;
  Object? _error;
  DatePeriod? _period;
  PdfBuilder? _buildPdf;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _sales = null;
      _error = null;
    });
    try {
      final sales = await widget.repository.fetchSales();
      if (!mounted) return;
      setState(() {
        _sales = sales;
        _buildPdf = _builderFor(sales, _period);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  /// Solo se crea una función nueva al cambiar el periodo: así PdfPreview
  /// regenera el PDF únicamente cuando hace falta.
  PdfBuilder _builderFor(List<Sale> sales, DatePeriod? period) {
    return (format) async {
      final fonts = await ReportFonts.load();
      return SalesReport(
        sales: sales,
        period: period,
        fonts: fonts,
      ).build(format);
    };
  }

  void _setPeriod(DatePeriod? period) {
    final sales = _sales;
    if (sales == null || period == _period) return;
    setState(() {
      _period = period;
      _buildPdf = _builderFor(sales, period);
    });
  }

  Future<void> _pickPeriod() async {
    final sales = _sales;
    if (sales == null || sales.isEmpty) return;
    final dates = sales.map((s) => s.date).toList()..sort();
    final range = await showDateRangePicker(
      context: context,
      locale: const Locale('es', 'ES'),
      firstDate: DateTime(dates.first.year),
      lastDate: DateTime(dates.last.year, 12, 31),
      initialDateRange: _period == null
          ? null
          : DateTimeRange(start: _period!.start, end: _period!.end),
      currentDate: dates.last,
      helpText: 'Periodo',
      saveText: 'Aplicar',
      confirmText: 'Aplicar',
      fieldStartLabelText: 'Desde',
      fieldEndLabelText: 'Hasta',
    );
    if (range != null) _setPeriod(DatePeriod(range.start, range.end));
  }

  String get _fileName {
    final p = _period;
    if (p == null) return 'informe_ventas.pdf';
    String iso(DateTime d) => d.toIso8601String().substring(0, 10);
    return 'informe_ventas_${iso(p.start)}_${iso(p.end)}.pdf';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_error != null) {
      return ErrorView(
        title: 'No se pudieron cargar las ventas',
        error: _error!,
        onRetry: _load,
      );
    }
    final sales = _sales;
    final buildPdf = _buildPdf;
    if (sales == null || buildPdf == null) {
      return const LoadingView(message: 'Cargando las ventas…');
    }

    final summary = SalesSummary.of(sales, period: _period);
    final p = _period;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: _pickPeriod,
                icon: const Icon(Icons.date_range),
                label: Text(p == null ? 'Elegir periodo' : 'Cambiar periodo'),
              ),
              Text(
                p == null
                    ? 'Periodo: todas las ventas'
                    : 'Periodo: ${Fmt.date(p.start)} – ${Fmt.date(p.end)}',
                style: textTheme.titleMedium,
              ),
              if (p != null)
                OutlinedButton.icon(
                  onPressed: () => _setPeriod(null),
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Quitar filtro'),
                ),
            ],
          ),
        ),
        // Se anuncia al lector de pantalla cada vez que cambia el periodo.
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              summary.isEmpty
                  ? 'No hay ventas en el periodo seleccionado.'
                  : 'El informe incluye ${summary.lineCount} ventas de '
                        '${summary.categoryCount} categorías. Total con IVA: '
                        '${Fmt.currency(summary.total)}.',
              style: textTheme.bodyLarge,
            ),
          ),
        ),
        Expanded(
          child: ReportViewer(buildPdf: buildPdf, fileName: _fileName),
        ),
      ],
    );
  }
}
