// lib/screens/ro_result_screen.dart
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart' as pdf;           // <-- colores PDF aquí
import 'package:pdf/widgets.dart' as pw;        // <-- widgets PDF aquí
import 'tests_screen.dart';

class RoResultScreen extends StatelessWidget {
  final MotorData motor;
  final Prueba2Data p2;
  const RoResultScreen({super.key, required this.motor, required this.p2});

  String _fmt(num? v, {int d = 9}) {
    if (v == null || v.isNaN || v.isInfinite) return '';
    final s = v
        .toStringAsFixed(d)
        .replaceFirst(RegExp(r'([.]\d*?)0+$'), r'$1')
        .replaceFirst(RegExp(r'[.]$'), '');
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final t = p2.t;
    final r12 = p2.r12, r23 = p2.r23, r31 = p2.r31;

    // Kt = (235 + 75) / (235 + T)
    final kt = (t != null) ? ((235.0 + 75.0) / (235.0 + t)) : null;

    double? rc12, rc23, rc31;
    final corregidas = <double>[];
    if (r12 != null && kt != null) { rc12 = r12 * kt; corregidas.add(rc12); }
    if (r23 != null && kt != null) { rc23 = r23 * kt; corregidas.add(rc23); }
    if (r31 != null && kt != null) { rc31 = r31 * kt; corregidas.add(rc31); }

    double? rMax, rMin, rango, promedio, pct;
    String evaluacion = '—';
    Color evalColor = Colors.grey.shade200;

    if (corregidas.isNotEmpty) {
      rMax = corregidas.reduce((a, b) => a > b ? a : b);
      rMin = corregidas.reduce((a, b) => a < b ? a : b);
      rango = rMax - rMin;
      promedio = corregidas.reduce((a, b) => a + b) / corregidas.length;
      pct = (promedio > 0) ? (rango / promedio) * 100.0 : null;

      if (pct != null) {
        if (pct <= 1) { evaluacion = 'Ideal / excelente'; evalColor = const Color(0xFFC8E6C9); }
        else if (pct <= 2) { evaluacion = 'Aceptable';     evalColor = const Color(0xFFFFF9C4); }
        else { evaluacion = 'Límite superior antes de sospecha (investigar)'; evalColor = const Color(0xFFFFCDD2); }
      }
    }

    TableRow buildRow(String name, double? med) {
      final corr = (med != null && kt != null) ? med * kt : null;
      return TableRow(children: [Cell(name), Cell(_fmt(med)), Cell(_fmt(kt)), Cell(_fmt(corr))]);
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('APEPMMECA'),
        actions: [
          IconButton(
            tooltip: 'Exportar PDF / Compartir',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _exportPdf(motor, kt, r12, r23, r31, corregidas, evaluacion),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            'RESULTADO PRUEBA DE RESISTENCIA ÓHMICA (RO)',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('(Std IEEE 112-2000)', textAlign: TextAlign.center),

          const SizedBox(height: 16),
          motorTable(motor),

          const SizedBox(height: 16),
          Container(
            decoration: cardBox(),
            child: Table(
              border: TableBorder.all(color: Colors.grey.shade300),
              columnWidths: const {
                0: FlexColumnWidth(1.2),
                1: FlexColumnWidth(1.4),
                2: FlexColumnWidth(1.6),
                3: FlexColumnWidth(1.6),
              },
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
                  children: [
                    Cell('Medición', header: true),
                    Cell('RO medida (Ω)', header: true),
                    Cell('F. corrección (Kt)', header: true),
                    Cell('RO corregida (Ω)', header: true),
                  ],
                ),
                buildRow('T1–T2', r12),
                buildRow('T2–T3', r23),
                buildRow('T3–T1', r31),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Container(
            decoration: cardBox(),
            child: Table(
              border: TableBorder.all(color: Colors.grey.shade300),
              columnWidths: const {0: FlexColumnWidth(2.0), 1: FlexColumnWidth(2.0)},
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
                  children: [Cell('Resultados', header: true), Cell('Detalle', header: true)],
                ),
                TableRow(children: [const Cell('Kt (según fórmula)'), Cell('Kt = ${_fmt(kt)}')]),
                TableRow(children: [const Cell('Resistencia mayor (RM)'), Cell(corregidas.isEmpty ? '' : '${_fmt(corregidas.reduce((a,b)=>a>b?a:b))} Ω')]),
                TableRow(children: [const Cell('Resistencia menor (Rm)'), Cell(corregidas.isEmpty ? '' : '${_fmt(corregidas.reduce((a,b)=>a<b?a:b))} Ω')]),
                TableRow(children: [const Cell('Rango (RM − Rm)'), Cell((corregidas.length < 2) ? '' : '${_fmt(corregidas.reduce((a,b)=>a>b?a:b) - corregidas.reduce((a,b)=>a<b?a:b))} Ω')]),
                TableRow(children: [const Cell('Promedio'), Cell(corregidas.isEmpty ? '' : '${_fmt(corregidas.reduce((a,b)=>a+b) / corregidas.length)} Ω')]),
                TableRow(children: [
                  const Cell('Desviación máxima (%)'),
                  Cell((corregidas.length < 2)
                      ? ''
                      : () {
                          final rMaxLocal = corregidas.reduce((a, b) => a > b ? a : b);
                          final rMinLocal = corregidas.reduce((a, b) => a < b ? a : b);
                          final promedioLocal = corregidas.reduce((a, b) => a + b) / corregidas.length;
                          final p = promedioLocal > 0 ? (rMaxLocal - rMinLocal) / promedioLocal * 100.0 : null;
                          return '${_fmt(p)} %';
                        }()),
                ]),
                TableRow(
                  decoration: BoxDecoration(color: corregidas.isEmpty ? Colors.grey.shade200 : evalColor),
                  children: [const Cell('Evaluación (según criterios)'), Cell(evaluacion, header: true)],
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ---------- Exportar PDF / Compartir (PDF Widgets = pw.*) ----------
  Future<void> _exportPdf(
    MotorData m,
    double? kt,
    double? r12,
    double? r23,
    double? r31,
    List<double> corregidas,
    String evaluacion,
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
              pw.Expanded(flex: 14, child: pw.Text(a, style: pw.TextStyle(
                fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
              ))),
              pw.SizedBox(width: 8),
              pw.Expanded(flex: 22, child: pw.Text(b, style: pw.TextStyle(
                fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
              ))),
            ],
          ),
        );

    pw.Widget tri(String name, double? med) {
      final corr = (med != null && kt != null) ? med * kt : null;
      return pw.Row(children: [
        pw.Expanded(flex: 12, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(name))),
        pw.Expanded(flex: 16, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(med)))),
        pw.Expanded(flex: 18, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(kt)))),
        pw.Expanded(flex: 18, child: pw.Container(padding: const pw.EdgeInsets.all(6), child: pw.Text(_fmt(corr)))),
      ]);
    }

    pdfDoc.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(margin: pw.EdgeInsets.all(24)),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'RESULTADO PRUEBA DE RESISTENCIA ÓHMICA (RO)\n(Std IEEE 112-2000)',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 12),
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
          row('Medición', 'RO medida / Kt / RO corregida', header: true),
          tri('T1–T2', r12),
          tri('T2–T3', r23),
          tri('T3–T1', r31),

          pw.SizedBox(height: 12),
          row('Kt (según fórmula)', 'Kt = ${_fmt(kt)}'),
          if (corregidas.isNotEmpty) row('Resistencia mayor (RM)', _fmt(corregidas.reduce((a, b) => a > b ? a : b))),
          if (corregidas.isNotEmpty) row('Resistencia menor (Rm)', _fmt(corregidas.reduce((a, b) => a < b ? a : b))),
          if (corregidas.length >= 2)
            row('Rango (RM − Rm)', _fmt(corregidas.reduce((a, b) => a > b ? a : b) - corregidas.reduce((a, b) => a < b ? a : b))),
          if (corregidas.isNotEmpty) row('Promedio', _fmt(corregidas.reduce((a, b) => a + b) / corregidas.length)),
          row('Evaluación', evaluacion, header: true),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdfDoc.save(),
      filename: 'RO_${m.modelo}.pdf',
    );
  }
}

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

Widget motorTable(MotorData m) {
  // Incluye los mismos campos que en RA para consistencia
  final entries = <MapEntry<String, String>>[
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
  final half = (entries.length / 2).ceil();

  Widget t(List<MapEntry<String, String>> data) => Container(
        decoration: cardBox(),
        child: Table(
          border: TableBorder.all(color: Colors.grey.shade300),
          columnWidths: const {
            0: FlexColumnWidth(1.4),
            1: FlexColumnWidth(1.6),
          },
          children: [
            const TableRow(
              decoration: BoxDecoration(color: Color(0xFFEFF3F6)),
              children: [
                Cell('Dato', header: true),
                Cell('Valor', header: true),
              ],
            ),
            ...List.generate(data.length, (i) {
              final e = data[i];
              final zebra = i.isOdd ? Colors.grey.shade50 : Colors.white;
              return TableRow(
                decoration: BoxDecoration(color: zebra),
                children: [Cell(e.key), Cell(e.value)],
              );
            }),
          ],
        ),
      );

  return LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth < 600) {
        return Column(
          children: [
            t(entries.sublist(0, half)),
            const SizedBox(height: 12),
            t(entries.sublist(half)),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: t(entries.sublist(0, half))),
          const SizedBox(width: 16),
          Expanded(child: t(entries.sublist(half))),
        ],
      );
    },
  );
}

BoxDecoration cardBox() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
      boxShadow: const [
        BoxShadow(blurRadius: 8, color: Color(0x14000000), offset: Offset(0, 3)),
      ],
    );
