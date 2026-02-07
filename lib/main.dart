import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:expscanner/services/notification_service.dart';
import 'package:expscanner/services/database_helper.dart';
import 'package:expscanner/data/repositories/product_repository.dart';
import 'package:expscanner/data/repositories/auth_repository.dart';
import 'package:expscanner/data/repositories/food_donation_repository.dart';
import 'package:expscanner/ui/screens/home_screen.dart';
import 'package:expscanner/ui/screens/auth_screen.dart';
import 'package:expscanner/ui/screens/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';

// Removed global plugin to avoid circular dependency
// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = ...


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (wrapped to prevent crash with placeholder)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }
  
  // Initialize timezone
  tz.initializeTimeZones();
  
  // Initialize notifications
  await NotificationService.initialize();
  
  // Initialize database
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
      ],
      child: MaterialApp(
        title: 'ExpireSensor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6366F1), // Indigo
            secondary: const Color(0xFFEC4899), // Pink
            tertiary: const Color(0xFF10B981), // Emerald
            brightness: Brightness.light,
            surface: const Color(0xFFF8FAFC), // Slate 50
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
      ),
    );
  }
}
