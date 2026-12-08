import 'package:limitless_code_template/core/constants/app_regex.dart';

/// Display formatting for one-line addresses from the server.
abstract final class AddressFormatter {
  /// Trims each part and drops the empty and `0` ones (unset Odoo fields),
  /// so `0, الشوقية , مكة المكرمة , Saudi Arabia` →
  /// `الشوقية, مكة المكرمة, Saudi Arabia`.
  static String compact(String address) => address
      .split(AppRegex.addressSeparator)
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && part != '0')
      .join(', ');
}
