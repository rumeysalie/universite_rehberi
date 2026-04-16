import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth_landing_page.dart';
import 'firebase_options.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'screens/compare_page.dart';
import 'screens/departments_page.dart';
import 'screens/favorites_page.dart';
import 'screens/preference_page.dart';
import 'screens/profile_page.dart';
import 'screens/search_page.dart';
import 'screens/signup_page.dart';
import 'screens/universities_page.dart';
import 'screens/yks_calculator_page.dart';
import 'services/favorites_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  await FavoritesStore.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Universite Rehberi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthLandingPage(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/home': (context) => const HomePage(),
        '/universities': (context) => const UniversitiesPage(),
        '/departments': (context) => const DepartmentsPage(),
        '/search': (context) => const SearchPage(),
        '/preference': (context) => const PreferencePage(),
        '/favorites': (context) => const FavoritesPage(),
        '/compare': (context) => const ComparePage(),
        '/profile': (context) => const ProfilePage(),
        '/calculate': (context) => YksCalculatorPage(),
      },
    );
  }
}
