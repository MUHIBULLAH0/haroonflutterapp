import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class EmailOtpResult {
  final bool sentViaEmail;
  final String? previewCode;

  const EmailOtpResult({
    required this.sentViaEmail,
    this.previewCode,
  });
}

/// Sends and verifies numeric OTP codes via EmailJS (no password-reset link).
class EmailOtpService {
  EmailOtpService._();
  static final EmailOtpService instance = EmailOtpService._();

  // Fill in your free EmailJS credentials (https://www.emailjs.com/)
  // to deliver OTP codes directly to the user's email inbox.
  static const String emailJsServiceId = 'service_lhkpxra';
  static const String emailJsTemplateId = 'template_jrh64vy';
  static const String emailJsPublicKey = 'X9xLjb_YKobj9FfAe';
  static const String emailJsPrivateKey = 'K3JS1mzTNjR2zM7Bk9Q7y';

  String? _activeEmail;
  String? _activeOtp;
  DateTime? _expiresAt;

  bool get isConfigured =>
      emailJsServiceId.isNotEmpty &&
      emailJsTemplateId.isNotEmpty &&
      emailJsPublicKey.isNotEmpty;

  String _generateOtp(int length) {
    final random = Random.secure();
    return List.generate(length, (_) => random.nextInt(10)).join();
  }

  Future<EmailOtpResult> sendOtp({
    required String email,
    int length = 4,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final otp = _generateOtp(length);

    final expiresAt = DateTime.now().add(const Duration(minutes: 5));
    _activeEmail = normalizedEmail;
    _activeOtp = otp;
    _expiresAt = expiresAt;

    if (!isConfigured) {
      debugPrint('EmailJS not configured. Test OTP for $normalizedEmail: $otp');
      return EmailOtpResult(sentViaEmail: false, previewCode: otp);
    }

    final formattedTime =
        '${expiresAt.hour.toString().padLeft(2, '0')}:${expiresAt.minute.toString().padLeft(2, '0')}';

    final response = await http.post(
      Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'service_id': emailJsServiceId,
        'template_id': emailJsTemplateId,
        'user_id': emailJsPublicKey,
        if (emailJsPrivateKey.isNotEmpty) 'accessToken': emailJsPrivateKey,
        'template_params': {
          'email': normalizedEmail,
          'passcode': otp,
          'time': formattedTime,
          'to_email': normalizedEmail,
          'otp_code': otp,
          'app_name': 'PureMove Fitness',
        },
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Failed to send OTP email (${response.statusCode}): ${response.body}',
      );
    }

    return const EmailOtpResult(sentViaEmail: true);
  }

  bool verifyOtp({
    required String email,
    required String code,
  }) {
    if (_activeEmail == null || _activeOtp == null || _expiresAt == null) {
      return false;
    }
    if (DateTime.now().isAfter(_expiresAt!)) {
      clear();
      return false;
    }
    final valid =
        _activeEmail == email.trim().toLowerCase() &&
        _activeOtp == code.trim();
    if (valid) {
      clear();
    }
    return valid;
  }

  void clear() {
    _activeEmail = null;
    _activeOtp = null;
    _expiresAt = null;
  }
}
