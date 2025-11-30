import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'core/theme/app_theme.dart';
import 'core/router/router_config.dart';
import 'core/providers/providers.dart';
import 'core/controllers/theme_controller.dart';
import 'firebase_options.dart';

// NOTE: Remplacer par vos propres options Firebase
// Générez ce fichier via FlutterFire CLI

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialiser SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  
  runApp(
    ProviderScope(
      overrides: [
        // Override du provider SharedPreferences
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeControllerProvider);
    
    return MaterialApp.router(
      title: 'Kora',
      debugShowCheckedModeBanner: false,
      
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      
      // Router configuration
      routerConfig: router,
      
      // // Localizations (à configurer si besoin)
      // locale: const Locale('fr', 'FR'),
      // supportedLocales: const [
      //   Locale('fr', 'FR'),
      //   Locale('en', 'US'),
      // ],
    );
  }
}