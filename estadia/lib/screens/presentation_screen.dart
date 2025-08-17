// lib/screens/presentation_screen.dart
import 'package:flutter/material.dart';
import 'motor_info_screen.dart';

class PresentationScreen extends StatelessWidget {
  const PresentationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('APEPMMECA')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Text(
                'APLICACIÓN PARA EVALUACIÓN DE LAS PRUEBAS DE MANTENIMIENTO PARA MOTORES ELÉCTRICOS DE CA',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              // Imagen de portada
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/motorCA.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Imagen no disponible'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Datos principales (solo lectura aquí)
              Card(
                child: const ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Nombre del evaluador'),
                  subtitle: Text('Ing. Gabriel Rodríguez López'),
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Nota: Solamente para motores de baja tensión (< 1000 V).',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 12),

              const Text('Desarrollado por:'),
              const SizedBox(height: 4),
              const Text('• Dr. Gabriel Rodríguez López, TSU.'),
              const Text('• Giancarlo Yislain Ramos Gómez, TSU.'),
              const Text('• Guillermo Isaí Salazar Tenorio, TSU.'),
              const SizedBox(height: 20),

              // Botón para continuar
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MotorInfoScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'INICIAR',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
