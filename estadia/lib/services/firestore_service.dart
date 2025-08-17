// lib/services/firestore_service.dart
// Versión sin cloud_firestore: stub local (no hace nada remoto).
// Si más adelante quieres Firestore real, usa la Opción B y te doy el servicio real.

import '../models/test_record.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  // Simula un almacenamiento en memoria para pruebas locales
  final List<TestRecord> _cache = [];

  Future<void> saveTestRecord(TestRecord rec) async {
    // Elimina si existe con el mismo id, para no duplicar
    _cache.removeWhere((e) => e.id == rec.id);
    _cache.add(rec);
    // Aquí podrías escribir a un archivo local si quieres persistencia
    // (path_provider + dart:io) pero para "100% funcional" sin backend
    // el cache en memoria es suficiente para no romper el flujo.
  }

  List<TestRecord> getAll() => List.unmodifiable(_cache);
}
