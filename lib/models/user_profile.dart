import '../core/constants/app_constants.dart';

/// Model data profil pengguna pada koleksi `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nama,
    required this.email,
    this.kota = AppConstants.defaultCity,
    this.lat = AppConstants.defaultLat,
    this.lon = AppConstants.defaultLon,
    this.nuansa = 'rose',
  });

  final String uid;
  final String nama;
  final String email;
  final String kota;
  final double? lat;
  final double? lon;
  final String nuansa;

  AppNuansa get appNuansa => AppNuansa.fromKey(nuansa);

  factory UserProfile.fromMap(Map<String, dynamic> map, {String? uid}) {
    final rawNuansa = map['nuansa'] as String?;
    return UserProfile(
      uid: uid ?? (map['uid'] as String? ?? ''),
      nama: (map['nama'] as String? ?? '').trim(),
      email: (map['email'] as String? ?? '').trim(),
      kota: (map['kota'] as String? ?? AppConstants.defaultCity).trim(),
      lat: (map['lat'] as num?)?.toDouble(),
      lon: (map['lon'] as num?)?.toDouble(),
      nuansa: AppNuansa.fromKey(rawNuansa).key,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      UserProfile.fromMap(json);

  /// Peta data yang disimpan ke Firestore `users/{uid}`.
  /// Sesuai firestore.rules: hanya memuat field nama, email, kota, lat, lon, nuansa.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'nama': nama.trim(),
      'email': email.trim(),
      'kota': kota.trim(),
      'lat': lat,
      'lon': lon,
      'nuansa': AppNuansa.fromKey(nuansa).key,
    };
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        ...toMap(),
      };

  UserProfile copyWith({
    String? uid,
    String? nama,
    String? email,
    String? kota,
    double? lat,
    double? lon,
    bool clearCoordinates = false,
    String? nuansa,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      kota: kota ?? this.kota,
      lat: clearCoordinates ? null : (lat ?? this.lat),
      lon: clearCoordinates ? null : (lon ?? this.lon),
      nuansa: nuansa ?? this.nuansa,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile &&
        other.uid == uid &&
        other.nama == nama &&
        other.email == email &&
        other.kota == kota &&
        other.lat == lat &&
        other.lon == lon &&
        other.nuansa == nuansa;
  }

  @override
  int get hashCode => Object.hash(uid, nama, email, kota, lat, lon, nuansa);
}
