import 'package:cloud_firestore/cloud_firestore.dart';

import 'weather_model.dart';

/// Model data entri jurnal pada subkoleksi `users/{uid}/entries/{id}`.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.judul,
    required this.isi,
    required this.mood,
    required this.tag,
    required this.tanggal,
    this.cuaca,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String judul;
  final String isi;
  final int mood;
  final List<String> tag;
  final DateTime tanggal;
  final WeatherInfo? cuaca;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory JournalEntry.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawTags = map['tag'];
    final parsedTags = rawTags is Iterable
        ? rawTags
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList()
        : <String>[];

    final rawWeather = map['cuaca'];
    final parsedWeather = rawWeather is Map<String, dynamic>
        ? WeatherInfo.fromMap(rawWeather)
        : (rawWeather is Map
            ? WeatherInfo.fromMap(Map<String, dynamic>.from(rawWeather))
            : null);

    final rawMood = (map['mood'] as num?)?.toInt() ?? 3;

    return JournalEntry(
      id: id ?? (map['id'] as String? ?? ''),
      judul: (map['judul'] as String? ?? '').trim(),
      isi: (map['isi'] as String? ?? '').trim(),
      mood: rawMood.clamp(1, 5),
      tag: parsedTags,
      tanggal: _parseDateTime(map['tanggal']) ?? DateTime.now(),
      cuaca: parsedWeather,
      createdAt: _parseDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updatedAt']) ?? DateTime.now(),
    );
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) =>
      JournalEntry.fromMap(json);

  /// Peta data untuk disimpan ke Firestore (`Timestamp` sesuai firestore.rules).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'judul': judul.trim(),
      'isi': isi.trim(),
      'mood': mood.clamp(1, 5),
      'tag': tag.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      'tanggal': Timestamp.fromDate(tanggal),
      'cuaca': cuaca?.toMap(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Peta JSON standar (menggunakan ISO-8601 string untuk tanggal).
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'judul': judul.trim(),
      'isi': isi.trim(),
      'mood': mood.clamp(1, 5),
      'tag': tag,
      'tanggal': tanggal.toIso8601String(),
      'cuaca': cuaca?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  JournalEntry copyWith({
    String? id,
    String? judul,
    String? isi,
    int? mood,
    List<String>? tag,
    DateTime? tanggal,
    WeatherInfo? cuaca,
    bool clearCuaca = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      mood: mood ?? this.mood,
      tag: tag ?? this.tag,
      tanggal: tanggal ?? this.tanggal,
      cuaca: clearCuaca ? null : (cuaca ?? this.cuaca),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! JournalEntry) return false;
    return other.id == id &&
        other.judul == judul &&
        other.isi == isi &&
        other.mood == mood &&
        _listEquals(other.tag, tag) &&
        other.tanggal == tanggal &&
        other.cuaca == cuaca &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        judul,
        isi,
        mood,
        Object.hashAll(tag),
        tanggal,
        cuaca,
        createdAt,
        updatedAt,
      );

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
