import 'package:share_plus/share_plus.dart';

/// Shares receipt text via system share sheet (email, WhatsApp, etc.).
class EmailService {
  EmailService._();

  static Future<void> shareReceipt({
    required String subject,
    required String body,
  }) async {
    await Share.share(body, subject: subject);
  }
}
