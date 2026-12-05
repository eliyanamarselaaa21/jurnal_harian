import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/date_formatter.dart';
import '../models/journal_entry.dart';
import '../models/weather_model.dart';
import '../services/firestore_service.dart';

/// Titik data harian untuk grafik tren mood pada halaman statistik.
class MoodTrendPoint {
  const MoodTrendPoint({
    required this.date,
    required this.averageMood,
    required this.entryCount,
  });

  final DateTime date;
  final double? averageMood;
  final int entryCount;
}

/// Provider untuk manajemen CRUD entri jurnal, pencarian, filter mood/tag,
/// serta perhitungan statistik suasana hati.
class JournalProvider extends ChangeNotifier {
  JournalProvider({required this._firestoreService});

  final FirestoreService _firestoreService;

  StreamSubscription<List<JournalEntry>>? _entriesSubscription;
  String? _currentUid;

  List<JournalEntry> _entries = <JournalEntry>[];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  String _searchQuery = '';
  int? _selectedMood;
  String? _selectedTag;

  List<JournalEntry> get allEntries => List<JournalEntry>.unmodifiable(_entries);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get selectedMood => _selectedMood;
  String? get selectedTag => _selectedTag;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedMood != null ||
      (_selectedTag != null && _selectedTag!.trim().isNotEmpty);

  /// Daftar entri yang sudah disaring berdasarkan kata kunci judul/isi,
  /// filter mood, dan filter tag.
  List<JournalEntry> get filteredEntries {
    final query = _searchQuery.trim().toLowerCase();
    final tagFilter = _selectedTag?.trim().toLowerCase();

    return _entries.where((entry) {
      if (_selectedMood != null && entry.mood != _selectedMood) {
        return false;
      }

      if (tagFilter != null && tagFilter.isNotEmpty) {
        final hasTag = entry.tag.any((t) => t.toLowerCase() == tagFilter);
        if (!hasTag) return false;
      }

      if (query.isNotEmpty) {
        final inTitle = entry.judul.toLowerCase().contains(query);
        final inBody = entry.isi.toLowerCase().contains(query);
        final inTags = entry.tag.any((t) => t.toLowerCase().contains(query));
        if (!inTitle && !inBody && !inTags) return false;
      }

      return true;
    }).toList();
  }

  /// Daftar unik seluruh tag yang ada pada entri pengguna, terurut alfabetis.
  List<String> get availableTags {
    final tags = <String>{};
    for (final entry in _entries) {
      for (final tag in entry.tag) {
        final clean = tag.trim();
        if (clean.isNotEmpty) tags.add(clean);
      }
    }
    final list = tags.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  int get totalEntries => _entries.length;

  /// Rata-rata skor mood dari seluruh entri (0.0 jika belum ada entri).
  double get averageMood {
    if (_entries.isEmpty) return 0.0;
    final sum = _entries.fold<int>(0, (total, entry) => total + entry.mood);
    return sum / _entries.length;
  }

  /// Distribusi jumlah entri untuk setiap level mood (1..5).
  Map<int, int> get moodDistribution {
    final counts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final entry in _entries) {
      final level = entry.mood.clamp(1, 5);
      counts[level] = (counts[level] ?? 0) + 1;
    }
    return counts;
  }

  /// Mood yang paling sering muncul pada seluruh entri (null jika kosong).
  int? get dominantMood {
    if (_entries.isEmpty) return null;
    final dist = moodDistribution;
    var bestMood = 3;
    var bestCount = -1;
    for (var level = 1; level <= 5; level++) {
      final count = dist[level] ?? 0;
      if (count >= bestCount && count > 0) {
        bestCount = count;
        bestMood = level;
      }
    }
    return bestCount > 0 ? bestMood : null;
  }

  /// Menghitung jumlah hari beruntun pengguna menulis jurnal hingga hari ini
  /// atau kemarin.
  int get currentStreakDays {
    if (_entries.isEmpty) return 0;

    final daysWithEntry = <DateTime>{};
    for (final entry in _entries) {
      final local = entry.tanggal.toLocal();
      daysWithEntry.add(DateTime(local.year, local.month, local.day));
    }

    final now = DateTime.now().toLocal();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!daysWithEntry.contains(cursor)) {
      final yesterday = cursor.subtract(const Duration(days: 1));
      if (!daysWithEntry.contains(yesterday)) {
        return 0;
      }
      cursor = yesterday;
    }

    var streak = 0;
    while (daysWithEntry.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Mengembalikan tren rata-rata mood harian selama [days] hari terakhir.
  List<MoodTrendPoint> getRecentMoodTrend({int days = 7}) {
    final now = DateTime.now().toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final result = <MoodTrendPoint>[];

    for (var offset = days - 1; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final matching = _entries.where(
        (entry) => DateFormatter.isSameDay(entry.tanggal, day),
      );
      final list = matching.toList();
      if (list.isEmpty) {
        result.add(MoodTrendPoint(date: day, averageMood: null, entryCount: 0));
      } else {
        final avg =
            list.fold<int>(0, (sum, item) => sum + item.mood) / list.length;
        result.add(
          MoodTrendPoint(date: day, averageMood: avg, entryCount: list.length),
        );
      }
    }

    return result;
  }

  /// Mengembalikan daftar tag paling sering dipakai beserta jumlahnya.
  List<MapEntry<String, int>> get topTags {
    final counts = <String, int>{};
    for (final entry in _entries) {
      for (final tag in entry.tag) {
        final clean = tag.trim();
        if (clean.isEmpty) continue;
        counts[clean] = (counts[clean] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.toLowerCase().compareTo(b.key.toLowerCase());
      });
    return sorted;
  }

  /// Menghubungkan atau memutuskan langganan Firestore berdasarkan UID aktif.
  void updateUser(String? uid) {
    if (_currentUid == uid) return;

    _currentUid = uid;
    _entriesSubscription?.cancel();
    _entriesSubscription = null;
    _entries = <JournalEntry>[];
    _errorMessage = null;
    _searchQuery = '';
    _selectedMood = null;
    _selectedTag = null;

    if (uid == null || uid.isEmpty) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _entriesSubscription = _firestoreService.watchEntries(uid).listen(
      (items) {
        _entries = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat catatan jurnal dari server.';
        notifyListeners();
      },
    );
  }

  /// Memuat ulang entri jurnal secara manual.
  Future<void> refresh() async {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _firestoreService.fetchEntries(uid);
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat ulang catatan jurnal.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  JournalEntry? findById(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedMood(int? mood) {
    if (_selectedMood == mood) return;
    _selectedMood = mood;
    notifyListeners();
  }

  void setSelectedTag(String? tag) {
    final normalized = (tag != null && tag.trim().isEmpty) ? null : tag;
    if (_selectedTag == normalized) return;
    _selectedTag = normalized;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedMood = null;
    _selectedTag = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Membuat dan menyimpan entri jurnal baru ke Firestore.
  Future<JournalEntry?> createEntry({
    required String judul,
    required String isi,
    required int mood,
    required List<String> tag,
    required DateTime tanggal,
    WeatherInfo? cuaca,
  }) async {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) {
      _errorMessage = 'Silakan masuk terlebih dahulu untuk menyimpan jurnal.';
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final newEntry = JournalEntry(
        id: '',
        judul: judul.trim(),
        isi: isi.trim(),
        mood: mood.clamp(1, 5),
        tag: _normalizeTags(tag),
        tanggal: tanggal,
        cuaca: cuaca,
        createdAt: now,
        updatedAt: now,
      );

      final saved = await _firestoreService.addEntry(uid, newEntry);
      return saved;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Gagal menyimpan catatan jurnal.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Memperbarui entri jurnal yang sudah ada di Firestore.
  Future<bool> updateEntry(JournalEntry entry) async {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) {
      _errorMessage = 'Silakan masuk terlebih dahulu untuk mengubah jurnal.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prepared = entry.copyWith(
        judul: entry.judul.trim(),
        isi: entry.isi.trim(),
        mood: entry.mood.clamp(1, 5),
        tag: _normalizeTags(entry.tag),
        updatedAt: DateTime.now(),
      );
      await _firestoreService.updateEntry(uid, prepared);
      return true;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal memperbarui catatan jurnal.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Menghapus satu entri jurnal dari Firestore.
  Future<bool> deleteEntry(String entryId) async {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) {
      _errorMessage = 'Silakan masuk terlebih dahulu untuk menghapus jurnal.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firestoreService.deleteEntry(uid, entryId);
      return true;
    } on FirestoreServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal menghapus catatan jurnal.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  List<String> _normalizeTags(List<String> tags) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in tags) {
      final clean = item.trim();
      if (clean.isEmpty) continue;
      final lower = clean.toLowerCase();
      if (seen.add(lower)) {
        result.add(clean);
      }
      if (result.length >= 15) break;
    }
    return result;
  }

  @override
  void dispose() {
    _entriesSubscription?.cancel();
    super.dispose();
  }
}
