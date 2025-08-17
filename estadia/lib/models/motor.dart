class Motor {
  final String id;
  final String nombre;
  final String serie;
  final double potencia; // HP
  final String tipo;
  final String claseAislamiento;

  Motor({
    required this.id,
    required this.nombre,
    required this.serie,
    required this.potencia,
    required this.tipo,
    required this.claseAislamiento,
  });

  factory Motor.fromMap(Map<String, dynamic> map, String docId) {
    return Motor(
      id: docId,
      nombre: map['nombre'] ?? '',
      serie: map['serie'] ?? '',
      potencia: (map['potencia'] ?? 0).toDouble(),
      tipo: map['tipo'] ?? '',
      claseAislamiento: map['claseAislamiento'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'serie': serie,
      'potencia': potencia,
      'tipo': tipo,
      'claseAislamiento': claseAislamiento,
    };
  }
}