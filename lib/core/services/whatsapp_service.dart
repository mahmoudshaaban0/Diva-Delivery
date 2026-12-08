import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/formatters/phone_formatter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a WhatsApp chat (the app if installed, else the web page).
@lazySingleton
class WhatsAppService {
  /// [nationalNumber] is a Saudi number without the country code
  /// (`501234567`). Returns false when nothing could open the link.
  Future<bool> chat(String nationalNumber) {
    final code = PhoneFormatter.countryCode.replaceAll('+', '');
    return launchUrl(
      Uri.https(
        'wa.me',
        '/$code${PhoneFormatter.saudiNational(nationalNumber)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }
}
