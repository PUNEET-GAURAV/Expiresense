import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:expscanner/services/notification_service.dart';
import 'package:expscanner/services/database_helper.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/data/repositories/auth_repository.dart';
import 'package:expscanner/data/repositories/food_donation_repository.dart';
import 'package:expscanner/data/repositories/theme_repository.dart';
import 'package:expscanner/ui/screens/home_screen.dart';
import 'package:expscanner/ui/screens/auth_screen.dart';
import 'package:expscanner/ui/screens/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }
  
  tz.initializeTimeZones();
  await NotificationService.initialize();
  await DatabaseHelper.instance.database;
  
  runApp(const ExpireSensorApp());
}

class ExpireSensorApp extends StatelessWidget {
  const ExpireSensorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthRepository()),
        ChangeNotifierProvider(create: (_) => ProductRepository()),
        ChangeNotifierProvider(create: (_) => FoodDonationRepository()),
        ChangeNotifierProvider(create: (_) => ThemeRepository()),
      ],
      child: Consumer<ThemeRepository>(
        builder: (context, themeRepo, _) {
          return MaterialApp(
            title: 'ExpireSensor',
            debugShowCheckedModeBanner: false,
            themeMode: themeRepo.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6366F1),
                secondary: const Color(0xFFEC4899),
                tertiary: const Color(0xFF10B981),
                brightness: Brightness.light,
                surface: const Color(0xFFF8FAFC),
              ),
              useMaterial3: true,
              textTheme: const TextTheme(
                headlineLarge: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155)),
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
                foregroundColor: Color(0xFF1E293B),
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 8,
                  shadowColor: const Color(0xFF6366F1).withOpacity(0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6366F1),
                secondary: const Color(0xFFEC4899),
                tertiary: const Color(0xFF10B981),
                brightness: Brightness.dark,
                surface: const Color(0xFF1E293B),
                onSurface: Colors.white,
              ),
              useMaterial3: true,
              scaffoldBackgroundColor: const Color(0xFF0F172A),
              canvasColor: const Color(0xFF1E293B),
              dialogBackgroundColor: const Color(0xFF1E293B),
              textTheme: const TextTheme(
                headlineLarge: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white70),
                bodyLarge: TextStyle(color: Colors.white),
                bodyMedium: TextStyle(color: Colors.white70),
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                iconTheme: IconThemeData(color: Colors.white),
              ),
              cardTheme: CardThemeData(
                color: const Color(0xFF1E293B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 8,
                  shadowColor: const Color(0xFF6366F1).withOpacity(0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                hintStyle: const TextStyle(color: Colors.white38),
              ),
              bottomSheetTheme: const BottomSheetThemeData(
                backgroundColor: Color(0xFF1E293B),
              ),
              dividerColor: Colors.white12,
              iconTheme: const IconThemeData(color: Colors.white70),
            ),

            home: FutureBuilder(
              future: Future.delayed(const Duration(seconds: 3)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                }
                return Consumer<AuthRepository>(
                  builder: (context, auth, _) {
                    if (auth.isLoading) {
                      return const Scaffold(body: Center(child: CircularProgressIndicator()));
                    }
                    return auth.isAuthenticated ? const HomeScreen() : const AuthScreen();
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
