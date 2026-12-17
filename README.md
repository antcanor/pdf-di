# Informes PDF · Tienda de informática

Módulo de informes de la UT5 de **Desarrollo de interfaces** (CFGS DAM, 2.º curso): una aplicación
Flutter (Material 3) con dos informes PDF incrustados que se pueden previsualizar, imprimir,
compartir y guardar. Usa los paquetes `pdf`, `printing` e `intl`.

| Informe | Pantalla | Qué muestra |
|---|---|---|
| **Inventario** (actividad 1) | Filtro por categoría y «Solo stock bajo» | Detalle con el valor del stock por fila, filas con stock bajo resaltadas y resumen (productos, unidades, stock bajo y valor total) |
| **Ventas por categoría** (actividad 2) | Periodo con `showDateRangePicker` | Gráfico de barras, grupos por categoría con subtotales y totales con IVA (21 %) |

## Ejecutar

```bash
flutter pub get
flutter run -d linux        # o -d chrome, o un dispositivo Android
```

Con la API REST en lugar de `assets/data/ventas.json` (ampliación):

```bash
flutter run --dart-define=SALES_API_URL=http://localhost:8080/ventas
```

## Pruebas y PDF de entrega

```bash
flutter test                                  # 33 pruebas unitarias y de widgets
flutter test tool/generar_pdfs_test.dart      # regenera los PDF de entregables/
```

## Estructura

```
lib/
  main.dart                         MaterialApp en es_ES, initializeDateFormatting, elección del repositorio
  models/        product.dart, sale.dart (fromJson tolerante)
  data/          product_data.dart (42 productos), sales_repository.dart (abstracto + assets),
                 http_sales_repository.dart (ampliación)
  logic/         inventory_filter.dart, inventory_summary.dart,
                 sales_summary.dart (DatePeriod inclusivo, grupos, IVA en céntimos), axis_scale.dart
  reports/       report_template.dart (plantilla común), inventory_report.dart, sales_report.dart,
                 report_fonts.dart (Roboto incrustada)
  screens/       reports_menu_screen.dart, inventory_report_screen.dart, sales_report_screen.dart
  widgets/       report_viewer.dart (PdfPreview + Imprimir/Compartir/Guardar), status_views.dart
assets/fonts/    Roboto-Regular.ttf, Roboto-Bold.ttf (licencia Apache 2.0)
assets/data/     ventas.json (simula la respuesta de la API)
test/            pruebas de filtros, totales, SalesSummary, fromJson, HTTP y pantallas
tool/            generar_pdfs_test.dart
docs/            memorias en HTML (fuente de los PDF de entregables/)
entregables/     PDF, capturas y memorias de cada actividad
```

## Entregables

- `entregables/actividad1/`: `informe_inventario_sin_filtros.pdf`, `informe_inventario_stock_bajo.pdf`,
  `memoria_actividad1.pdf` y las capturas (etiqueta `ut5-actividad1`).
- `entregables/actividad2/`: `informe_ventas_todas.pdf`, `informe_ventas_enero_2027.pdf`,
  `memoria_actividad2.pdf`, `resultado_flutter_test.txt` y las capturas (etiqueta `ut5-informes`).

> **Nota sobre Flutter 3.50:** `package:flutter/material.dart` está marcado como obsoleto en favor
> de `material_ui`, pero `printing` (PdfPreview) sigue usando `flutter/material.dart`. La app usa la
> misma librería para compartir el tema, `Material` y las traducciones con la vista previa (ver
> `analysis_options.yaml`).
