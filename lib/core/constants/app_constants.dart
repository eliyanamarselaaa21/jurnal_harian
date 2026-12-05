import 'package:flutter/material.dart';

/// Konstanta global aplikasi Jurnal Harian.
class AppConstants {
  AppConstants._();

  static const String appName = 'Jurnal Harian';
  static const String appTagline = 'Ruang Tenang untuk Setiap Cerita';
  static const String appVersion = '1.0.0';

  // Responsivitas navigasi (<600 NavigationBar, >=600 NavigationRail)
  static const double tabletBreakpoint = 600.0;
  static const double maxContentWidth = 1040.0;

  // Batas validasi input
  static const int minPasswordLength = 8;
  static const int maxTitleLength = 200;
  static const int maxContentLength = 20000;
  static const int maxNameLength = 100;
  static const int maxTagsPerEntry = 15;

  // Konfigurasi API publik Open-Meteo
  static const String openMeteoGeocodingUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String openMeteoForecastUrl =
      'https://api.open-meteo.com/v1/forecast';
  static const Duration apiTimeout = Duration(seconds: 12);

  // Lokasi bawaan saat pengguna belum memilih kota
  static const String defaultCity = 'Jakarta';
  static const double defaultLat = -6.2088;
  static const double defaultLon = 106.8456;

  // Kunci penyimpanan preferensi lokal (aman di Web & Android)
  static const String prefThemeNuansa = 'jurnal_harian_nuansa';
  static const String prefDarkMode = 'jurnal_harian_dark_mode';

  // Tag saran cepat untuk penulisan entri jurnal
  static const List<String> suggestedTags = <String>[
    'Syukur',
    'Kuliah',
    'Keluarga',
    'Refleksi',
    'Pekerjaan',
    'Hobi',
    'Kesehatan',
    'Perjalanan',
  ];
}

/// Representasi pilihan mood dengan nilai 1-5, label, dan ikon Material.
class MoodOption {
  const MoodOption({
    required this.value,
    required this.label,
    required this.shortLabel,
    required this.icon,
  });

  final int value;
  final String label;
  final String shortLabel;
  final IconData icon;
}

/// Daftar 5 pilihan mood resmi aplikasi (1 terendah hingga 5 tertinggi).
class AppMoods {
  AppMoods._();

  static const List<MoodOption> values = <MoodOption>[
    MoodOption(
      value: 1,
      label: 'Sangat Berat',
      shortLabel: 'Berat',
      icon: Icons.sentiment_very_dissatisfied_rounded,
    ),
    MoodOption(
      value: 2,
      label: 'Kurang Baik',
      shortLabel: 'Kurang',
      icon: Icons.sentiment_dissatisfied_rounded,
    ),
    MoodOption(
      value: 3,
      label: 'Biasa Saja',
      shortLabel: 'Netral',
      icon: Icons.sentiment_neutral_rounded,
    ),
    MoodOption(
      value: 4,
      label: 'Baik & Tenang',
      shortLabel: 'Baik',
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
    MoodOption(
      value: 5,
      label: 'Sangat Bahagia',
      shortLabel: 'Bahagia',
      icon: Icons.sentiment_very_satisfied_rounded,
    ),
  ];

  static MoodOption byValue(int value) {
    final clamped = value.clamp(1, 5);
    return values.firstWhere(
      (mood) => mood.value == clamped,
      orElse: () => values[2],
    );
  }
}

/// Pilihan 4 nuansa tema warna aplikasi.
enum AppNuansa {
  rose(
    key: 'rose',
    label: 'Dusty Rose',
    description: 'Hangat dan lembut bernuansa mawar',
  ),
  lavender(
    key: 'lavender',
    label: 'Soft Lavender',
    description: 'Tenang dan puitis bernuansa ungu pastel',
  ),
  sage(
    key: 'sage',
    label: 'Calm Sage',
    description: 'Sejuk dan alami bernuansa daun sage',
  ),
  ocean(
    key: 'ocean',
    label: 'Serene Ocean',
    description: 'Jernih dan damai bernuansa biru laut',
  );

  const AppNuansa({
    required this.key,
    required this.label,
    required this.description,
  });

  final String key;
  final String label;
  final String description;

  static AppNuansa fromKey(String? key) {
    return AppNuansa.values.firstWhere(
      (item) => item.key == key,
      orElse: () => AppNuansa.rose,
    );
  }
}

/// Data default profil pembuat untuk halaman Profil Pembuat & Pengaturan.
/// Dapat diubah sesuai identitas mahasiswa/pengembang proyek akhir.
class CreatorProfileDefaults {
  CreatorProfileDefaults._();

  static const String nama = 'Mahasiswa Pengembang';
  static const String nim = '2026000001';
  static const String programStudi = 'Teknik Informatika';
  static const String mataKuliah = 'Pemrograman Multiplatform';
  static const String universitas = 'Proyek Akhir Kuliah';
  static const String email = 'pengembang@jurnalharian.app';
  static const String tentangAplikasi =
      'Jurnal Harian adalah aplikasi catatan pribadi lintas platform '
      '(Android & Web) untuk merekam refleksi harian, memantau suasana hati, '
      'dan mencatat kondisi cuaca secara aman bersama Firebase dan Open-Meteo.';
}
