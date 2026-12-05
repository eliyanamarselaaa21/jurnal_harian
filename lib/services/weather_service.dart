import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../models/weather_model.dart';

/// Pengecualian layanan cuaca dengan pesan ramah pengguna berbahasa Indonesia.
class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Layanan integrasi API publik Open-Meteo (Geocoding & Current Weather)
/// menggunakan paket `http` yang kompatibel untuk Android & Web.
class WeatherService {
  WeatherService({
    http.Client? client,
    this.timeout = defaultTimeout,
  }) : _client = client ?? http.Client();

  static const Duration defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final Duration timeout;

  /// Mencari daftar kota melalui Open-Meteo Geocoding API.
  Future<List<CityLocation>> searchCities(
    String query, {
    int count = 10,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const <CityLocation>[];
    }

    final uri = Uri.parse(AppConstants.openMeteoGeocodingUrl).replace(
      queryParameters: <String, String>{
        'name': trimmed,
        'count': count.toString(),
        'language': 'id',
        'format': 'json',
      },
    );

    final decoded = await _getJson(uri, errorContext: 'mencari lokasi kota');
    final rawResults = decoded['results'];
    if (rawResults is! List) {
      return const <CityLocation>[];
    }

    return rawResults
        .whereType<Map>()
        .map((item) => CityLocation.fromJson(Map<String, dynamic>.from(item)))
        .where((city) => city.nama.isNotEmpty)
        .toList();
  }

  /// Mengambil informasi cuaca saat ini melalui Open-Meteo Forecast API.
  Future<WeatherInfo> fetchCurrentWeather({
    required double lat,
    required double lon,
    required String kota,
  }) async {
    final uri = Uri.parse(AppConstants.openMeteoForecastUrl).replace(
      queryParameters: <String, String>{
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
        'timezone': 'auto',
      },
    );

    final decoded = await _getJson(uri, errorContext: 'memuat data cuaca');
    if (decoded['current'] == null && decoded['current_weather'] == null) {
      throw const WeatherServiceException(
        'Data cuaca untuk lokasi ini belum tersedia.',
      );
    }

    return WeatherInfo.fromOpenMeteoJson(decoded, kota: kota);
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    required String errorContext,
  }) async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'Layanan cuaca sedang tidak tersedia (kode ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          'Format respons layanan cuaca tidak valid.',
        );
      }
      return decoded;
    } on TimeoutException {
      throw const WeatherServiceException(
        'Permintaan ke layanan cuaca melebihi batas waktu (10 detik). '
        'Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on WeatherServiceException {
      rethrow;
    } on http.ClientException {
      throw WeatherServiceException(
        'Gagal terhubung ke server saat $errorContext. '
        'Pastikan koneksi internet Anda aktif.',
      );
    } on FormatException {
      throw const WeatherServiceException(
        'Respons data cuaca tidak dapat dibaca saat ini.',
      );
    } catch (_) {
      throw WeatherServiceException(
        'Terjadi kendala saat $errorContext. Silakan coba lagi.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
