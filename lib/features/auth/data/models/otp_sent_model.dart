/// Response of "send OTP".
///
/// Reads the JSON-RPC `result` object. `resend_after` (seconds) is optional:
/// the countdown falls back to [defaultResendAfter] when the API omits it.
class OtpSentModel {
  const OtpSentModel({this.resendAfterSeconds = defaultResendAfter});

  OtpSentModel.fromJson(Map<String, dynamic> json)
    : resendAfterSeconds =
          (json['resend_after'] as num?)?.toInt() ?? defaultResendAfter;

  /// Figma shows a 00:45 countdown.
  static const int defaultResendAfter = 45;

  final int resendAfterSeconds;

  Map<String, dynamic> toJson() => {'resend_after': resendAfterSeconds};
}
