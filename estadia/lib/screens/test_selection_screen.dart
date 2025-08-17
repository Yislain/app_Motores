// lib/screens/test_selection_screen.dart
import 'package:flutter/material.dart';

class TestSelectionScreen extends StatelessWidget {
  final String numeroSerie;

  const TestSelectionScreen({super.key, required this.numeroSerie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar prueba'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/electric_test',
                  arguments: numeroSerie,
                );
              },
              child: const Text('Pruebas eléctricas'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/mechanic_test',
                  arguments: numeroSerie,
                );
              },
              child: const Text('Pruebas mecánicas'),
            ),
          ],
        ),
      ),
    );
  }
}
