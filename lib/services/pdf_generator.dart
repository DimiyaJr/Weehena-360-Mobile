import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/formatters.dart';

class PdfGenerator {
  PdfGenerator._();

  static pw.Document buildReceipt({
    required String title,
    required String customerName,
    required List<String> lines,
    required double total,
    required double paid,
  }) {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Weehena Farms', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(title),
            pw.Divider(),
            pw.Text('Customer: $customerName'),
            pw.SizedBox(height: 8),
            ...lines.map((l) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Text(l, style: const pw.TextStyle(fontSize: 10)),
                )),
            pw.Divider(),
            pw.Text('Total: ${AppFormatters.currency(total)}'),
            pw.Text('Paid: ${AppFormatters.currency(paid)}'),
            pw.Text('Balance: ${AppFormatters.currency(total - paid)}'),
          ],
        ),
      ),
    );
    return doc;
  }
}
