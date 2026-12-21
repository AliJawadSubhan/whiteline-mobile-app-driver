import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/providers/b2b_provider.dart';
import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/core/providers/earnings_provider.dart';
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/providers/profile_provider.dart';
import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/core/services/firebase_messaging_service.dart';
import 'package:customerapp/core/services/notification_channel_service.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/screens/auth/application_status_screen.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/auth/profile_setup_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/onboarding/onboarding_screen.dart';
import 'package:customerapp/screens/splash_screen.dart';
import 'package:customerapp/utils/app_navigator.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:device_preview/device_preview.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await PrefsManager().init();
  final savedLang = PrefsManager().getLanguageCode();
  DriverApiService().initializeAuthToken();

  await Firebase.initializeApp();
  await NotificationChannelService.init();

  // Register background FCM handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize FCM
  await FirebaseMessagingService.instance.initialize();

  // runApp(DevicePreview(enabled: !kReleaseMode, builder: (context) => MyApp()));
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: savedLang != null ? Locale(savedLang) : null,
      child: const MyApp(),
    ),
  );
}

const String googleMapsApiKey = 'AIzaSyBB-E4SS2q3HG5Mx7zhx0Y-ky7TF1bwOBA';
bool isWhitelineChauffeur = false;

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseMessagingService.instance.emitPendingInitialMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..checkAuthStatus(),
        ),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => RidesProvider()),
        ChangeNotifierProvider(create: (_) => EarningsProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProvider(create: (_) => B2BProvider()),
      ],
      child: MaterialApp(
        navigatorKey: AppNavigator.navigatorKey,
        title: 'Whiteline Driver',
        useInheritedMediaQuery: true,
        // locale: DevicePreview.locale(context),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);

          final scaleFactor = mediaQuery.textScaler.scale(1.0);

          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(scaleFactor.clamp(0.8, 0.9)),
            ),
            child: child!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
