import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:url_launcher/url_launcher.dart';

/// Single source of the privacy policy link of the app.
class PrivacyPolicy {
  static final Logger _logger = Logger('PrivacyPolicy');

  static final Uri _uri = Uri.parse(
    'https://www.buggxs.com/legal/cabo-privacy',
  );

  /// Opens the privacy policy in the external browser.
  static Future<void> open() async {
    try {
      final bool isOpened = await launchUrl(
        _uri,
        mode: LaunchMode.externalApplication,
      );
      if (!isOpened) {
        _logger.warning('Could not open the privacy policy.');
      }
    } on PlatformException catch (e) {
      _logger.warning('Error opening the privacy policy: $e');
    }
  }
}
