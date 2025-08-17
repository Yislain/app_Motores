// lib/screens/ra_result_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart' as pdf;           // <-- colores PDF aquí
import 'package:pdf/widgets.dart' as pw;        // <-- widgets PDF aquí
import 'tests_screen.dart';
import 'ro_result_screen.dart';

class RaResultScreen extends StatefulWidget {
  final MotorData motor;
  final Prueba1Data p1;
  final Prueba2Data p2;

  const RaResultScreen({
    super.key,
    required this.motor,
    required this.p1,
    required this.p2,
  });

  @override
  State<RaResultScreen> createState() => _RaResultScreenState();
}

class _RaResultScreenState extends State<RaResultScreen> {
  final responsable = TextEditingController();
  final fecha = TextEditingController();

  @override
  void dispose() {
    responsable.dispose();
    fecha.dispose();
    super.dispose();
  }

  // --- Cálculos y utilidades ---
  // Mantengo tu Kt: 0.5 ^ ((40 - t) / 10)
  double? _kt(double? t) {
    if (t == null) return null;
    return math.pow(0.5, (40.0 - t) / 10.0).toDouble();
  }

  String _fmt(num? v, {int d = 6}) {
    if (v == null || v.isNaN || v.isInfinite) return '';
    // FIX: grupos con $1 (no \1)
    final s = v
        .toStringAsFixed(d)
        .replaceFirst(RegExp(r'([.]\d*?)0+$'), r'$1')
        .replaceFirst(RegExp(r'[.]$'), '');
    return s;
  }

  (String, Color) _estado(double ra1Corr) {
    if (ra1Corr <= 2) return ('INACEPTABLE', const Color(0xFFFFCDD2));
    if (ra1Corr < 50) return ('PELIGROSO', const Color(0xFFFFE0B2));
    if (ra1Corr < 100) return ('REGULAR', const Color(0xFFFFF9C4));
    if (ra1Corr < 500) return ('BUENO', const Color(0xFFC8E6C9));
    if (ra1Corr < 1000) return ('MUY BUENO', const Color(0xFFA5D6A7));
    return ('ÓPTIMO', const Color(0xFF81C784));
  }

  // Caja/estilo de tarjeta (Flutter)
  BoxDecoration cardBox() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  // Fila key-value con TextField (Flutter)
  Widget kv(String label, TextEditingController controller, {String? hint}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  // --- UI principal (Flutter) ---
  @override
  Widget build(BuildContext context) {
    final m = widget.motor;
    final p = widget.p1;

    final kt = _kt(p.t);
    final ra1Corr = (p.ra1 != null && kt != null) ? p.ra1! * kt : null;
    final ip = (p.ra10 != null && p.ra1 != null && p.ra1! > 0) ? p.ra10! / p.ra1! : null;

    TableRow buildRow(String t, double? med, double? ktVal) {
      final corr = (med != null && ktVal != null) ? med * ktVal : null;
      return TableRow(
        decoration: const BoxDecoration(color: Colors.white),
        children: [
          const _CellPad(), // separador invisible
          Cell(t),
          Cell(_fmt(med)),
          Cell(_fmt(ktVal)),
          Cell(_fmt(corr, d: 7)),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('APEPMMECA'),
        actions: [
          IconButton(
            tooltip: 'Exportar PDF / Compartir',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _exportPdf(m, p, kt, ra1Corr, ip),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            'RESULTADO PRUEBA DE RESISTENCIA DE AISLAMIENTO (RA)',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('(Std IEEE 43-2000)', textAlign: TextAlign.center),

          const SizedBox(height: 16),
          motorTable(m, cardBox()),

          const SizedBox(height: 16),
          Container(
            decoration: cardBox(),
            child: Table(
              border: TableBorder.all(color: Colors.grey.shade300),
              columnWidths: const {
                0: FlexColumnWidth(0.0001), // separador invisible
                1: FlexColumnWidth(1.2),
                2: FlexColumnWidth(1.4),
                3: FlexColumnWidth(1.4),
                4: FlexColumnWidth(1.6),
              },
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
                  children: [
                    _CellPad(),
                    Cell('Tiempo de prueba', header: true),
                    Cell('RA medida (MΩ)', header: true),
                    Cell('F. corrección (Kt)', header: true),
                    Cell('RA corregida (MΩ)', header: true),
                  ],
                ),
                buildRow('15"', p.ra15, kt),
                buildRow('30"', p.ra30, kt),
                buildRow('45"', p.ra45, kt),
                buildRow('1 min', p.ra1, kt),
                buildRow('10 min', p.ra10, kt),
              ],
            ),
          ),

          if (ip != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Índice de Polarización (PI) = R10 / R1 = ${_fmt(ip, d: 3)}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),

          const SizedBox(height: 16),
          if (ra1Corr != null) resultadoFinal(ra1Corr) else _resultadoNA(),

          const SizedBox(height: 16),
          kv('Responsable de la prueba', responsable, hint: 'Nombre'),
          const SizedBox(height: 8),
          kv('Fecha', fecha, hint: 'DD/MM/AAAA'),

          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RoResultScreen(motor: m, p2: widget.p2),
                  ),
                );
              },
              label: const Text('Ir a Prueba 2 (RO)'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget resultadoFinal(double ra1Corr) {
    final (txt, col) = _estado(ra1Corr);
    return Container(
      decoration: cardBox().copyWith(color: col.withValues(alpha: 0.45)),
      child: Table(
        border: TableBorder.all(color: Colors.black12),
        columnWidths: const {0: FlexColumnWidth(1.8), 1: FlexColumnWidth(2.2)},
        children: [
          const TableRow(
            decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
            children: [Cell('Resultados', header: true), Cell('Detalle', header: true)],
          ),
          TableRow(
            children: [
              const Cell('RA corregida a 1 min:'),
              Cell('${_fmt(ra1Corr, d: 2)} MΩ   •   Estado: $txt', header: true),
            ],
          ),
        ],
      ),
    );
  }

  // Fallback cuando no hay RA corregida disponible
  Widget _resultadoNA() {
    return Container(
      decoration: cardBox(),
      padding: const EdgeInsets.all(12),
      child: const Text(
        'RA corregida a 1 min: N/A (falta dato de R1 o temperatura para Kt)',
        style: TextStyle(fontStyle: FontStyle.italic),
      ),
    );
  }

  // ---------- Exportar PDF / Compartir (PDF Widgets = pw.*) ----------
  Future<void> _exportPdf(
    MotorData m,
    Prueba1Data p,
    double? kt,
    double? ra1Corr,
    double? ip,
  ) async {
    final pdfDoc = pw.Document();

    pw.Widget row(String a, String b, {bool header = false}) => pw.Container(
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            color: header ? pdf.PdfColors.grey200 : pdf.PdfColors.white,
            border: pw.Border.all(color: pdf.PdfColors.grey300),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                flex: 14,
                child: pw.Text(a,
                    style: pw.TextStyle(
                        fontWeight:
                            header ? pw.FontWeight.bold : pw.FontWeight.normal)),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                flex: 22,
                child: pw.Text(b,
                    style: pw.TextStyle(
                        fontWeight:
                            header ? pw.FontWeight.bold : pw.FontWeight.normal)),
              ),
            ],
          ),
        );

    pdfDoc.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(margin: pw.EdgeInsets.all(24)),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'RESULTADO PRUEBA DE RESISTENCIA DE AISLAMIENTO (RA)\n(Std IEEE 43-2000)',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 12),

          // Datos del motor
          row('Campo', 'Valor', header: true),
          row('Tipo de motor CA', m.tipoMotor),
          row('Tipo de montaje', m.montaje),
          row('Nombre/Modelo', m.modelo),
          row('Número de serie', m.numSerie),
          row('Voltaje nominal (V)', m.voltajeNom),
          row('Potencia nominal (HP)', m.potenciaNom),
          row('Armazón', m.armazon),
          row('Inventario', m.numInventario),
          row('Corriente nominal (A)', m.corrienteNom),
          row('Velocidad nominal (rpm)', m.velocidadNom),
          row('Clase de aislamiento', m.claseAislamiento),

          pw.SizedBox(height: 16),
          row('Tiempo de prueba', 'RA medida / Kt / RA corregida', header: true),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: pdf.PdfColors.grey300),
            ),
            child: pw.Column(children: [
              _triple(p.ra15, kt, '15"'),
              _triple(p.ra30, kt, '30"'),
              _triple(p.ra45, kt, '45"'),
              _triple(p.ra1,  kt, '1 min'),
              _triple(p.ra10, kt, '10 min'),
            ]),
          ),

          if (ip != null) pw.SizedBox(height: 8),
          if (ip != null) pw.Text('Índice de Polarización (PI) = R10 / R1 = ${_fmt(ip, d: 3)}'),

          pw.SizedBox(height: 12),
          if (ra1Corr != null)
            row('RA corregida a 1 min',
                '${_fmt(ra1Corr, d: 2)} MΩ   •   Estado: ${_estado(ra1Corr).$1}',
                header: true),

          pw.SizedBox(height: 12),
          pw.Text('Responsable: ${responsable.text}'),
          pw.Text('Fecha: ${fecha.text}'),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdfDoc.save(),
      filename: 'RA_${m.modelo}.pdf',
    );
  }

  pw.Widget _triple(double? med, double? kt, String etiqueta) {
    final corr = (med != null && kt != null) ? med * kt : null;
    return pw.Row(
      children: [
        pw.Expanded(flex: 10, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(etiqueta))),
        pw.Expanded(flex: 16, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(med)))),
        pw.Expanded(flex: 16, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(kt)))),
        pw.Expanded(flex: 18, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(corr, d: 7)))),
      ],
    );
  }
}

// --- Widgets auxiliares (Flutter) ---

class Cell extends StatelessWidget {
  final String text;
  final bool header;
  const Cell(this.text, {super.key, this.header = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: header ? FontWeight.bold : FontWeight.normal,
          fontSize: header ? 13.5 : 13,
        ),
      ),
    );
  }
}

// Celda vacía muy angosta para evitar que el borde toque el borde de la tarjeta
class _CellPad extends StatelessWidget {
  const _CellPad();
  @override
  Widget build(BuildContext context) => const SizedBox(width: 1, height: 1);
}

// Tabla de datos del motor (Flutter)
Widget motorTable(MotorData m, BoxDecoration cardBox) {
  final rows = <MapEntry<String, String>>[
    MapEntry('Tipo de motor CA', m.tipoMotor),
    MapEntry('Tipo de montaje', m.montaje),
    MapEntry('Nombre/Modelo', m.modelo),
    MapEntry('Número de serie', m.numSerie),
    MapEntry('Voltaje nominal (V)', m.voltajeNom),
    MapEntry('Potencia nominal (HP)', m.potenciaNom),
    MapEntry('Armazón', m.armazon),
    MapEntry('Inventario', m.numInventario),
    MapEntry('Corriente nominal (A)', m.corrienteNom),
    MapEntry('Velocidad nominal (rpm)', m.velocidadNom),
    MapEntry('Clase de aislamiento', m.claseAislamiento),
  ];

  return Container(
    decoration: cardBox,
    child: Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      columnWidths: const {0: FlexColumnWidth(1.4), 1: FlexColumnWidth(2.2)},
      children: [
        const TableRow(
          decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
          children: [Cell('Campo', header: true), Cell('Valor', header: true)],
        ),
        for (final e in rows)
          TableRow(
            decoration: const BoxDecoration(color: Colors.white),
            children: [Cell(e.key), Cell(e.value)],
          ),
      ],
    ),
  );
}
