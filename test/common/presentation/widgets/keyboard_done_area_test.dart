import 'package:cabo/common/presentation/widgets/keyboard_done_area.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const double keyboardHeight = 300;
  const String doneLabel = 'Done';

  Future<void> pumpWithFocusedField(
    WidgetTester tester, {
    double gapAboveField = 0,
  }) async {
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboardHeight * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: KeyboardDoneArea(
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: ListView(
              children: <Widget>[
                SizedBox(height: gapAboveField),
                TextField(
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  controller: TextEditingController(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double screenHeight(WidgetTester tester) =>
      tester.view.physicalSize.height / tester.view.devicePixelRatio;

  bool hasFieldFocus(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  group('KeyboardDoneArea', () {
    testWidgets('closes the iOS keyboard with the done bar above it', (
      WidgetTester tester,
    ) async {
      await pumpWithFocusedField(tester);
      expect(hasFieldFocus(tester), isTrue);

      final Finder doneButton = find.text(doneLabel);
      expect(
        tester.getBottomLeft(doneButton).dy,
        lessThanOrEqualTo(screenHeight(tester) - keyboardHeight),
      );

      await tester.tap(doneButton);
      await tester.pump();
      expect(hasFieldFocus(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('scrolls the focused field above the done bar on iOS', (
      WidgetTester tester,
    ) async {
      final double barTop =
          screenHeight(tester) - keyboardHeight - kMinInteractiveDimension;
      await pumpWithFocusedField(tester, gapAboveField: barTop);

      expect(
        tester.getBottomLeft(find.byType(TextField)).dy,
        lessThanOrEqualTo(barTop),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets(
      'keeps focus, text and scroll position when the iOS keyboard opens',
      (WidgetTester tester) async {
        const double scrollOffset = 200;
        const String text = '42';
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const KeyboardDoneArea(
              child: Scaffold(
                body: CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(child: SizedBox(height: 400)),
                    SliverToBoxAdapter(child: TextField()),
                    SliverToBoxAdapter(child: SizedBox(height: 1000)),
                  ],
                ),
              ),
            ),
          ),
        );
        final Finder listScrollable = find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first;
        tester
            .state<ScrollableState>(listScrollable)
            .position
            .jumpTo(scrollOffset);
        await tester.pump();
        await tester.tap(find.byType(TextField));
        await tester.enterText(find.byType(TextField), text);

        tester.view.viewInsets = FakeViewPadding(
          bottom: keyboardHeight * tester.view.devicePixelRatio,
        );
        await tester.pumpAndSettle();

        expect(
          tester.state<ScrollableState>(listScrollable).position.pixels,
          greaterThanOrEqualTo(scrollOffset),
        );
        final EditableText field = tester.widget<EditableText>(
          find.byType(EditableText),
        );
        expect(field.focusNode.hasFocus, isTrue);
        expect(field.controller.text, text);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('closes the iOS keyboard on a tap outside the field', (
      WidgetTester tester,
    ) async {
      await pumpWithFocusedField(tester);
      expect(hasFieldFocus(tester), isTrue);

      await tester.tapAt(const Offset(200, 200));
      await tester.pump();
      expect(hasFieldFocus(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('leaves the keyboard behaviour on Android unchanged', (
      WidgetTester tester,
    ) async {
      await pumpWithFocusedField(tester);

      expect(find.text(doneLabel), findsNothing);
      await tester.tapAt(const Offset(200, 200));
      await tester.pump();
      expect(hasFieldFocus(tester), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
