import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informes_tienda/data/sales_repository.dart';
import 'package:informes_tienda/models/sale.dart';
import 'package:informes_tienda/screens/reports_menu_screen.dart';
import 'package:informes_tienda/screens/sales_report_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Repositorio de prueba: devuelve el futuro que se le indique.
class _FakeRepository extends SalesRepository {
  _FakeRepository(this.result);

  final Future<List<Sale>> Function() result;
  int calls = 0;

  @override
  Future<List<Sale>> fetchSales() {
    calls++;
    return result();
  }
}

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  testWidgets('el menú da acceso a los dos informes', (tester) async {
    await tester.pumpWidget(
      _app(ReportsMenuScreen(salesRepository: _FakeRepository(() async => []))),
    );
    expect(find.text('Informe de inventario'), findsOneWidget);
    expect(find.text('Informe de ventas por categoría'), findsOneWidget);
  });

  testWidgets('muestra un estado de carga accesible', (tester) async {
    final pending = Completer<List<Sale>>();
    await tester.pumpWidget(
      _app(
        SalesReportScreen(repository: _FakeRepository(() => pending.future)),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Cargando las ventas…'), findsOneWidget);
  });

  testWidgets('muestra el error y permite reintentar', (tester) async {
    final repository = _FakeRepository(
      () async => throw const FormatException('Venta n.º 3: falta «fecha»'),
    );
    await tester.pumpWidget(_app(SalesReportScreen(repository: repository)));
    await tester.pump();

    expect(find.text('No se pudieron cargar las ventas'), findsOneWidget);
    expect(find.textContaining('Venta n.º 3'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Reintentar'));
    await tester.pump();
    expect(repository.calls, 2);
  });

  testWidgets('los botones cumplen el tamaño táctil mínimo', (tester) async {
    await tester.pumpWidget(
      _app(
        SalesReportScreen(
          repository: _FakeRepository(() async => throw Exception('sin red')),
        ),
      ),
    );
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
