import 'package:flutter/material.dart';

class MotorDataScreen extends StatefulWidget {
  const MotorDataScreen({super.key});

  @override
  State<MotorDataScreen> createState() => _MotorDataScreenState();
}

class _MotorDataScreenState extends State<MotorDataScreen> {
  final TextEditingController _numeroSerieController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final String? qrCode = ModalRoute.of(context)?.settings.arguments as String?;

    // Si el QR tiene un valor, precargarlo en el campo
    if (qrCode != null && _numeroSerieController.text.isEmpty) {
      _numeroSerieController.text = qrCode;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Datos del motor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              qrCode != null ? 'QR capturado: $qrCode' : 'Ingreso manual',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _numeroSerieController,
              decoration: const InputDecoration(
                labelText: 'Número de serie',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final numeroSerie = _numeroSerieController.text.trim();
                  if (numeroSerie.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Por favor ingrese el número de serie')),
                    );
                    return;
                  }

                  Navigator.pushNamed(
                    context,
                    '/test_selection',
                    arguments: numeroSerie,
                  );
                },
                child: const Text('Continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
