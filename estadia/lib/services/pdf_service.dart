import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfService {
  Future<pw.Document> generarReporte(String titulo, Map<String, dynamic> resultados) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(titulo,
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Text('Datos del Motor:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                ...resultados.entries.where((e) => e.key.contains('Motor') || e.key.contains('Serie') || e.key.contains('Potencia') || e.key.contains('Clase')).map(
                  (e) => pw.Text('${e.key}: ${e.value}', style: pw.TextStyle(fontSize: 14)),
                ),
                pw.SizedBox(height: 20),
                pw.Text('Resultados de la Prueba:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                ...resultados.entries.where((e) => !(e.key.contains('Motor') || e.key.contains('Serie') || e.key.contains('Potencia') || e.key.contains('Clase'))).map(
                  (e) => pw.Text('${e.key}: ${e.value}', style: pw.TextStyle(fontSize: 14)),
                ),
                pw.Spacer(),
                pw.Text('Generado por App Motores Eléctricos',
                    style: pw.TextStyle(fontSize: 12, color: PdfColors.grey))
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }
}