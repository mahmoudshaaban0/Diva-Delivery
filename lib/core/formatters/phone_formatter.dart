import 'package:limitless_code_template/core/constants/app_regex.dart';

/// Display formatting for Saudi mobile numbers.
abstract final class PhoneFormatter {
  static const countryCode = '+966';

  /// `501234567` → `0501234567`, the local format the API expects.
  static String saudiLocal(String nationalNumber) =>
      nationalNumber.startsWith('0') ? nationalNumber : '0$nationalNumber';

  /// `+966 58 329 4311` / `0583294311` / `966583294311` → `583294311`
  /// (the national number the app stores and validates).
  static String saudiNational(String raw) {
    final digits = raw.replaceAll(AppRegex.nonDigits, '');
    if (digits.startsWith('966')) return digits.substring(3);
    if (digits.startsWith('0')) return digits.substring(1);
    return digits;
  }

  /// `501234567` → `+966 50 123 4567`. Other lengths are returned as
  /// `+966 <number>`.
  static String saudiDisplay(String nationalNumber) {
    final p = nationalNumber;
    if (p.length != 9) return '$countryCode $p';
    return '$countryCode ${p.substring(0, 2)} ${p.substring(2, 5)} '
        '${p.substring(5)}';
  }
}
