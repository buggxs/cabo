import 'dart:async';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

/// Replaces the camera preview when the QR scanner cannot start. Shows a
/// localized reason and, if the camera permission was denied, how to allow
/// it again. Only iOS gets a button to its settings: iOS never asks again
/// after a denial, and Android has no settings URL that `url_launcher` opens.
class ScannerErrorView extends StatelessWidget {
  const ScannerErrorView({required this.errorCode, super.key});

  static final Uri _iosAppSettingsUri = Uri.parse('app-settings:');

  final MobileScannerErrorCode errorCode;

  bool get _isPermissionDenied =>
      errorCode == MobileScannerErrorCode.permissionDenied;

  bool get _canOpenAppSettings =>
      _isPermissionDenied && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return ColoredBox(
      color: CaboTheme.surfaceContainer,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.no_photography_outlined,
                size: 32,
                color: CaboTheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              _buildText(_message(l10n), CaboTheme.onSurface),
              if (_isPermissionDenied) ...<Widget>[
                const SizedBox(height: 8),
                _buildText(
                  l10n.joinGameScreenCameraPermissionHint,
                  CaboTheme.onSurfaceVariant,
                ),
              ],
              if (_canOpenAppSettings) ...<Widget>[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _openAppSettings,
                  child: Text(l10n.joinGameScreenOpenSettingsButton),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _message(AppLocalizations l10n) {
    return switch (errorCode) {
      MobileScannerErrorCode.permissionDenied =>
        l10n.joinGameScreenCameraPermissionDenied,
      MobileScannerErrorCode.unsupported =>
        l10n.joinGameScreenNoCameraAvailable,
      _ => l10n.joinGameScreenScannerError,
    };
  }

  Widget _buildText(String text, Color color) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: CaboTheme.bodyMediumStyle.copyWith(color: color),
    );
  }

  static void _openAppSettings() {
    unawaited(launchUrl(_iosAppSettingsUri));
  }
}
