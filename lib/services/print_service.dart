import 'package:printing/printing.dart';

import 'pdf_generator.dart';

/// Receipt printing via system print dialog.
class PrintService {
  PrintService._();

  static Future<void> printReceipt({
    required String title,
    required String customerName,
    required List<String> lines,
    required double total,
    required double paid,
  }) async {
    final doc = PdfGenerator.buildReceipt(
      title: title,
      customerName: customerName,
      lines: lines,
      total: total,
      paid: paid,
    );
    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }
}
