import 'dart:async';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_template/base/bloc/app_bloc/app_bloc.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_theme.dart';
import 'package:flutter_bloc_template/base/theme/theme_controller.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/base/helper/log.dart';
import 'package:flutter_bloc_template/config/environment.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/domain/entity/config/load_app_config_entity.dart';
import 'package:flutter_bloc_template/domain/use_case/config/load_app_config_use_case.dart';
import 'package:flutter_bloc_template/navigation/router.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'base/bloc/app_bloc/app_event.dart';
import 'base/shared_view/foundation_state.dart';
import 'base/utils/http_utils.dart';
import 'config/app_config.dart';
import 'navigation/app_router_observer.dart';
import 'resource/generated/l10n.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_bloc_template/base/locale/locale_controller.dart';

/// Entrypoint aplikasi. Wajib ada agar `flutter run` bisa menemukan `main`.
Future<void> main() async {
  await initApp(
    env:
        AppEnvironment.dev, // <-- GANTI sesuai class di config/environment.dart
    enableLog: true,
  );
}

Future<void> initApp({
  AsyncCallback beforeRun = _defaultBeforeRun,
  required AppEnvironment env,
  required bool enableLog,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!kIsWeb) {
    await GoogleSignIn.instance.initialize(
      serverClientId:
          '913362423877-bc452p96hila06hcsqsdu1b59amjn60s.apps.googleusercontent.com',
    );
  }

  CoreLog.enableLog = enableLog;
  HttpOverrides.global = MyHttpOverrides();
  SL.registerLazySingleton<EnvironmentConfigurable>(() => env);

  await beforeRun.call();
  await ThemeController.instance.load();
  await LocaleController.instance.load();
  await LocalAuthService.instance.load();
  await EnrollmentService.instance.load();

  CoreLog.i('Starting app with environment: ${env.getBaseUrl()}');

  final loadAppConfig = SL.get<LoadAppConfigUseCase>().invoke(null);

  CoreLog.i('Load App config: $loadAppConfig');

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(
            value: SL.get<AppBloc>()..add(AppStartedEvent(loadAppConfig))),
      ],
      child: _MyApp(config: loadAppConfig),
    ),
  );
}

Future<void> _defaultBeforeRun() async {
  // Default logic (if any) before app runs
  await AppConfig.instance().init();
}

class _MyApp extends StatefulWidget {
  const _MyApp({required this.config});

  final LoadAppConfigEntity config;

  @override
  State<_MyApp> createState() => _MyAppState();
}

class _MyAppState extends FoundationState<_MyApp, AppBloc>
    with WidgetsBindingObserver {
  late final appRouter = SL.get<AppRouter>();
  late final _routerDelegate = appRouter.delegate(
    navigatorObservers: () => [AppRouterObserver()],
    deepLinkBuilder: (deepLink) => _handleDeepLinkBuilder(deepLink),
  );
  late final _routeParser = appRouter.defaultRouteParser();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ThemeController.instance.addListener(_onThemeChanged);
    LocaleController.instance.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    ThemeController.instance.removeListener(_onThemeChanged);
    LocaleController.instance.removeListener(_onThemeChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    ThemeController.instance.onPlatformBrightnessChanged();
  }

  void _onThemeChanged() {
    if (!mounted) return;
    setState(() {});
    // Colors are read from AppColors.current at build time, so every widget
    // has to rebuild once the palette changes.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  bool get shouldUseApplicationWidget => true;

  @override
  Widget buildPage(BuildContext context) {
    return MaterialApp.router(
      title: SL.get<EnvironmentConfigurable>().getBrandName(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeController.instance.themeMode,
      locale: LocaleController.instance.locale,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: [
        S.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routeInformationParser: _routeParser,
      routerDelegate: _routerDelegate,
    );
  }

  FutureOr<DeepLink> _handleDeepLinkBuilder(PlatformDeepLink deepLink) async {
    final auth = LocalAuthService.instance;
    if (auth.isLoggedIn) return DeepLink([const MainRoute()]);
    if (!auth.hasSeenOnboarding) return DeepLink([const OnboardingRoute()]);
    return DeepLink([const LetInRoute()]);
  }
}
