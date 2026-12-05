import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';

/// Provider pengaturan tema (4 pilihan nuansa & mode gelap) yang disimpan di
/// `SharedPreferences` serta disinkronkan dengan profil Firestore pengguna.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({required this._firestoreService});

  final FirestoreService _firestoreService;

  AppNuansa _nuansa = AppNuansa.rose;
  bool _isDarkMode = false;
  String? _activeUid;
  bool _isLoaded = false;

  AppNuansa get nuansa => _nuansa;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isLoaded => _isLoaded;

  ThemeData get lightTheme =>
      AppTheme.build(nuansa: _nuansa, brightness: Brightness.light);

  ThemeData get darkTheme =>
      AppTheme.build(nuansa: _nuansa, brightness: Brightness.dark);

  /// Memuat pilihan nuansa dan mode gelap dari `SharedPreferences`.
  Future<void> loadPreferences({SharedPreferences? preferences}) async {
    try {
      final prefs = preferences ?? await SharedPreferences.getInstance();
      final savedNuansa = prefs.getString(AppConstants.prefThemeNuansa);
      final savedDarkMode = prefs.getBool(AppConstants.prefDarkMode);

      _nuansa = AppNuansa.fromKey(savedNuansa);
      _isDarkMode = savedDarkMode ?? false;
    } catch (_) {
      // Gunakan nilai bawaan bila penyimpanan lokal gagal diakses.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Mengubah nuansa tema, menyimpannya ke `SharedPreferences`, dan
  /// menyinkronkannya ke profil Firestore jika pengguna sedang masuk.
  Future<void> setNuansa(
    AppNuansa nuansa, {
    bool syncToFirestore = true,
  }) async {
    if (_nuansa == nuansa && !syncToFirestore) return;

    _nuansa = nuansa;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefThemeNuansa, nuansa.key);
    } catch (_) {
      // Abaikan kegagalan penyimpanan lokal agar UI tetap responsif.
    }

    final uid = _activeUid;
    if (syncToFirestore && uid != null && uid.isNotEmpty) {
      try {
        await _firestoreService.updateUserNuansa(uid, nuansa);
      } catch (_) {
        // Sinkronisasi Firestore bersifat best-effort saat jaringan bermasalah.
      }
    }
  }

  /// Mengubah mode terang/gelap dan menyimpannya ke `SharedPreferences`.
  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefDarkMode, value);
    } catch (_) {
      // Abaikan kegagalan penyimpanan lokal agar UI tetap responsif.
    }
  }

  Future<void> toggleDarkMode() => setDarkMode(!_isDarkMode);

  /// Menyelaraskan UID aktif dan nuansa tema dari profil Firestore pengguna.
  Future<void> syncFromProfile(UserProfile? profile) async {
    _activeUid = profile?.uid;
    if (profile == null) return;

    final profileNuansa = profile.appNuansa;
    if (profileNuansa != _nuansa) {
      await setNuansa(profileNuansa, syncToFirestore: false);
    }
  }
}
