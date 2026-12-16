import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Future<void> sendOtp(String phone);
  Future<void> verifyOtp({required String phone, required String otp});
}

/// Demo repository used when no MSG91 backend proxy URL is configured.
/// Accepts any valid 10-digit phone and OTP `123456`.
class MockAuthRepository implements AuthRepository {
  @override
  Future<void> sendOtp(String phone) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (phone.length != 10 || int.tryParse(phone) == null) {
      throw const AuthException('Enter a valid 10-digit phone number');
    }
  }

  @override
  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (otp != '123456') {
      throw const AuthException('Invalid OTP. Use 123456 for demo.');
    }
  }
}

/// Production-ready MSG91 repository structure.
///
/// MSG91 credentials (`widgetId`, `tokenAuth`) MUST live on your backend
/// proxy server — never in the Flutter client.
///
/// Backend proxy contract:
///   POST {baseUrl}/sendOtp    body: {"identifier": "+919876543210"}
///   POST {baseUrl}/verifyOtp  body: {"identifier": "+919876543210", "otp": "123456"}
class Msg91AuthRepository implements AuthRepository {
  final String baseUrl;
  final http.Client _client;

  Msg91AuthRepository({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String _formatIdentifier(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('91') ? '+$digits' : '+91$digits';
  }

  @override
  Future<void> sendOtp(String phone) async {
    if (phone.length != 10 || int.tryParse(phone) == null) {
      throw const AuthException('Enter a valid 10-digit phone number');
    }

    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/sendOtp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'identifier': _formatIdentifier(phone)}),
      );

      if (response.statusCode != 200) {
        final body = _tryDecode(response.body);
        throw AuthException(
          body['message']?.toString() ?? 'Failed to send OTP',
        );
      }
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'Unable to reach OTP service. Check your connection.',
      );
    }
  }

  @override
  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/verifyOtp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identifier': _formatIdentifier(phone),
          'otp': otp,
        }),
      );

      if (response.statusCode != 200) {
        final body = _tryDecode(response.body);
        throw AuthException(
          body['message']?.toString() ?? 'Invalid OTP',
        );
      }
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'Unable to verify OTP. Check your connection.',
      );
    }
  }

  Map<String, dynamic> _tryDecode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }
}