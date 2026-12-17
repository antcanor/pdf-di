import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'screens/home_screen.dart';

/// Configuración regional única de la aplicación y de los informes.
const appLocale = Locale('es', 'ES');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // DateFormat('...', 'es_ES') lanza LocaleDataException si los datos de
  // fecha en español no se han cargado antes.
  Intl.defaultLocale = 'es_ES';
  await initializeDateFormatting('es_ES');
  runApp(const TiendaApp());
}

class TiendaApp extends StatelessWidget {
  const TiendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Informes · Tienda de informática',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      // Textos de Material (selector de fechas, tooltips...) en español.
      locale: appLocale,
      supportedLocales: const [appLocale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeScreen(),
    );
  }

  /// Material 3 con zonas táctiles de al menos 48 × 48 también en escritorio.
  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorSchemeSeed: Colors.indigo,
    brightness: brightness,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}
