import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';
import '../models/weather_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Provider state autentikasi dan profil pengguna (`users/{uid}`).
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._firestoreService,
  }) {
    _user = _authService.currentUser;
    _authSubscription = _authService.authStateChanges.listen(
      _onAuthStateChanged,
    );
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserProfile?>? _profileSubscription;

  User? _user;
  UserProfile? _profile;
  bool _isInitializing = true;
  bool _isLoading = false;
  bool _isDeletingAccount = false;
  bool _isRegistering = false;
  String? _errorMessage;

  User? get user => _user;
  UserProfile? get profile => _profile;
  String? get uid => _user?.uid;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get displayName {
    final profileName = _profile?.nama.trim() ?? '';
    if (profileName.isNotEmpty) return profileName;
    final authName = _user?.displayName?.trim() ?? '';
    if (authName.isNotEmpty) return authName;
    return 'Sahabat Jurnal';
  }

  String get email => _profile?.email ?? _user?.email ?? '';

  String get selectedCity {
    final kota = _profile?.kota.trim() ?? '';
    return kota.isNotEmpty ? kota : AppConstants.defaultCity;
  }

  double get selectedLat => _profile?.lat ?? AppConstants.defaultLat;
  double get selectedLon => _profile?.lon ?? AppConstants.defaultLon;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _onAuthStateChanged(User? user) {
    _user = user;
    _profileSubscription?.cancel();
    _profileSubscription = null;

    if (user == null) {
      _profile = null;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    _subscribeProfile(user);
  }

  void _subscribeProfile(User user) {
    _profileSubscription = _firestoreService.watchUserProfile(user.uid).listen(
      (profile) async {
        if (_isDeletingAccount) return;

        if (profile == null && !_isRegistering) {
          final fallback = UserProfile(
            uid: user.uid,
            nama: (user.displayName?.trim().isNotEmpty ?? false)
                ? user.displayName!.trim()
                : 'Sahabat Jurnal',
            email: user.email?.trim() ?? '',
            kota: AppConstants.defaultCity,
            lat: AppConstants.defaultLat,
            lon: AppConstants.defaultLon,
            nuansa: AppNuansa.rose.key,
          );
          _profile = fallback;
          _isInitializing = false;
          notifyListeners();

          if (fallback.email.isNotEmpty) {
            try {
              await _firestoreService.saveUserProfile(fallback);
            } catch (_) {
              // Abaikan jika gagal menyimpan profil fallback secara diam-diam.
            }
          }
          return;
        }

        _profile = profile;
        _isInitializing = false;
        notifyListeners();
      },
      onError: (_) {
        _isInitializing = false;
        notifyListeners();
      },
    );
  }

  /// Masuk menggunakan email dan kata sandi.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _user = user;
      return true;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal masuk. Silakan coba lagi.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Mendaftarkan akun baru sekaligus menyimpan profil awal ke Firestore.
  Future<bool> register({
    required String nama,
    required String email,
    required String password,
    String kota = AppConstants.defaultCity,
    double? lat = AppConstants.defaultLat,
    double? lon = AppConstants.defaultLon,
    AppNuansa nuansa = AppNuansa.rose,
  }) async {
    _setLoading(true);
    _isRegistering = true;
    _errorMessage = null;

    try {
      final user = await _authService.registerWithEmail(
        nama: nama,
        email: email,
        password: password,
      );

      final newProfile = UserProfile(
        uid: user.uid,
        nama: nama.trim(),
        email: email.trim(),
        kota: kota.trim().isNotEmpty ? kota.trim() : AppConstants.defaultCity,
        lat: lat,
        lon: lon,
        nuansa: nuansa.key,
      );

      await _firestoreService.saveUserProfile(newProfile);
      _user = user;
      _profile = newProfile;
      _isInitializing = false;
      return true;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal mendaftarkan akun. Silakan coba lagi.';
      return false;
    } finally {
      _isRegistering = false;
      _setLoading(false);
    }
  }

  /// Mengirim email atur ulang kata sandi.
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal mengirim tautan atur ulang kata sandi.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Mengganti kata sandi setelah re-autentikasi kata sandi saat ini.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui kata sandi.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Memperbarui data profil pengguna pada Firestore dan displayName Auth.
  Future<bool> updateProfile({
    required String nama,
    String? kota,
    double? lat,
    double? lon,
    bool clearCoordinates = false,
    AppNuansa? nuansa,
  }) async {
    final currentUser = _user;
    if (currentUser == null) {
      _errorMessage = 'Sesi login tidak ditemukan.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      final base = _profile ??
          UserProfile(
            uid: currentUser.uid,
            nama: displayName,
            email: email,
          );

      final updated = base.copyWith(
        nama: nama.trim(),
        kota: kota?.trim(),
        lat: lat,
        lon: lon,
        clearCoordinates: clearCoordinates,
        nuansa: nuansa?.key,
      );

      await _firestoreService.saveUserProfile(updated);
      if (nama.trim() != (currentUser.displayName ?? '').trim()) {
        await _authService.updateDisplayName(nama.trim());
      }
      _profile = updated;
      return true;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui profil.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Menyimpan pilihan kota cuaca ke profil pengguna.
  Future<bool> updateCity(CityLocation city) {
    return updateProfile(
      nama: displayName,
      kota: city.nama,
      lat: city.lat,
      lon: city.lon,
    );
  }

  /// Menghapus seluruh data Firestore (`entries` + `users/{uid}`) dan akun Auth
  /// setelah re-autentikasi menggunakan kata sandi saat ini.
  Future<bool> deleteAccount({required String currentPassword}) async {
    final currentUser = _user;
    if (currentUser == null) {
      _errorMessage = 'Sesi login tidak ditemukan.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _isDeletingAccount = true;
    _errorMessage = null;

    try {
      await _authService.reauthenticateWithPassword(currentPassword);
      await _profileSubscription?.cancel();
      _profileSubscription = null;

      await _firestoreService.deleteAllUserData(currentUser.uid);
      await _authService.deleteAccount();

      _user = null;
      _profile = null;
      return true;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal menghapus akun. Silakan coba lagi.';
      return false;
    } finally {
      _isDeletingAccount = false;
      _setLoading(false);
    }
  }

  /// Keluar dari akun saat ini.
  Future<void> logout() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _profileSubscription?.cancel();
      _profileSubscription = null;
      await _authService.signOut();
      _user = null;
      _profile = null;
    } on AuthServiceException catch (e) {
      _errorMessage = e.message;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
