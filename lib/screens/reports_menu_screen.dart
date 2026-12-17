import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import 'inventory_report_screen.dart';
import 'sales_report_screen.dart';

/// Menú de informes de la aplicación.
class ReportsMenuScreen extends StatelessWidget {
  const ReportsMenuScreen({super.key, required this.salesRepository});

  /// Origen de las ventas que se pasa al informe de ventas.
  final SalesRepository salesRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informes · Tienda de informática')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Elige un informe para verlo, imprimirlo o guardarlo en PDF.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          _ReportTile(
            icon: Icons.inventory_2_outlined,
            title: 'Informe de inventario',
            subtitle: 'Stock por categoría, productos a reponer y valor total',
            builder: (_) => const InventoryReportScreen(),
          ),
          _ReportTile(
            icon: Icons.bar_chart,
            title: 'Informe de ventas por categoría',
            subtitle: 'Ventas de un periodo agrupadas, con gráfico e IVA',
            builder: (_) => SalesReportScreen(repository: salesRepository),
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: builder)),
      ),
    );
  }
}
