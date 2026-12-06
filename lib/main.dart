import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/design_background.dart';
import 'package:cabo/components/application/cubit/application_cubit.dart';
import 'package:cabo/components/application/widgets/auth_refresh_listener.dart';
import 'package:cabo/components/main_menu/screens/main_menu_screen.dart';
import 'package:cabo/core/app_navigator/app_navigator.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/domain/application/app_design.dart';
import 'package:cabo/firebase_options.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:cabo/misc/utils/crash_reporting.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:logging/logging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  CrashReporting.register();

  setup();

  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((LogRecord record) {
    if (kDebugMode) {
      print(
        '${record.level.name} - ${record.loggerName} : ${record.time}: ${record.message}',
      );
    }
  });

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final AppNavigator _appNavigator = AppNavigator();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ApplicationCubit>(
      create: (_) => app<ApplicationCubit>(),
      child: BlocBuilder<ApplicationCubit, ApplicationState>(
        buildWhen: (ApplicationState previous, ApplicationState current) =>
            previous.design != current.design,
        builder: (BuildContext context, ApplicationState state) {
          CaboTheme.applyDesign(state.design);
          return MaterialApp(
            key: ValueKey<AppDesign>(state.design),
            title: 'Cabo Board',
            debugShowCheckedModeBanner: false,
            theme: CaboTheme.themeData,
            navigatorKey: app<NavigationService>().navigatorKey,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const <Locale>[
              Locale('de'),
              Locale('en'),
              Locale('es'),
              Locale('fr'),
              Locale('pl'),
            ],
            onGenerateRoute: _appNavigator.generateRoute,
            builder: (BuildContext context, Widget? child) =>
                AuthRefreshListener(
                  child: DesignBackground(
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
            home: const MainMenuScreen(),
          );
        },
      ),
    );
  }
}
