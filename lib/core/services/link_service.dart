import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens web pages and email drafts outside the app. Both return false when
/// no app could handle the link.
@lazySingleton
class LinkService {
  /// [url] in the browser, e.g. the privacy policy.
  Future<bool> openWebPage(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  /// A new email draft to [address].
  Future<bool> composeEmail(String address) =>
      launchUrl(Uri(scheme: 'mailto', path: address));
}
