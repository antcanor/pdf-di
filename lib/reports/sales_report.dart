import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/axis_scale.dart';
import '../logic/sales_summary.dart';
import '../models/sale.dart';
import '../utils/formatters.dart';
import 'report_template.dart';

/// Informe de ventas agrupado por categoría, construido sobre
/// [ReportTemplate].
///
/// Cuerpo: un grupo por categoría (de mayor a menor importe) con cabecera,
/// detalle y subtotal, y un cuadro final con los totales e IVA.
class SalesReport extends ReportTemplate {
  SalesReport({
    required List<Sale> sales,
    this.period,
    required super.fonts,
    super.generatedAt,
  }) : summary = SalesSummary.of(sales, period: period);

  /// `null` = todas las ventas.
  final DatePeriod? period;
  final SalesSummary summary;

  @override
  String get title => 'Informe de ventas por categoría';

  @override
  String get subtitle {
    final p = period;
    return p == null
        ? 'Periodo: todas las ventas'
        : 'Periodo: del ${Fmt.date(p.start)} al ${Fmt.date(p.end)} '
              '(ambos días incluidos)';
  }

  @override
  List<pw.Widget> buildContent(pw.Context context) => [
    if (summary.isEmpty)
      noDataMessage('No hay ventas en el periodo seleccionado.')
    else ...[
      sectionTitle('Importe por categoría (sin IVA)'),
      _buildChart(),
      pw.SizedBox(height: 14),
      sectionTitle('Detalle por categoría'),
      for (final (index, group) in summary.groups.indexed)
        _keepTogetherIfFits(_buildGroup(context, index + 1, group), group),
    ],
    pw.SizedBox(height: 10),
    pw.Align(alignment: pw.Alignment.centerRight, child: _buildTotals()),
  ];

  static const _numericColumns = {3, 4, 5};

  /// Grupos con este número de líneas o menos caben en una página.
  static const _maxLinesTogether = 25;

  /// Evita que la cabecera de un grupo quede sola al final de una página:
  /// si el grupo cabe en una página se mantiene unido (Inseparable) y
  /// MultiPage lo pasa entero a la siguiente. Si es más largo, se deja que la
  /// tabla se reparta entre páginas (sus títulos se repiten).
  pw.Widget _keepTogetherIfFits(List<pw.Widget> parts, CategoryGroup group) {
    final column = pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: parts,
    );
    return group.lineCount <= _maxLinesTogether
        ? pw.Inseparable(child: column)
        : column;
  }

  List<pw.Widget> _buildGroup(
    pw.Context context,
    int position,
    CategoryGroup group,
  ) {
    return [
      // Cabecera del grupo
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 8),
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: const pw.BoxDecoration(
          color: ReportTemplate.accentLight,
          border: pw.Border(
            left: pw.BorderSide(color: ReportTemplate.accent, width: 4),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '$position. ${group.category}',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              _percentOfTotal(group),
              style: const pw.TextStyle(
                fontSize: 9,
                color: ReportTemplate.muted,
              ),
            ),
          ],
        ),
      ),
      // Detalle
      pw.TableHelper.fromTextArray(
        context: context,
        headers: const [
          'Fecha',
          'Cliente',
          'Producto',
          'Uds.',
          'Precio',
          'Importe',
        ],
        data: [
          for (final s in group.sales)
            [
              Fmt.dateTime(s.date),
              s.customer,
              s.product,
              Fmt.integer(s.units),
              Fmt.currency(s.unitPrice),
              Fmt.currency(s.amount),
            ],
        ],
        headerStyle: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: ReportTemplate.accent,
        ),
        headerDecoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: ReportTemplate.accent),
          ),
        ),
        cellStyle: const pw.TextStyle(fontSize: 8.5),
        oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        border: null,
        columnWidths: const {
          0: pw.FixedColumnWidth(80),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(3),
          3: pw.FixedColumnWidth(30),
          4: pw.FixedColumnWidth(58),
          5: pw.FixedColumnWidth(64),
        },
        headerAlignment: pw.Alignment.centerLeft,
        cellAlignment: pw.Alignment.centerLeft,
        headerAlignments: {
          for (final c in _numericColumns) c: pw.Alignment.centerRight,
        },
        cellAlignments: {
          for (final c in _numericColumns) c: pw.Alignment.centerRight,
        },
      ),
      // Subtotal
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: ReportTemplate.accent, width: 0.8),
          ),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                'Subtotal ${group.category}: ${_lines(group.lineCount)} · '
                '${Fmt.integer(group.units)} unidades',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Text(
              Fmt.currency(group.amount),
              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    ];
  }

  /// Gráfico de barras con el importe de cada categoría, en el mismo orden
  /// que los grupos (de mayor a menor).
  pw.Widget _buildChart() {
    final groups = summary.groups;
    final scale = AxisScale.nice(
      groups.map((g) => g.amount).reduce((a, b) => a > b ? a : b),
    );
    const axisText = pw.TextStyle(fontSize: 8, color: PdfColors.grey800);
    return pw.Container(
      height: 220,
      padding: const pw.EdgeInsets.only(top: 14),
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis.fromStrings(
            [for (final g in groups) g.category],
            marginStart: 36,
            marginEnd: 36,
            ticks: true,
            textStyle: axisText,
          ),
          yAxis: pw.FixedAxis(
            scale.ticks,
            format: (v) => '${Fmt.integer(v)} €',
            divisions: true,
            divisionsColor: PdfColors.grey300,
            divisionsDashed: true,
            textStyle: axisText,
          ),
        ),
        datasets: [
          pw.BarDataSet<pw.PointChartValue>(
            color: ReportTemplate.accent,
            width: groups.length > 6 ? 18 : 34,
            data: [
              for (final (i, g) in groups.indexed)
                pw.PointChartValue(i.toDouble(), g.amount),
            ],
            valuePosition: pw.ValuePosition.top,
            buildValue: (context, value) => pw.Text(
              Fmt.currency(value.y),
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTotals() {
    return summaryBox(
      'Totales${period == null ? '' : ' del periodo'}',
      [
        ('Categorías', Fmt.integer(summary.categoryCount)),
        ('Líneas de venta', Fmt.integer(summary.lineCount)),
        ('Unidades vendidas', Fmt.integer(summary.units)),
        ('Base imponible', Fmt.currency(summary.taxBase)),
        ('IVA (${summary.vatPercent} %)', Fmt.currency(summary.vat)),
        ('Total con IVA', Fmt.currency(summary.total)),
      ],
      width: 280,
      highlightLast: true,
    );
  }

  String _lines(int n) => n == 1 ? '1 línea' : '${Fmt.integer(n)} líneas';

  String _percentOfTotal(CategoryGroup group) {
    final percent = group.amountCents * 100 / summary.taxBaseCents;
    return '${percent.toStringAsFixed(1).replaceAll('.', ',')} % del importe';
  }
}
