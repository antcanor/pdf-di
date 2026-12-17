import 'package:flutter/material.dart';

/// Pantalla inicial provisional: el módulo de informes se añade en la UT5.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tienda de informática')),
      body: const Center(child: Text('Módulo de informes en construcción')),
    );
  }
}
