// lib/utils/calculations.dart
import 'dart:math';
import 'constants.dart';

/// ---------- MODELOS DE RESULTADO ----------
class RaResult {
  final double kt;
  final double ra15Corr;
  final double ra30Corr;
  final double ra45Corr;
  final double ra1minCorr;
  final double? ra10minCorr;
  final double? iad; // RA1min / RA30s (motores <150 HP)
  final double? ip;  // RA10min / RA1min (≥150 HP)
  final String dictamen;

  RaResult({
    required this.kt,
    required this.ra15Corr,
    required this.ra30Corr,
    required this.ra45Corr,
    required this.ra1minCorr,
    this.ra10minCorr,
    this.iad,
    this.ip,
    required this.dictamen,
  });

  Map<String, dynamic> toMap() {
    return {
      'RA · Kt (0.5^((40-T)/10))': kt,
      'RA corregida 15s (MΩ)': ra15Corr,
      'RA corregida 30s (MΩ)': ra30Corr,
      'RA corregida 45s (MΩ)': ra45Corr,
      'RA corregida 1 min (MΩ)': ra1minCorr,
      if (ra10minCorr != null) 'RA corregida 10 min (MΩ)': ra10minCorr,
      if (iad != null) 'Índice de Absorción (IAD)': iad,
      if (ip != null) 'Índice de Polarización (IP)': ip,
      'Dictamen RA': dictamen,
    };
  }
}

class RoResult {
  final double kt;
  final double t1t2Corr;
  final double t2t3Corr;
  final double t3t1Corr;
  final double rMax;
  final double rMin;
  final double rango;
  final double promedio;
  final double desbalancePercent;
  final String dictamen;

  RoResult({
    required this.kt,
    required this.t1t2Corr,
    required this.t2t3Corr,
    required this.t3t1Corr,
    required this.rMax,
    required this.rMin,
    required this.rango,
    required this.promedio,
    required this.desbalancePercent,
    required this.dictamen,
  });

  Map<String, dynamic> toMap() {
    return {
      'RO · Kt ((235+75)/(235+T))': kt,
      'RO corregida T1-T2 (Ω)': t1t2Corr,
      'RO corregida T2-T3 (Ω)': t2t3Corr,
      'RO corregida T3-T1 (Ω)': t3t1Corr,
      'RO · Rmáx (Ω)': rMax,
      'RO · Rmín (Ω)': rMin,
      'RO · Rango (Ω)': rango,
      'RO · Promedio (Ω)': promedio,
      'RO · Desbalance (%)': desbalancePercent,
      'Dictamen RO': dictamen,
    };
  }
}

class VmResult {
  final double de;     // mm/s
  final double nde;    // mm/s
  final double vmax;   // mm/s
  final String zona;   // ZONA A/B/C/D ...

  VmResult({
    required this.de,
    required this.nde,
    required this.vmax,
    required this.zona,
  });

  Map<String, dynamic> toMap() {
    return {
      'VM · Vibración DE (mm/s)': de,
      'VM · Vibración NDE (mm/s)': nde,
      'VM · Máxima (mm/s)': vmax,
      'Dictamen VM (ISO 20816-3)': zona,
    };
  }
}

/// ---------- CÁLCULOS ----------
class Calculations {
  /// Kt para RA (IEEE 43): 0.5 ^ ((40 - Tmed) / 10)
  static double ktRA(double tmedC) {
    return pow(0.5, (40.0 - tmedC) / 10.0).toDouble();
  }

  /// Kt para RO (cobre): (235 + 75) / (235 + Tmed)
  /// (≈1.1955 para Tmed=24.3°C como en las capturas)
  static double ktRO(double tmedC) {
    return (235.0 + 75.0) / (235.0 + tmedC);
  }

  /// RA – corrige valores y calcula IAD/IP y dictamen por RA corregida a 1 min
  static RaResult computeRA({
    required double tmedC,
    required double ra15,
    required double ra30,
    required double ra45,
    required double ra1min,
    double? ra10min,
    double? potenciaHP, // opcional: si quieres condicionar IP por ≥150 HP
  }) {
    final kt = ktRA(tmedC);

    final ra15Corr = ra15 * kt;
    final ra30Corr = ra30 * kt;
    final ra45Corr = ra45 * kt;
    final ra1Corr  = ra1min * kt;
    final ra10Corr = (ra10min != null) ? ra10min * kt : null;

    // IAD: RA1min / RA30s   (motores <150 HP)
    final iad = (ra30 > 0) ? (ra1min / ra30) : null;

    // IP: RA10min / RA1min  (motores ≥150 HP)
    final ip = (ra10min != null && ra1min > 0) ? (ra10min / ra1min) : null;

    final dictamen = RaThresholds.classify(ra1Corr);

    return RaResult(
      kt: _round(kt, 9),
      ra15Corr: _round(ra15Corr, 6),
      ra30Corr: _round(ra30Corr, 6),
      ra45Corr: _round(ra45Corr, 6),
      ra1minCorr: _round(ra1Corr, 6),
      ra10minCorr: ra10Corr != null ? _round(ra10Corr, 6) : null,
      iad: iad != null ? _round(iad, 6) : null,
      ip: ip != null ? _round(ip, 6) : null,
      dictamen: 'Aislamiento en estado: $dictamen',
    );
  }

  /// RO – corrige tres resistencias, calcula rango/promedio/%desbalance y dictamen
  static RoResult computeRO({
    required double tmedC,
    required double rT1T2,
    required double rT2T3,
    required double rT3T1,
  }) {
    final kt = ktRO(tmedC);

    final t1t2Corr = rT1T2 * kt;
    final t2t3Corr = rT2T3 * kt;
    final t3t1Corr = rT3T1 * kt;

    final list = [t1t2Corr, t2t3Corr, t3t1Corr]..sort();
    final rMin = list.first;
    final rMax = list.last;
    final rango = rMax - rMin;
    final promedio = (t1t2Corr + t2t3Corr + t3t1Corr) / 3.0;
    final desbalancePercent = promedio > 0 ? (rango / promedio) * 100.0 : 0.0;

    final dictamen = RoThresholds.classify(desbalancePercent);

    return RoResult(
      kt: _round(kt, 9),
      t1t2Corr: _round(t1t2Corr, 9),
      t2t3Corr: _round(t2t3Corr, 9),
      t3t1Corr: _round(t3t1Corr, 9),
      rMax: _round(rMax, 9),
      rMin: _round(rMin, 9),
      rango: _round(rango, 9),
      promedio: _round(promedio, 9),
      desbalancePercent: _round(desbalancePercent, 4),
      dictamen: 'Balance resistivo: $dictamen',
    );
  }

  /// VM – clasifica según ISO 20816-3
  static VmResult computeVM({
    required double deMmS,
    required double ndeMmS,
  }) {
    final vmax = max(deMmS, ndeMmS);
    final zona = VmThresholds.classify(vmax);

    return VmResult(
      de: _round(deMmS, 3),
      nde: _round(ndeMmS, 3),
      vmax: _round(vmax, 3),
      zona: zona,
    );
  }

  /// Utilitario de redondeo
  static double _round(double v, int fractionDigits) {
    final mod = pow(10.0, fractionDigits).toDouble();
    return (v * mod).round() / mod;
  }
}

/// --------- WRAPPERS para compatibilidad con pantallas existentes ---------
/// (Tu ElectricTestScreen llama a estas funciones. Las mantenemos aquí para no romper nada.)

double calcularIAD(double ra30s, double ra1min) {
  if (ra30s <= 0) return 0;
  return ra1min / ra30s;
}

double calcularIP(double ra1min, double ra10min) {
  if (ra1min <= 0) return 0;
  return ra10min / ra1min;
}

double calcularRAc(double ra, double temperaturaC) {
  // Corrige un valor de RA con Kt(IEEE 43)
  final kt = Calculations.ktRA(temperaturaC);
  return ra * kt;
}

String evaluarCondicionRA(double raCorr1min) {
  // Usa las bandas definidas en utils/constants.dart
  final etiqueta = RaThresholds.classify(raCorr1min);
  return 'Aislamiento en estado: $etiqueta';
}
