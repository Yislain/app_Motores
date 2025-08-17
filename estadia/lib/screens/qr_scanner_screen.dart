import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatelessWidget {
  const QRScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear código QR'),
      ),
      body: Stack(
        children: [
          // Componente de escaneo
          MobileScanner(
            controller: MobileScannerController(),
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final String? code = barcode.rawValue;
                if (code != null) {
                  debugPrint('Código escaneado: $code');
                  Navigator.pushNamed(
                    context,
                    '/motor_data',
                    arguments: code,
                  );
                }
              }
            },
          ),
          // Botón de ingreso manual
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/motor_data');
                },
                child: const Text('Ingresar datos manualmente'),
              ),
            ),
          )
        ],
      ),
    );
  }
}
