// lib/screens/motor_info_screen.dart
import 'package:flutter/material.dart';
import 'tests_screen.dart';

/// Modelo que viajará a TestsScreen.
/// (TestsScreen ya lo importa para construir su propio MotorData.)
class MotorInfo {
  final String modelo;        // nombre/modelo
  final String numeroSerie;
  final String inventario;
  final String voltajeV;      // V
  final String corrienteA;    // A
  final String potenciaHP;    // HP
  final String velocidadRpm;  // rpm
  final String marco;         // armazón
  final String aislamiento;

  /// Nuevos campos solicitados
  final String tipoMotor;     // p.ej. "Motor CA – Jaula de ardilla"
  final String montaje;       // p.ej. "Jaula de ardilla"

  MotorInfo({
    required this.modelo,
    required this.numeroSerie,
    required this.inventario,
    required this.voltajeV,
    required this.corrienteA,
    required this.potenciaHP,
    required this.velocidadRpm,
    required this.marco,
    required this.aislamiento,
    required this.tipoMotor,
    required this.montaje,
  });
}

class MotorInfoScreen extends StatefulWidget {
  const MotorInfoScreen({super.key});

  @override
  State<MotorInfoScreen> createState() => _MotorInfoScreenState();
}

class _MotorInfoScreenState extends State<MotorInfoScreen> {
  // Controladores de texto
  final modeloCtrl = TextEditingController();
  final serieCtrl = TextEditingController();
  final inventarioCtrl = TextEditingController();
  final voltajeCtrl = TextEditingController();
  final corrienteCtrl = TextEditingController();
  final potenciaCtrl = TextEditingController();
  final velocidadCtrl = TextEditingController();
  final marcoCtrl = TextEditingController();
  final aislamientoCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // Listas recomendadas
  static const List<String> _tiposMotor = [
    'Motor CA – Jaula de ardilla',
    'Motor CA – Rotor devanado',
    'Motor CC – Excitación independiente',
    'Motor CC – Excitación en derivación',
    'Motor CC – Excitación en serie',
    'Motor síncrono',
    'Motor paso a paso',
  ];

  static const List<String> _montajes = [
    'Jaula de ardilla',
    'Rotor devanado',
    'Imán permanente',
    'Monofásico condensador de arranque',
    'Monofásico con polos sombreados',
  ];

  String _selectedTipo = _tiposMotor.first;
  String _selectedMontaje = _montajes.first;

  @override
  void dispose() {
    modeloCtrl.dispose();
    serieCtrl.dispose();
    inventarioCtrl.dispose();
    voltajeCtrl.dispose();
    corrienteCtrl.dispose();
    potenciaCtrl.dispose();
    velocidadCtrl.dispose();
    marcoCtrl.dispose();
    aislamientoCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  String? _numReq(String? v) {
    if (v == null || v.trim().isEmpty) return 'Campo obligatorio';
    final t = v.replaceAll(',', '.');
    final d = double.tryParse(t);
    if (d == null) return 'Número inválido';
    if (!d.isFinite) return 'Número inválido';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('APEPMMECA')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Imagen de portada (opcional). Asegúrate de tener assets declarados.
                SizedBox(
                  height: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/motor.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Text('(Imagen del motor)'),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  'INFORMACIÓN GENERAL DEL MOTOR',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Dropdown Tipo de Motor
                _card(
                  child: DropdownButtonFormField<String>(
                    value: _selectedTipo,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de motor',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    items: _tiposMotor
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedTipo = v);
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Dropdown Montaje / Introducción
                _card(
                  child: DropdownButtonFormField<String>(
                    value: _selectedMontaje,
                    decoration: const InputDecoration(
                      labelText: 'Configuración / Montaje',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    items: _montajes
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedMontaje = v);
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Campos básicos
                _field('Modelo / Nombre', modeloCtrl, validator: _req),
                _field('Número de serie', serieCtrl, validator: _req),
                _field('Número de inventario', inventarioCtrl, validator: _req),

                _field('Voltaje nominal', voltajeCtrl,
                    suffix: 'V', validator: _numReq),
                _field('Corriente nominal', corrienteCtrl,
                    suffix: 'A', validator: _numReq),
                _field('Potencia nominal', potenciaCtrl,
                    suffix: 'HP', validator: _numReq),
                _field('Velocidad nominal', velocidadCtrl,
                    suffix: 'rpm', validator: _numReq),

                _field('Marco / Armazón', marcoCtrl, validator: _req),
                _field('Clase de aislamiento', aislamientoCtrl, validator: _req),

                const SizedBox(height: 22),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;

                      final info = MotorInfo(
                        modelo: modeloCtrl.text.trim(),
                        numeroSerie: serieCtrl.text.trim(),
                        inventario: inventarioCtrl.text.trim(),
                        voltajeV: voltajeCtrl.text.trim(),
                        corrienteA: corrienteCtrl.text.trim(),
                        potenciaHP: potenciaCtrl.text.trim(),
                        velocidadRpm: velocidadCtrl.text.trim(),
                        marco: marcoCtrl.text.trim(),
                        aislamiento: aislamientoCtrl.text.trim(),
                        tipoMotor: _selectedTipo,
                        montaje: _selectedMontaje,
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TestsScreen(motor: info),
                        ),
                      );
                    },
                    child: const Text(
                      'CONTINUAR',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- UI helpers ----------
  Widget _field(
    String label,
    TextEditingController c, {
    String? suffix,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        validator: validator,
        keyboardType: (suffix == null)
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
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
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: child,
    );
  }
}
