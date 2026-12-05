import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/weather_provider.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final preferences = await SharedPreferences.getInstance();

  final authService = FirebaseAuthService();
  final firestoreService = FirestoreService();
  final weatherService = WeatherService();

  final themeProvider = ThemeProvider(firestoreService: firestoreService);
  await themeProvider.loadPreferences(preferences: preferences);

  final authProvider = AuthProvider(
    authService: authService,
    firestoreService: firestoreService,
  );
  final journalProvider = JournalProvider(firestoreService: firestoreService);
  final weatherProvider = WeatherProvider(weatherService: weatherService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<JournalProvider>.value(value: journalProvider),
        ChangeNotifierProvider<WeatherProvider>.value(value: weatherProvider),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ],
      child: JurnalHarianApp(
        authProvider: authProvider,
        journalProvider: journalProvider,
        weatherProvider: weatherProvider,
        themeProvider: themeProvider,
      ),
    ),
  );
}

/// Root widget aplikasi Jurnal Harian dengan router dan tema dinamis 4 nuansa.
class JurnalHarianApp extends StatefulWidget {
  const JurnalHarianApp({
    super.key,
    required this.authProvider,
    required this.journalProvider,
    required this.weatherProvider,
    required this.themeProvider,
  });

  final AuthProvider authProvider;
  final JournalProvider journalProvider;
  final WeatherProvider weatherProvider;
  final ThemeProvider themeProvider;

  @override
  State<JurnalHarianApp> createState() => _JurnalHarianAppState();
}

class _JurnalHarianAppState extends State<JurnalHarianApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(
      authProvider: widget.authProvider,
      journalProvider: widget.journalProvider,
      themeProvider: widget.themeProvider,
      weatherProvider: widget.weatherProvider,
    );
  }

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.themeMode,
      routerConfig: _appRouter.router,
    );
  }
}
