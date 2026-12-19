import 'package:bloc_test/bloc_test.dart';
import 'package:cabo/components/main_menu/cubit/main_menu_cubit.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:cabo/domain/game/game_service.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:cabo/domain/round/round.dart';
import 'package:cabo/domain/rule_set/data/rule_set.dart';
import 'package:cabo/misc/utils/dialogs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'main_menu_cubit_test.mocks.dart';

@GenerateNiceMocks(<MockSpec<Object>>[
  MockSpec<GameService>(),
  MockSpec<NavigationService>(),
  MockSpec<StatisticsDialogService>(),
])
void main() {
  late MockGameService gameService;
  late MockNavigationService navigationService;
  late MockStatisticsDialogService dialogService;

  Player playerWithPoints(String name, int points) => Player(
    name: name,
    rounds: <Round>[
      Round(
        round: 1,
        points: points,
        hasPenaltyPoints: false,
        hasClosedRound: false,
        isWonRound: false,
      ),
    ],
  );

  final Game runningGame = Game(
    players: <Player>[playerWithPoints('Mia', 12), playerWithPoints('Ben', 30)],
    ruleSet: const RuleSet(),
  );
  final Game finishedGame = Game(
    players: <Player>[playerWithPoints('Mia', 12), playerWithPoints('Ben', 30)],
    ruleSet: const RuleSet(),
    finishedAt: '2026-12-19 20:00:00',
  );

  setUp(() {
    gameService = MockGameService();
    navigationService = MockNavigationService();
    dialogService = MockStatisticsDialogService();
    app
      ..registerSingleton<GameService>(gameService)
      ..registerSingleton<NavigationService>(navigationService)
      ..registerSingleton<StatisticsDialogService>(dialogService);
  });

  tearDown(() => app.reset());

  group('MainMenuCubit.loadRunningGame', () {
    blocTest<MainMenuCubit, MainMenuState>(
      'exposes the last played game while it is unfinished',
      setUp: () => when(
        gameService.getLastPlayedGame(),
      ).thenAnswer((_) async => runningGame),
      build: MainMenuCubit.new,
      act: (MainMenuCubit cubit) => cubit.loadRunningGame(),
      expect: () => <MainMenuState>[MainMenu(runningGame: runningGame)],
    );

    blocTest<MainMenuCubit, MainMenuState>(
      'hides a last played game that is already finished',
      setUp: () => when(
        gameService.getLastPlayedGame(),
      ).thenAnswer((_) async => finishedGame),
      build: MainMenuCubit.new,
      act: (MainMenuCubit cubit) => cubit.loadRunningGame(),
      expect: () => <MainMenuState>[const MainMenu()],
    );
  });

  blocTest<MainMenuCubit, MainMenuState>(
    'continueRunningGame opens the running game without asking first',
    build: MainMenuCubit.new,
    seed: () => MainMenu(runningGame: runningGame),
    act: (MainMenuCubit cubit) => cubit.continueRunningGame(),
    verify: (_) {
      verify(
        navigationService.pushToStatsScreen(
          players: runningGame.players,
          game: runningGame,
        ),
      ).called(1);
      verifyNever(dialogService.loadNotFinishedGame());
    },
  );

  blocTest<MainMenuCubit, MainMenuState>(
    'onWillPop from the player selection shows the running game again',
    setUp: () => when(
      gameService.getLastPlayedGame(),
    ).thenAnswer((_) async => runningGame),
    build: MainMenuCubit.new,
    seed: () => const ChoosePlayers(),
    act: (MainMenuCubit cubit) => cubit.onWillPop(),
    expect: () => <MainMenuState>[MainMenu(runningGame: runningGame)],
  );
}
