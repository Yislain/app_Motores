// lib/main.dart
import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import 'screens/presentation_screen.dart';

void main() {
  // Si mañana agregas inicialización (ej. permisos, servicios locales), ya está listo.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const APEPMMECAApp());
}

class APEPMMECAApp extends StatelessWidget {
  const APEPMMECAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'APEPMMECA',
      debugShowCheckedModeBanner: false,

      // ===== THEME =====
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF607D8B), // Blue Grey
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),

      // ===== NAVEGACIÓN =====
      // Portada inicial
      home: const PresentationScreen(),

      // Generador centralizado de rutas (debes tener AppRoutes.generateRoute implementado)
      onGenerateRoute: AppRoutes.generateRoute,

      // Fallback si se intenta navegar a una ruta no registrada
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const PresentationScreen(),
      ),
    );
  }
}
