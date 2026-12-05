import 'package:firebase_auth/firebase_auth.dart';

/// Pengecualian autentikasi dengan pesan ramah pengguna berbahasa Indonesia.
class AuthServiceException implements Exception {
  const AuthServiceException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Kontrak layanan autentikasi aplikasi Jurnal Harian.
abstract class AuthService {
  Stream<User?> get authStateChanges;

  User? get currentUser;

  Future<User> signInWithEmail({
    required String email,
    required String password,
  });

  Future<User> registerWithEmail({
    required String nama,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> reauthenticateWithPassword(String currentPassword);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> updateDisplayName(String nama);

  Future<void> signOut();

  Future<void> deleteAccount({String? currentPassword});
}

/// Implementasi [AuthService] menggunakan Firebase Authentication.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'Gagal masuk. Data pengguna tidak ditemukan.',
        );
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } on AuthServiceException {
      rethrow;
    } catch (_) {
      throw const AuthServiceException(
        'Terjadi kendala saat masuk. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<User> registerWithEmail({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'Pendaftaran gagal. Silakan coba beberapa saat lagi.',
        );
      }

      final cleanName = nama.trim();
      if (cleanName.isNotEmpty) {
        await user.updateDisplayName(cleanName);
        await user.reload();
      }
      return _auth.currentUser ?? user;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } on AuthServiceException {
      rethrow;
    } catch (_) {
      throw const AuthServiceException(
        'Terjadi kendala saat mendaftar. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal mengirim tautan atur ulang kata sandi. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> reauthenticateWithPassword(String currentPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Sesi login tidak ditemukan. Silakan masuk kembali.',
      );
    }
    final email = user.email;
    if (email == null || email.trim().isEmpty) {
      throw const AuthServiceException(
        'Email akun tidak tersedia untuk verifikasi ulang.',
      );
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal memverifikasi kata sandi saat ini.',
      );
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Sesi login tidak ditemukan. Silakan masuk kembali.',
      );
    }

    try {
      await reauthenticateWithPassword(currentPassword);
      await user.updatePassword(newPassword);
    } on AuthServiceException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal mengganti kata sandi. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> updateDisplayName(String nama) async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.updateDisplayName(nama.trim());
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal memperbarui nama tampilan akun.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal keluar dari akun. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> deleteAccount({String? currentPassword}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthServiceException(
        'Sesi login tidak ditemukan. Silakan masuk kembali.',
      );
    }

    try {
      if (currentPassword != null && currentPassword.isNotEmpty) {
        await reauthenticateWithPassword(currentPassword);
      }
      await user.delete();
    } on AuthServiceException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapFirebaseAuthError(e), code: e.code);
    } catch (_) {
      throw const AuthServiceException(
        'Gagal menghapus akun. Silakan coba lagi.',
      );
    }
  }

  static String _mapFirebaseAuthError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini sedang dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan kombinasi yang lebih kuat.';
      case 'operation-not-allowed':
        return 'Metode masuk dengan email dan sandi belum diaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      case 'requires-recent-login':
        return 'Untuk keamanan, masukkan ulang kata sandi Anda saat ini.';
      case 'user-mismatch':
      case 'credential-already-in-use':
        return 'Kredensial tidak cocok dengan akun yang sedang masuk.';
      default:
        return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
    }
  }
}
