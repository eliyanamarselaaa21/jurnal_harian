import 'package:flutter/material.dart';

/// Model hasil pencarian lokasi dari Open-Meteo Geocoding API.
class CityLocation {
  const CityLocation({
    required this.nama,
    required this.negara,
    this.admin1,
    required this.lat,
    required this.lon,
  });

  final String nama;
  final String negara;
  final String? admin1;
  final double lat;
  final double lon;

  String get displayName {
    final parts = <String>[
      nama,
      if (admin1 != null && admin1!.trim().isNotEmpty && admin1 != nama)
        admin1!.trim(),
      if (negara.trim().isNotEmpty) negara.trim(),
    ];
    return parts.join(', ');
  }

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    return CityLocation(
      nama: (json['name'] as String? ?? json['nama'] as String? ?? '').trim(),
      negara:
          (json['country'] as String? ?? json['negara'] as String? ?? '').trim(),
      admin1: (json['admin1'] as String?)?.trim(),
      lat: ((json['latitude'] ?? json['lat']) as num?)?.toDouble() ?? 0.0,
      lon: ((json['longitude'] ?? json['lon']) as num?)?.toDouble() ?? 0.0,
    );
  }

  factory CityLocation.fromMap(Map<String, dynamic> map) =>
      CityLocation.fromJson(map);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'nama': nama,
      'negara': negara,
      'admin1': admin1,
      'lat': lat,
      'lon': lon,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityLocation &&
        other.nama == nama &&
        other.negara == negara &&
        other.admin1 == admin1 &&
        other.lat == lat &&
        other.lon == lon;
  }

  @override
  int get hashCode => Object.hash(nama, negara, admin1, lat, lon);
}

/// Model ringkasan cuaca saat ini dari Open-Meteo Forecast API.
/// Juga digunakan sebagai snapshot cuaca pada entri jurnal.
class WeatherInfo {
  const WeatherInfo({
    required this.kota,
    required this.suhu,
    required this.kodeCuaca,
    required this.kondisi,
    this.kecepatanAngin,
    this.kelembapan,
    required this.waktuAmbil,
  });

  final String kota;
  final double suhu;
  final int kodeCuaca;
  final String kondisi;
  final double? kecepatanAngin;
  final int? kelembapan;
  final DateTime waktuAmbil;

  IconData get icon => iconForWmoCode(kodeCuaca);

  String get suhuFormatted => '${suhu.round()}°C';

  /// Memetakan respons Open-Meteo API (`current` pada v1/forecast).
  factory WeatherInfo.fromOpenMeteoJson(
    Map<String, dynamic> json, {
    required String kota,
  }) {
    final current = (json['current'] as Map<String, dynamic>?) ??
        (json['current_weather'] as Map<String, dynamic>?) ??
        json;

    final temp = ((current['temperature_2m'] ?? current['temperature']) as num?)
            ?.toDouble() ??
        0.0;
    final code = ((current['weather_code'] ?? current['weathercode']) as num?)
            ?.toInt() ??
        0;
    final wind =
        ((current['wind_speed_10m'] ?? current['windspeed']) as num?)
            ?.toDouble();
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt();
    final rawTime = current['time'] as String?;

    return WeatherInfo(
      kota: kota.trim(),
      suhu: temp,
      kodeCuaca: code,
      kondisi: describeWmoCode(code),
      kecepatanAngin: wind,
      kelembapan: humidity,
      waktuAmbil:
          rawTime != null ? (DateTime.tryParse(rawTime) ?? DateTime.now()) : DateTime.now(),
    );
  }

  factory WeatherInfo.fromMap(Map<String, dynamic> map) {
    final code = (map['kodeCuaca'] as num?)?.toInt() ?? 0;
    final rawTime = map['waktuAmbil'];
    DateTime parsedTime;
    if (rawTime is String) {
      parsedTime = DateTime.tryParse(rawTime) ?? DateTime.now();
    } else if (rawTime is int) {
      parsedTime = DateTime.fromMillisecondsSinceEpoch(rawTime);
    } else {
      parsedTime = DateTime.now();
    }

    return WeatherInfo(
      kota: (map['kota'] as String? ?? '').trim(),
      suhu: (map['suhu'] as num?)?.toDouble() ?? 0.0,
      kodeCuaca: code,
      kondisi: (map['kondisi'] as String?)?.trim().isNotEmpty == true
          ? (map['kondisi'] as String).trim()
          : describeWmoCode(code),
      kecepatanAngin: (map['kecepatanAngin'] as num?)?.toDouble(),
      kelembapan: (map['kelembapan'] as num?)?.toInt(),
      waktuAmbil: parsedTime,
    );
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) =>
      WeatherInfo.fromMap(json);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'kota': kota,
      'suhu': suhu,
      'kodeCuaca': kodeCuaca,
      'kondisi': kondisi,
      'kecepatanAngin': kecepatanAngin,
      'kelembapan': kelembapan,
      'waktuAmbil': waktuAmbil.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  WeatherInfo copyWith({
    String? kota,
    double? suhu,
    int? kodeCuaca,
    String? kondisi,
    double? kecepatanAngin,
    int? kelembapan,
    DateTime? waktuAmbil,
  }) {
    return WeatherInfo(
      kota: kota ?? this.kota,
      suhu: suhu ?? this.suhu,
      kodeCuaca: kodeCuaca ?? this.kodeCuaca,
      kondisi: kondisi ?? this.kondisi,
      kecepatanAngin: kecepatanAngin ?? this.kecepatanAngin,
      kelembapan: kelembapan ?? this.kelembapan,
      waktuAmbil: waktuAmbil ?? this.waktuAmbil,
    );
  }

  /// Deskripsi kondisi cuaca berdasarkan kode WMO Open-Meteo.
  static String describeWmoCode(int code) {
    if (code == 0) return 'Cerah';
    if (code == 1) return 'Umumnya Cerah';
    if (code == 2) return 'Cerah Berawan';
    if (code == 3) return 'Berawan';
    if (code == 45 || code == 48) return 'Berkabut';
    if (code >= 51 && code <= 57) return 'Gerimis';
    if (code >= 61 && code <= 67) return 'Hujan';
    if (code >= 71 && code <= 77) return 'Bersalju';
    if (code >= 80 && code <= 82) return 'Hujan Deras';
    if (code >= 85 && code <= 86) return 'Hujan Salju';
    if (code >= 95 && code <= 99) return 'Badai Petir';
    return 'Berawan';
  }

  /// Ikon Material yang sesuai dengan kode cuaca WMO.
  static IconData iconForWmoCode(int code) {
    if (code == 0 || code == 1) return Icons.wb_sunny_rounded;
    if (code == 2) return Icons.wb_cloudy_rounded;
    if (code == 3) return Icons.cloud_rounded;
    if (code == 45 || code == 48) return Icons.foggy;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.grain_rounded;
    }
    if (code >= 71 && code <= 77 || code == 85 || code == 86) {
      return Icons.ac_unit_rounded;
    }
    if (code >= 95 && code <= 99) return Icons.thunderstorm_rounded;
    return Icons.cloud_queue_rounded;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeatherInfo &&
        other.kota == kota &&
        other.suhu == suhu &&
        other.kodeCuaca == kodeCuaca &&
        other.kondisi == kondisi &&
        other.kecepatanAngin == kecepatanAngin &&
        other.kelembapan == kelembapan &&
        other.waktuAmbil == waktuAmbil;
  }

  @override
  int get hashCode => Object.hash(
        kota,
        suhu,
        kodeCuaca,
        kondisi,
        kecepatanAngin,
        kelembapan,
        waktuAmbil,
      );
}
