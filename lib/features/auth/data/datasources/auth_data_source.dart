import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/formatters/phone_formatter.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/auth/data/models/auth_response_model.dart';
import 'package:limitless_code_template/features/auth/data/models/otp_sent_model.dart';
import 'package:limitless_code_template/features/auth/data/models/reset_link_sent_model.dart';

/// Courier authentication API (Odoo JSON-RPC). Endpoints come from
/// `env/<flavor>.json`.
///
/// Every request body is `{"params": {...}}` and every answer is
/// `{"jsonrpc": "2.0", "id": null, "result": {"success": bool, ...}}`, with
/// HTTP 200 even on failure. A refused call has
/// `"result": {"success": false, "error": "<code>"}`.
class AuthDataSource {
  AuthDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  /// [phone] is the national number without the country code (5XXXXXXXX);
  /// the API takes it in local format (`0501234567`).
  Future<OtpSentModel> sendOtp({required String phone}) async {
    final response = await apiConsumer.post(
      Env.sendOtpEndpoint,
      body: {
        'params': {'mobile': PhoneFormatter.saudiLocal(phone)},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw OtpSendFailedException(result['error'] as String?);
    }
    return OtpSentModel.fromJson(result);
  }

  /// `{"params": {"mobile": "0594053811", "code": "1234"}}` →
  /// `{"result": {"success": true, "user_id": 688, "token": "…"}}`, like
  /// [loginWithEmail]. A wrong code is
  /// `{"success": false, "error": "incorrect"}` → [InvalidOtpException].
  Future<AuthResponseModel> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final response = await apiConsumer.post(
      Env.verifyOtpEndpoint,
      body: {
        'params': {'mobile': PhoneFormatter.saudiLocal(phone), 'code': code},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw InvalidOtpException(
        message: result['error'] as String?,
        attemptsLeft: (result['attempts_left'] as num?)?.toInt(),
      );
    }
    final data = AuthResponseModel.fromJson(result);
    if (data.token.isEmpty) {
      throw const FormatException('Verify response has no token.');
    }
    return data;
  }

  /// `{"params": {"email", "password"}}` →
  /// `{"result": {"success": true, "user_id": 688, "token": "…"}}`.
  /// Any refusal (`not_found`, `incorrect`, `AccessDenied`) throws
  /// [InvalidCredentialsException].
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await apiConsumer.post(
      Env.loginEndpoint,
      body: {
        'params': {'email': email, 'password': password},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw InvalidCredentialsException(result['error'] as String?);
    }
    final data = AuthResponseModel.fromJson(result);
    if (data.token.isEmpty) {
      throw const FormatException('Login response has no token.');
    }
    return data;
  }

  /// Emails a link to set a new password: `{"params": {"email"}}` →
  /// `{"result": {"success": true}}`. An unknown email is
  /// `{"success": false, "error": "not_found"}` → [EmailNotFoundException];
  /// other refusals (`validation`, with a `message`) → [BadRequestException].
  Future<ResetLinkSentModel> sendPasswordResetLink({
    required String email,
  }) async {
    final response = await apiConsumer.post(
      Env.forgotPasswordEndpoint,
      body: {
        'params': {'email': email},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] == true) return ResetLinkSentModel.fromJson(result);
    if (result['error'] == 'not_found') {
      throw const EmailNotFoundException();
    }
    throw BadRequestException(
      result['message'] as String? ?? result['error'] as String?,
    );
  }
}
