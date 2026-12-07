import 'package:cabo/components/main_menu/widgets/scanner_error_view.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:cabo/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  final AppLocalizations l10n = AppLocalizationsEn();

  Future<void> pumpErrorView(
    WidgetTester tester,
    MobileScannerErrorCode errorCode,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: ScannerErrorView(errorCode: errorCode)),
      ),
    );
  }

  group('ScannerErrorView', () {
    testWidgets('guides to the iOS settings after a denied camera permission', (
      WidgetTester tester,
    ) async {
      await pumpErrorView(tester, MobileScannerErrorCode.permissionDenied);

      expect(find.text(l10n.joinGameScreenCameraPermissionDenied), findsOne);
      expect(find.text(l10n.joinGameScreenCameraPermissionHint), findsOne);
      expect(find.text(l10n.joinGameScreenOpenSettingsButton), findsOne);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('explains a missing camera without the permission hint', (
      WidgetTester tester,
    ) async {
      await pumpErrorView(tester, MobileScannerErrorCode.unsupported);

      expect(find.text(l10n.joinGameScreenNoCameraAvailable), findsOne);
      expect(find.text(l10n.joinGameScreenCameraPermissionHint), findsNothing);
      expect(find.text(l10n.joinGameScreenOpenSettingsButton), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('offers no settings button on Android', (
      WidgetTester tester,
    ) async {
      await pumpErrorView(tester, MobileScannerErrorCode.permissionDenied);

      expect(find.text(l10n.joinGameScreenCameraPermissionHint), findsOne);
      expect(find.text(l10n.joinGameScreenOpenSettingsButton), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
