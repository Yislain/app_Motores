// lib/utils/constants.dart
class RaThresholds {
  // Clasificación por RA corregida a 1 min (MΩ)
  static const double malo = 2.0;
  static const double peligroso = 50.0;
  static const double regular = 100.0;
  static const double bueno = 500.0;
  static const double muyBueno = 1000.0;

  static String classify(double ra1minCorr) {
    if (ra1minCorr <= malo) return 'Malo';
    if (ra1minCorr <= peligroso) return 'Peligroso';
    if (ra1minCorr <= regular) return 'Regular';
    if (ra1minCorr <= bueno) return 'Bueno';
    if (ra1minCorr <= muyBueno) return 'Muy bueno';
    return 'Excelente';
  }
}

class VmThresholds {
  // ISO 20816-3, velocidad RMS (mm/s) para motores eléctricos
  static const double zonaA = 1.8;     // Excelente (≤ 1.8)
  static const double zonaBMin = 1.8;  // B: 1.8 – 4.5
  static const double zonaBMax = 4.5;
  static const double zonaCMin = 4.5;  // C: 4.5 – 7.1
  static const double zonaCMax = 7.1;  // D: > 7.1

  static String classify(double vmax) {
    if (vmax <= zonaA) return 'ZONA A · Excelente';
    if (vmax > zonaBMin && vmax <= zonaBMax) return 'ZONA B · Aceptable';
    if (vmax > zonaCMin && vmax <= zonaCMax) return 'ZONA C · Insegura (acción correctiva)';
    return 'ZONA D · Inaceptable (riesgo de daño)';
  }
}

class RoThresholds {
  // Regla práctica para desbalance resistivo trifásico (porcentaje)
  // Ajustable si tu asesor pide otro umbral.
  static const double ok = 5.0;       // ≤ 5% OK
  static const double atencion = 10.0; // 5–10% Atención

  static String classify(double desbalancePercent) {
    if (desbalancePercent <= ok) return 'Equilibrado';
    if (desbalancePercent <= atencion) return 'Atención';
    return 'Fuera de especificación';
  }
}
