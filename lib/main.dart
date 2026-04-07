import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';

import 'screens/history_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Note: Firebase.initializeApp() requires configuration files (google-services.json)
  // to be present. If they are missing, this will fail.
  // We wrap it in a try-catch for now to allow UI development without crash.
  try {
    await Firebase.initializeApp();
    // Initialize Notifications
    await NotificationService().initialize();
  } catch (e) {
    print('Firebase initialization failed: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamProvider.value(
      value: AuthService().user,
      initialData: null,
      child: MaterialApp(
        title: 'Smart Hospital Queue',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF0F4C75),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F4C75),
            primary: const Color(0xFF0F4C75),
            secondary: const Color(0xFF3282B8),
            tertiary: const Color(0xFFBBE1FA),
          ),
          textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const Wrapper(),
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/home': (context) => HomeScreen(),
          '/history': (context) => HistoryScreen(),
        },
      ),
    );
  }
}

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<dynamic>(context);

    // Return either Home or Authenticate widget
    if (user == null) {
      return LoginScreen();
    } else {
      return HomeScreen();
    }
  }
}
