import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class EmailService {
  static Future<void> sendOrderEmail({
    required String toEmail,
    required String name,
    required String orderId,
    required int total,
    required String items,
    required String payment,
  }) async {
    try {
      await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': emailjsServiceId,
          'template_id': emailjsTemplateId,
          'user_id': emailjsPublicKey,
          'template_params': {
            'to_email': toEmail,
            'name': name,
            'order_id': orderId,
            'total': total,
            'items': items,
            'payment': payment,
          },
        }),
      );
    } catch (_) {
      // An email failure must never block the order.
    }
  }
}