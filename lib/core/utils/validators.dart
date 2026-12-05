import '../constants/app_constants.dart';

/// Kumpulan validator input formulir berbahasa Indonesia.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _digitRegex = RegExp(r'[0-9]');

  /// Memastikan input tidak kosong atau hanya berisi spasi.
  static String? requiredField(String? value, {String fieldName = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }

  /// Validasi format alamat email.
  static String? email(String? value) {
    final requiredError = requiredField(value, fieldName: 'Email');
    if (requiredError != null) return requiredError;

    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Validasi kata sandi minimal 8 karakter dan mengandung minimal 1 angka.
  static String? password(String? value) {
    final requiredError = requiredField(value, fieldName: 'Kata sandi');
    if (requiredError != null) return requiredError;

    final text = value!;
    if (text.length < AppConstants.minPasswordLength) {
      return 'Kata sandi minimal ${AppConstants.minPasswordLength} karakter';
    }
    if (!_digitRegex.hasMatch(text)) {
      return 'Kata sandi harus mengandung minimal 1 angka';
    }
    return null;
  }

  /// Validasi konfirmasi kata sandi agar cocok dengan kata sandi utama.
  static String? confirmPassword(String? value, String originalPassword) {
    final requiredError = requiredField(
      value,
      fieldName: 'Konfirmasi kata sandi',
    );
    if (requiredError != null) return requiredError;

    if (value != originalPassword) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }

  /// Validasi wajib isi dengan batas panjang maksimum.
  static String? requiredWithMaxLength(
    String? value, {
    required String fieldName,
    required int maxLength,
  }) {
    final requiredError = requiredField(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;

    if (value!.trim().length > maxLength) {
      return '$fieldName maksimal $maxLength karakter';
    }
    return null;
  }
}
