import 'package:flutter/material.dart';

import '../data/product_data.dart';
import '../logic/inventory_filter.dart';
import '../logic/inventory_summary.dart';
import '../models/product.dart';
import '../reports/inventory_report.dart';
import '../reports/report_fonts.dart';
import '../widgets/report_viewer.dart';

/// Pantalla del informe de inventario: filtros arriba y vista previa debajo.
class InventoryReportScreen extends StatefulWidget {
  const InventoryReportScreen({super.key, this.products = inventoryProducts});

  /// Fuente de datos del informe.
  final List<Product> products;

  @override
  State<InventoryReportScreen> createState() => _InventoryReportScreenState();
}

class _InventoryReportScreenState extends State<InventoryReportScreen> {
  static const fileName = 'informe_inventario.pdf';

  InventoryFilter _filter = const InventoryFilter();
  late PdfBuilder _buildPdf = _builderFor(_filter);

  /// Cada filtro produce una función distinta; PdfPreview compara la función
  /// recibida con la anterior y, si cambia, vuelve a generar el PDF.
  PdfBuilder _builderFor(InventoryFilter filter) {
    return (format) async {
      final fonts = await ReportFonts.load();
      final report = InventoryReport(
        source: widget.products,
        filter: filter,
        fonts: fonts,
      );
      return report.build(format);
    };
  }

  void _setFilter(InventoryFilter filter) {
    if (filter == _filter) return;
    setState(() {
      _filter = filter;
      _buildPdf = _builderFor(filter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.products.map((p) => p.category).toSet().toList();
    final summary = InventorySummary.of(_filter.apply(widget.products));

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String>(
                    initialValue:
                        _filter.category ?? InventoryFilter.allCategoriesLabel,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: InventoryFilter.allCategoriesLabel,
                        child: Text(InventoryFilter.allCategoriesLabel),
                      ),
                      for (final c in categories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (value) => _setFilter(
                      _filter.copyWith(
                        category: () =>
                            value == InventoryFilter.allCategoriesLabel
                            ? null
                            : value,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 340,
                  child: SwitchListTile(
                    title: const Text('Solo stock bajo'),
                    subtitle: const Text('Por debajo del stock mínimo'),
                    value: _filter.onlyLowStock,
                    onChanged: (value) =>
                        _setFilter(_filter.copyWith(onlyLowStock: value)),
                  ),
                ),
              ],
            ),
          ),
          // liveRegion: el lector de pantalla anuncia el texto cada vez que
          // cambia, es decir, al aplicar un filtro.
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                _resultText(summary),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
          Expanded(
            child: ReportViewer(buildPdf: _buildPdf, fileName: fileName),
          ),
        ],
      ),
    );
  }

  String _resultText(InventorySummary summary) {
    if (summary.productCount == 0) {
      return 'Ningún producto cumple el filtro.';
    }
    final products = summary.productCount == 1
        ? '1 producto'
        : '${summary.productCount} productos';
    return 'El informe muestra $products de ${widget.products.length}, '
        '${summary.lowStockCount} con stock bajo.';
  }
}
