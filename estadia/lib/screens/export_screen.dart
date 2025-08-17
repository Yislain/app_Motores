import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportScreen extends StatelessWidget {
  final Map<String, dynamic> resultados;

  const ExportScreen({super.key, required this.resultados});

  Future<File> _buildPdfFile() async {
    final pdf = pw.Document();

    // Encabezado profesional
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Resultados de Prueba de Motor',
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  _hoy(),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),

          // Datos en tabla
          _buildResultsTable(),

          pw.SizedBox(height: 16),
          pw.Divider(),

          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Generado por: App Motores Eléctricos',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/reporte_motor_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  String _hoy() {
    final now = DateTime.now();
    final dd = now.day.toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final yyyy = now.year.toString();
    final hh = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy  $hh:$min';
  }

  pw.Widget _buildResultsTable() {
    final entries = resultados.entries.toList();
    return pw.TableHelper.fromTextArray(
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      headerHeight: 28,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
      },
      headers: const ['Parámetro', 'Valor'],
      data: [
        for (final e in entries)
          [
            e.key,
            (e.value is num)
                ? (e.value as num).toStringAsFixed(4)
                : e.value.toString(),
          ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exportar Resultados')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Genera y comparte un PDF profesional con los resultados.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Card(
                elevation: 2,
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (_, i) {
                    final key = resultados.keys.elementAt(i);
                    final val = resultados[key];
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            key,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          val is num ? val.toStringAsFixed(4) : val.toString(),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 16),
                  itemCount: resultados.length,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generar y compartir PDF'),
              onPressed: () async {
                final file = await _buildPdfFile();
                await Share.shareXFiles(
                  [XFile(file.path)],
                  text: 'Resultados de prueba de motor',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
