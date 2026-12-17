import 'package:flutter/material.dart';

import 'inventory_report_screen.dart';

/// Pantalla inicial con el acceso a los informes.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tienda de informática')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Informe de inventario'),
              subtitle: const Text('Stock por categoría y productos a reponer'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const InventoryReportScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
