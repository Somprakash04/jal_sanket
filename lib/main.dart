import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/user_dashboard_screen.dart';
import 'screens/setting_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/education_screen.dart';
import 'screens/report_symptoms_screen.dart';
import 'screens/report_water_source_screen.dart';
import 'screens/advisories_screen.dart';
import 'screens/onboarding_screen.dart';

import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      title: 'Community Health Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xff2ca58d),
        scaffoldBackgroundColor: const Color(0xFFF3F7F6),
        fontFamily: 'Roboto',
        brightness: Brightness.light,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          iconTheme: IconThemeData(color: Colors.black54),
        ),
        cardTheme: CardTheme(
          color: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      darkTheme: ThemeData(
        primaryColor: const Color(0xff2ca58d),
        brightness: Brightness.dark,
      ),
      themeMode: themeProvider.themeMode,
      locale: languageProvider.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('bn'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Use dashboard as default to avoid missing SplashScreen import
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/user-dashboard': (context) => UserDashboardScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/admin': (context) => AdminDashboardScreen(),
        '/symptoms': (context) => const ReportSymptomsScreen(),
        '/water_source': (context) => const ReportWaterSourceScreen(),
        '/education': (context) => EducationScreen(),
        '/advisories': (context) => const AdvisoriesPage(),
        '/onboarding': (context) => const SplashScreen(),
      },
    );
  }
}