import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

/// Provider state cuaca saat ini dan pencarian kota berbasis Open-Meteo.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({required this._weatherService});

  final WeatherService _weatherService;

  static const Duration _cacheMaxAge = Duration(minutes: 10);

  WeatherInfo? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  String _cityName = AppConstants.defaultCity;
  double _lat = AppConstants.defaultLat;
  double _lon = AppConstants.defaultLon;
  DateTime? _lastFetchedAt;

  List<CityLocation> _searchResults = <CityLocation>[];
  bool _isSearchingCities = false;
  String? _searchError;

  WeatherInfo? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  String get cityName => _cityName;
  double get lat => _lat;
  double get lon => _lon;

  List<CityLocation> get searchResults =>
      List<CityLocation>.unmodifiable(_searchResults);
  bool get isSearchingCities => _isSearchingCities;
  String? get searchError => _searchError;

  /// Menyelaraskan lokasi cuaca dengan profil pengguna lalu memuat cuaca
  /// apabila lokasi berubah atau data cuaca belum tersedia.
  Future<void> syncFromProfile(UserProfile? profile) async {
    final targetCity = (profile?.kota.trim().isNotEmpty ?? false)
        ? profile!.kota.trim()
        : AppConstants.defaultCity;
    final targetLat = profile?.lat ?? AppConstants.defaultLat;
    final targetLon = profile?.lon ?? AppConstants.defaultLon;

    final locationChanged =
        targetCity != _cityName || targetLat != _lat || targetLon != _lon;

    if (locationChanged || _weather == null) {
      await fetchWeather(
        cityName: targetCity,
        lat: targetLat,
        lon: targetLon,
        forceRefresh: locationChanged,
      );
    }
  }

  /// Mengambil cuaca terkini untuk koordinat dan nama kota tertentu.
  Future<void> fetchWeather({
    required String cityName,
    required double lat,
    required double lon,
    bool forceRefresh = false,
  }) async {
    final cleanCity =
        cityName.trim().isNotEmpty ? cityName.trim() : AppConstants.defaultCity;

    final isSameLocation =
        cleanCity == _cityName && lat == _lat && lon == _lon;
    final isCacheFresh = _lastFetchedAt != null &&
        DateTime.now().difference(_lastFetchedAt!) < _cacheMaxAge;

    if (!forceRefresh &&
        isSameLocation &&
        _weather != null &&
        isCacheFresh &&
        _errorMessage == null) {
      return;
    }

    _cityName = cleanCity;
    _lat = lat;
    _lon = lon;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _weatherService.fetchCurrentWeather(
        lat: lat,
        lon: lon,
        kota: cleanCity,
      );
      _weather = result;
      _lastFetchedAt = DateTime.now();
      _errorMessage = null;
    } on WeatherServiceException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage =
          'Gagal memuat informasi cuaca saat ini. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Aksi coba lagi untuk memuat ulang cuaca pada lokasi terakhir.
  Future<void> retry() {
    return fetchWeather(
      cityName: _cityName,
      lat: _lat,
      lon: _lon,
      forceRefresh: true,
    );
  }

  /// Mencari kota menggunakan Open-Meteo Geocoding API.
  Future<void> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      clearSearch();
      return;
    }

    _isSearchingCities = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _weatherService.searchCities(trimmed);
      _searchError = null;
    } on WeatherServiceException catch (e) {
      _searchResults = <CityLocation>[];
      _searchError = e.message;
    } catch (_) {
      _searchResults = <CityLocation>[];
      _searchError = 'Gagal mencari daftar kota. Silakan coba lagi.';
    } finally {
      _isSearchingCities = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = <CityLocation>[];
    _searchError = null;
    _isSearchingCities = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
