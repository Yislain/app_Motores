import 'package:flutter/material.dart';

class MechanicTestScreen extends StatefulWidget {
  final String numeroSerie;

  const MechanicTestScreen({super.key, required this.numeroSerie});

  @override
  State<MechanicTestScreen> createState() => _MechanicTestScreenState();
}

class _MechanicTestScreenState extends State<MechanicTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vibracionController = TextEditingController();
  final TextEditingController _ruidoController = TextEditingController();
  final TextEditingController _temperaturaController = TextEditingController();
  final TextEditingController _rodamientosController = TextEditingController();
  final TextEditingController _observacionesController = TextEditingController();

  void _calcularYMostrarResultados() {
    if (_formKey.currentState!.validate()) {
      double vibracion = double.parse(_vibracionController.text);
      double ruido = double.parse(_ruidoController.text);
      double temperatura = double.parse(_temperaturaController.text);
      String rodamientos = _rodamientosController.text;
      String observaciones = _observacionesController.text;

      String estadoVibracion = _clasificarVibracion(vibracion);
      String estadoRuido = _clasificarRuido(ruido);

      Map<String, dynamic> resultados = {
        'Número de Serie': widget.numeroSerie,
        'Nivel de Vibración (mm/s)': vibracion,
        'Condición Vibración': estadoVibracion,
        'Nivel de Ruido (dB)': ruido,
        'Condición Ruido': estadoRuido,
        'Temperatura (°C)': temperatura,
        'Condición de Rodamientos': rodamientos,
        'Observaciones': observaciones,
      };

      Navigator.pushNamed(
        context,
        '/results',
        arguments: resultados,
      );
    }
  }

  String _clasificarVibracion(double valor) {
    if (valor < 2.8) return 'Excelente';
    if (valor < 4.5) return 'Bueno';
    if (valor < 7.1) return 'Aceptable';
    return 'Deficiente';
  }

  String _clasificarRuido(double valor) {
    if (valor < 70) return 'Normal';
    if (valor < 80) return 'Elevado';
    return 'Crítico';
  }

  Widget _buildField(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Campo obligatorio';
          if (maxLines == 1) {
            final num? val = num.tryParse(value);
            if (val == null || val < 0) return 'Ingrese un número válido';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTextArea(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Campo obligatorio' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba Mecánica')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Número de serie: ${widget.numeroSerie}'),
              const SizedBox(height: 10),
              _buildField('Nivel de Vibración (mm/s)', _vibracionController),
              _buildField('Nivel de Ruido (dB)', _ruidoController),
              _buildField('Temperatura de operación (°C)', _temperaturaController),
              _buildTextArea('Condición de Rodamientos', _rodamientosController),
              _buildTextArea('Observaciones', _observacionesController),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _calcularYMostrarResultados,
                  child: const Text('Calcular Resultados'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
