// lib/models/test_record.dart
// Versión sin cloud_firestore. Usa DateTime en lugar de Timestamp.

class TestRecord {
  final String id;
  final String modelo;
  final String numeroSerie;
  final String inventario;

  // Datos resumen de RA/RO (ajústalos a tu necesidad real)
  final double? ra1;      // RA a 1 min
  final double? ktRA;     // Kt usado en RA
  final double? ro12;     // RO T1–T2
  final double? ro23;     // RO T2–T3
  final double? ro31;     // RO T3–T1
  final double? ktRO;     // Kt usado en RO

  final DateTime createdAt;

  TestRecord({
    required this.id,
    required this.modelo,
    required this.numeroSerie,
    required this.inventario,
    required this.ra1,
    required this.ktRA,
    required this.ro12,
    required this.ro23,
    required this.ro31,
    required this.ktRO,
    required this.createdAt,
  });

  factory TestRecord.fromMap(Map<String, dynamic> map) {
    return TestRecord(
      id: map['id'] as String? ?? '',
      modelo: map['modelo'] as String? ?? '',
      numeroSerie: map['numeroSerie'] as String? ?? '',
      inventario: map['inventario'] as String? ?? '',
      ra1: (map['ra1'] as num?)?.toDouble(),
      ktRA: (map['ktRA'] as num?)?.toDouble(),
      ro12: (map['ro12'] as num?)?.toDouble(),
      ro23: (map['ro23'] as num?)?.toDouble(),
      ro31: (map['ro31'] as num?)?.toDouble(),
      ktRO: (map['ktRO'] as num?)?.toDouble(),
      // antes: (map['createdAt'] as Timestamp).toDate()
      // ahora: ISO8601 o epoch -> DateTime
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'modelo': modelo,
      'numeroSerie': numeroSerie,
      'inventario': inventario,
      'ra1': ra1,
      'ktRA': ktRA,
      'ro12': ro12,
      'ro23': ro23,
      'ro31': ro31,
      'ktRO': ktRO,
      // Guardamos ISO8601 legible
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is int) {
      // epoch ms
      return DateTime.fromMillisecondsSinceEpoch(v);
    }
    if (v is String) {
      final d = DateTime.tryParse(v);
      return d ?? DateTime.now();
    }
    // Si por alguna razón llega un DateTime
    if (v is DateTime) return v;
    return DateTime.now();
  }
}
