// lib/routes/app_routes.dart
import 'package:flutter/material.dart';

// Pantallas del flujo
import '../screens/presentation_screen.dart';
import '../screens/motor_info_screen.dart' show MotorInfo, MotorInfoScreen;
import '../screens/tests_screen.dart'
    show TestsScreen, MotorData, Prueba1Data, Prueba2Data;
import '../screens/ra_result_screen.dart';
import '../screens/ro_result_screen.dart';

// (Opcionales)
import '../screens/export_screen.dart';
import '../screens/history_screen.dart';

class AppRoutes {
  static const String presentation = '/';
  static const String motorInfo = '/motor_info';
  static const String tests = '/tests';
  static const String raResult = '/ra_result';
  static const String roResult = '/ro_result';
  static const String exportPdf = '/export';
  static const String history = '/history';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case presentation:
        return MaterialPageRoute(builder: (_) => const PresentationScreen());

      case motorInfo:
        return MaterialPageRoute(builder: (_) => const MotorInfoScreen());

      case tests: {
        final args = settings.arguments;
        if (args is! MotorInfo) {
          return _errorRoute(
            'Se esperaba un objeto MotorInfo en arguments para $tests.',
          );
        }
        return MaterialPageRoute(builder: (_) => TestsScreen(motor: args));
      }

      case raResult: {
        final args = settings.arguments;
        if (args is! Map<String, dynamic>) {
          return _errorRoute(
            'Se esperaba Map<String, dynamic> con motor/p1/p2 en $raResult.',
          );
        }
        final motor = args['motor'];
        final p1 = args['p1'];
        final p2 = args['p2'];
        if (motor is! MotorData || p1 is! Prueba1Data || p2 is! Prueba2Data) {
          return _errorRoute(
            'Argumentos inválidos para $raResult (motor: MotorData, p1: Prueba1Data, p2: Prueba2Data).',
          );
        }
        return MaterialPageRoute(
          builder: (_) => RaResultScreen(motor: motor, p1: p1, p2: p2),
        );
      }

      case roResult: {
        final args = settings.arguments;
        if (args is! Map<String, dynamic>) {
          return _errorRoute(
            'Se esperaba Map<String, dynamic> con motor/p2 en $roResult.',
          );
        }
        final motor = args['motor'];
        final p2 = args['p2'];
        if (motor is! MotorData || p2 is! Prueba2Data) {
          return _errorRoute(
            'Argumentos inválidos para $roResult (motor: MotorData, p2: Prueba2Data).',
          );
        }
        return MaterialPageRoute(builder: (_) => RoResultScreen(motor: motor, p2: p2));
      }

      case history:
        return MaterialPageRoute(builder: (_) => const HistoryScreen());

      case exportPdf: {
        final args = settings.arguments;
        if (args is! Map<String, dynamic>) {
          return _errorRoute(
            'Se esperaba Map<String, dynamic> en arguments para $exportPdf.',
          );
        }
        return MaterialPageRoute(builder: (_) => ExportScreen(resultados: args));
      }

      default:
        return _errorRoute('Ruta no encontrada: ${settings.name}');
    }
  }

  static MaterialPageRoute _errorRoute(String msg) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error de navegación')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.red)),
          ),
        ),
      ),
    );
  }
}
