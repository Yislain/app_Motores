// lib/screens/tests_screen.dart
import 'package:flutter/material.dart';
import 'motor_info_screen.dart';
import 'ra_result_screen.dart';

class MotorData {
  final String modelo;
  final String numSerie;
  final String voltajeNom;
  final String potenciaNom;
  final String armazon;
  final String numInventario;
  final String corrienteNom;
  final String velocidadNom;
  final String claseAislamiento;

  // Campos informativos (solo lectura aquí)
  final String tipoMotor;
  final String montaje;

  MotorData({
    required this.modelo,
    required this.numSerie,
    required this.voltajeNom,
    required this.potenciaNom,
    required this.armazon,
    required this.numInventario,
    required this.corrienteNom,
    required this.velocidadNom,
    required this.claseAislamiento,
    required this.tipoMotor,
    required this.montaje,
  });

  factory MotorData.fromMotorInfo(MotorInfo i) => MotorData(
        modelo: i.modelo,
        numSerie: i.numeroSerie,
        voltajeNom: i.voltajeV,
        potenciaNom: i.potenciaHP,
        armazon: i.marco,
        numInventario: i.inventario,
        corrienteNom: i.corrienteA,
        velocidadNom: i.velocidadRpm,
        claseAislamiento: i.aislamiento,
        tipoMotor: i.tipoMotor, // <-- viene de la 1a pantalla
        montaje: i.montaje,     // <-- viene de la 1a pantalla
      );
}

class Prueba1Data {
  final double? t;
  final double? ra15, ra30, ra45, ra1, ra10;
  Prueba1Data({this.t, this.ra15, this.ra30, this.ra45, this.ra1, this.ra10});
}

class Prueba2Data {
  final double? t;
  final double? r12, r23, r31;
  const Prueba2Data({this.t, this.r12, this.r23, this.r31});
}

class TestsScreen extends StatefulWidget {
  final MotorInfo motor;
  const TestsScreen({super.key, required this.motor});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  // Flags de si se realizó cada prueba
  bool raHecha = true, roHecha = true, vmHecha = true;

  // RA
  final tRA = TextEditingController(),
      ra15 = TextEditingController(),
      ra30 = TextEditingController(),
      ra45 = TextEditingController(),
      ra1 = TextEditingController(),
      ra10 = TextEditingController();

  // RO
  final tRO = TextEditingController(),
      r12 = TextEditingController(),
      r23 = TextEditingController(),
      r31 = TextEditingController();

  // VM (captura manual por ahora)
  final vibDE = TextEditingController(), vibNDE = TextEditingController();

  double? _toD(String s) {
    // Acepta "12,34" o "12.34" y elimina símbolos extraños
    final clean =
        s.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.\-]'), '').trim();
    if (clean.isEmpty) return null;
    return double.tryParse(clean);
  }

  @override
  void dispose() {
    for (final c in [
      tRA,
      ra15,
      ra30,
      ra45,
      ra1,
      ra10,
      tRO,
      r12,
      r23,
      r31,
      vibDE,
      vibNDE,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = MotorData.fromMotorInfo(widget.motor);
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('APEPMMECA')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'INFORMACIÓN GENERAL DE LAS PRUEBAS',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              // --------- Resumen SOLO LECTURA (sin duplicar captura) ---------
              _motorReadonlyCard(m),

              const SizedBox(height: 18),

              // ==================== RA ====================
              _title('1) RESISTENCIA DE AISLAMIENTO, RA (IEEE 43-2000)'),
              const Text(
                'Prueba eléctrica que evalúa los aislamientos del devanado.',
              ),
              const SizedBox(height: 8),
              _siNo(
                raHecha,
                onSi: () => setState(() => raHecha = true),
                onNo: () => setState(() => raHecha = false),
              ),
              const SizedBox(height: 8),
              _field('Temperatura de los devanados', tRA, '°C',
                  enabled: raHecha),
              const SizedBox(height: 8),
              const Text(
                'Devanado de armadura vs. carcasa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _field('RA a 15 s', ra15, 'MΩ', enabled: raHecha),
              _field('RA a 30 s', ra30, 'MΩ', enabled: raHecha),
              _field('RA a 45 s', ra45, 'MΩ', enabled: raHecha),
              _field('RA a 1 min', ra1, 'MΩ', enabled: raHecha),
              const Text(
                'Solo aplica para motores ≥ 150 HP',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
              _field('RA a 10 min', ra10, 'MΩ', enabled: raHecha),

              const Divider(height: 32),

              // ==================== RO ====================
              _title('2) RESISTENCIA ÓHMICA, RO (IEEE 112-2000)'),
              const Text(
                'Determina continuidad, abiertos y cortos en devanados.',
              ),
              const SizedBox(height: 8),
              _siNo(
                roHecha,
                onSi: () => setState(() => roHecha = true),
                onNo: () => setState(() => roHecha = false),
              ),
              _field('Temperatura de los devanados', tRO, '°C',
                  enabled: roHecha),
              _field('T1–T2', r12, 'Ω', enabled: roHecha),
              _field('T2–T3', r23, 'Ω', enabled: roHecha),
              _field('T3–T1', r31, 'Ω', enabled: roHecha),

              const Divider(height: 32),

              // ==================== VM ====================
              _title('3) VIBRACIONES MECÁNICAS, VM (ISO 20816-3)'),
              _siNo(
                vmHecha,
                onSi: () => setState(() => vmHecha = true),
                onNo: () => setState(() => vmHecha = false),
              ),
              _field('Vibración lado acoplamiento (DE)', vibDE, 'mm/s (RMS)',
                  enabled: vmHecha),
              _field('Vibración lado opuesto (NDE)', vibNDE, 'mm/s (RMS)',
                  enabled: vmHecha),

              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final p1 = raHecha
                        ? Prueba1Data(
                            t: _toD(tRA.text),
                            ra15: _toD(ra15.text),
                            ra30: _toD(ra30.text),
                            ra45: _toD(ra45.text),
                            ra1: _toD(ra1.text),
                            ra10: ra10.text.trim().isEmpty
                                ? null
                                : _toD(ra10.text),
                          )
                        : Prueba1Data();

                    final p2 = roHecha
                        ? Prueba2Data(
                            t: _toD(tRO.text),
                            r12: _toD(r12.text),
                            r23: _toD(r23.text),
                            r31: _toD(r31.text),
                          )
                        : const Prueba2Data();

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) {
                        return RaResultScreen(motor: m, p1: p1, p2: p2);
                      }),
                    );
                  },
                  child: const Text('CONTINUAR'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Helpers UI ----------
  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          t,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );

  Widget _siNo(bool si, {required VoidCallback onSi, required VoidCallback onNo}) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onSi,
            icon: Icon(
              Icons.check_circle,
              color: si ? Colors.green : theme.colorScheme.onSurfaceVariant,
            ),
            label: Text(
              'Sí',
              style: TextStyle(
                color: si ? Colors.green : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onNo,
            icon: Icon(
              Icons.cancel,
              color: !si ? Colors.red : theme.colorScheme.onSurfaceVariant,
            ),
            label: const Text(
              'No',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController c, String suffix,
      {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: c,
        enabled: enabled,
        textInputAction: TextInputAction.next,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _motorReadonlyCard(MotorData m) {
    // Solo mostramos (NO pedimos) tipo de motor y montaje aquí.
    Widget row(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 14, child: Text(a, style: const TextStyle(fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              Expanded(flex: 22, child: Text(b)),
            ],
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Color(0x14000000),
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const Text(
            'Resumen del motor (solo lectura)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          row('Tipo de motor', m.tipoMotor),
          row('Configuración / Montaje', m.montaje),
          row('Modelo / Nombre', m.modelo),
          row('Número de serie', m.numSerie),
          row('Número de inventario', m.numInventario),
          row('Voltaje nominal (V)', m.voltajeNom),
          row('Corriente nominal (A)', m.corrienteNom),
          row('Potencia nominal (HP)', m.potenciaNom),
          row('Velocidad nominal (rpm)', m.velocidadNom),
          row('Marco / Armazón', m.armazon),
          row('Clase de aislamiento', m.claseAislamiento),
        ],
      ),
    );
  }
}
