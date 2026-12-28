import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'l10n/language_scope.dart';
import 'models/flow_keywords.dart';
import 'services/analytics_service.dart';
import 'services/crash_reporting_service.dart';
import 'services/diagram_language_service.dart';
import 'services/theme_service.dart';
import 'themes/app_themes.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Analytics starts disabled and is enabled only with explicit consent.
    await AnalyticsService().initialize();
    await CrashReportingService().initialize();
  } catch (e) {
    print('Error inicializando Firebase: $e');
    // La app puede funcionar sin Firebase en modo offline
  }

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    CrashReportingService().recordFlutterError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    CrashReportingService().recordError(
      error,
      stack,
      reason: 'platform_dispatcher_uncaught',
      fatal: true,
    );
    return false;
  };

  // Inicializar el servicio de temas
  await ThemeService().initialize();
  await DiagramLanguageService().initialize();

  runApp(const LanguageScope(child: FlowDiagramApp()));
}

class FlowDiagramApp extends StatelessWidget {
  const FlowDiagramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, child) {
        return MaterialApp(
          title: 'Flow Diagram App',
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: ThemeService().themeMode,
          // Textos propios de Flutter, como el menú de copiar y pegar.
          locale: Locale(DiagramLanguageService().language.name),
          supportedLocales: [
            for (final language in FlowLanguage.values) Locale(language.name),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          navigatorObservers: AnalyticsService().navigatorObservers,
          home: const SplashScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
