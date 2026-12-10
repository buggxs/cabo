import 'package:cabo/components/statistics/widgets/points_entry_sheet.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const int playerCount = 6;
  final List<Player> players = <Player>[
    for (int i = 1; i <= playerCount; i++) Player(name: 'Player $i'),
  ];

  Future<void> pumpSheet(WidgetTester tester) async {
    // Too short for all six cards, so the card area has to scroll.
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: PointsEntrySheet(players: players),
          ),
        ),
      ),
    );
  }

  Rect cardRect(WidgetTester tester, String name) {
    return tester.getRect(
      find.ancestor(of: find.text(name), matching: find.byType(InkWell)).first,
    );
  }

  testWidgets('scrolls the active card fully into view on next', (
    WidgetTester tester,
  ) async {
    await pumpSheet(tester);
    final Rect cardArea = tester.getRect(find.byType(GridView).first);
    expect(cardArea.contains(cardRect(tester, 'Player 6').bottomLeft), isFalse);

    for (int i = 1; i < playerCount; i++) {
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
    }

    final Rect activeCard = cardRect(tester, 'Player 6');
    expect(activeCard.top, greaterThanOrEqualTo(cardArea.top));
    expect(activeCard.bottom, lessThanOrEqualTo(cardArea.bottom));
  });
}
