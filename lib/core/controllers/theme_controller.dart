import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../providers/providers.dart';
import '../../features/auth/repositories/user_repository.dart';

class ThemeController extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;
  final UserRepository _userRepository;
  final String? _userId;

  ThemeController(
    this._prefs,
    this._userRepository,
    this._userId,
  ) : super(ThemeMode.light) {
    _loadTheme();
  }

  // Charger le thème depuis SharedPreferences
  Future<void> _loadTheme() async {
    final isDark = _prefs.getBool(AppConstants.themeKey) ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // Basculer le thème
  Future<void> toggleTheme() async {
    final isDark = state == ThemeMode.dark;
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    
    // Sauvegarder localement
    await _prefs.setBool(AppConstants.themeKey, !isDark);
    
    // Sauvegarder dans Firestore si l'utilisateur est connecté
    if (_userId != null) {
      try {
        await _userRepository.updateTheme(_userId!, !isDark);
      } catch (e) {
        // Ignorer les erreurs de synchronisation avec Firestore
        debugPrint('Erreur lors de la sauvegarde du thème: $e');
      }
    }
  }

  // Définir le thème
  Future<void> setTheme(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    
    // Sauvegarder localement
    await _prefs.setBool(AppConstants.themeKey, isDark);
    
    // Sauvegarder dans Firestore si l'utilisateur est connecté
    if (_userId != null) {
      try {
        await _userRepository.updateTheme(_userId!, isDark);
      } catch (e) {
        debugPrint('Erreur lors de la sauvegarde du thème: $e');
      }
    }
  }

  // Obtenir si le thème est sombre
  bool get isDark => state == ThemeMode.dark;
}

// Provider du contrôleur de thème
final themeControllerProvider = StateNotifierProvider<ThemeController, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  return ThemeController(prefs, userRepository, currentUser?.uid);
});