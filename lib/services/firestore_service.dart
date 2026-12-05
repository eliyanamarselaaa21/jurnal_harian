import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/journal_entry.dart';
import '../models/user_profile.dart';

/// Pengecualian operasi Firestore dengan pesan ramah pengguna berbahasa Indonesia.
class FirestoreServiceException implements Exception {
  const FirestoreServiceException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Layanan CRUD Firestore untuk profil pengguna (`users/{uid}`) dan
/// subkoleksi entri jurnal (`users/{uid}/entries/{id}`).
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const int _batchDeleteLimit = 450;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _entriesCol(String uid) =>
      _userDoc(uid).collection('entries');

  /// Mengambil profil pengguna sekali dari `users/{uid}`.
  Future<UserProfile?> fetchUserProfile(String uid) async {
    try {
      final snapshot = await _userDoc(uid).get();
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      return UserProfile.fromMap(data, uid: snapshot.id);
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal memuat profil pengguna.',
      );
    }
  }

  /// Memantau perubahan profil pengguna secara real-time.
  Stream<UserProfile?> watchUserProfile(String uid) {
    return _userDoc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      return UserProfile.fromMap(data, uid: snapshot.id);
    });
  }

  /// Menyimpan atau memperbarui profil lengkap pada `users/{uid}`.
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      await _userDoc(profile.uid).set(profile.toMap());
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal menyimpan profil pengguna.',
      );
    }
  }

  /// Memperbarui nuansa tema pada profil Firestore jika dokumen profil tersedia.
  Future<void> updateUserNuansa(String uid, AppNuansa nuansa) async {
    try {
      final docRef = _userDoc(uid);
      final snapshot = await docRef.get();
      if (!snapshot.exists) return;
      await docRef.update(<String, dynamic>{'nuansa': nuansa.key});
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal menyinkronkan tema ke profil.',
      );
    }
  }

  /// Memantau daftar entri jurnal secara real-time, terurut dari tanggal terbaru.
  Stream<List<JournalEntry>> watchEntries(String uid) {
    return _entriesCol(uid)
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map((snapshot) => _mapAndSortEntries(snapshot.docs));
  }

  /// Mengambil seluruh entri jurnal sekali, terurut dari tanggal terbaru.
  Future<List<JournalEntry>> fetchEntries(String uid) async {
    try {
      final snapshot =
          await _entriesCol(uid).orderBy('tanggal', descending: true).get();
      return _mapAndSortEntries(snapshot.docs);
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal memuat daftar catatan jurnal.',
      );
    }
  }

  /// Menambahkan entri jurnal baru ke `users/{uid}/entries/{id}`.
  Future<JournalEntry> addEntry(String uid, JournalEntry entry) async {
    try {
      final docRef = _entriesCol(uid).doc();
      final now = DateTime.now();
      final prepared = entry.copyWith(
        id: docRef.id,
        createdAt: now,
        updatedAt: now,
      );
      await docRef.set(prepared.toMap());
      return prepared;
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal menyimpan catatan jurnal baru.',
      );
    }
  }

  /// Memperbarui entri jurnal yang sudah ada pada `users/{uid}/entries/{id}`.
  Future<JournalEntry> updateEntry(String uid, JournalEntry entry) async {
    if (entry.id.trim().isEmpty) {
      throw const FirestoreServiceException(
        'ID catatan tidak valid untuk diperbarui.',
      );
    }
    try {
      final prepared = entry.copyWith(updatedAt: DateTime.now());
      await _entriesCol(uid).doc(prepared.id).set(prepared.toMap());
      return prepared;
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal memperbarui catatan jurnal.',
      );
    }
  }

  /// Menghapus satu entri jurnal pada `users/{uid}/entries/{entryId}`.
  Future<void> deleteEntry(String uid, String entryId) async {
    try {
      await _entriesCol(uid).doc(entryId).delete();
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal menghapus catatan jurnal.',
      );
    }
  }

  /// Menghapus seluruh dokumen entri pada `users/{uid}/entries` dan dokumen
  /// profil `users/{uid}` saat pengguna menghapus akun.
  Future<void> deleteAllUserData(String uid) async {
    try {
      final entriesSnapshot = await _entriesCol(uid).get();
      final docs = entriesSnapshot.docs;

      for (var i = 0; i < docs.length; i += _batchDeleteLimit) {
        final end = (i + _batchDeleteLimit < docs.length)
            ? i + _batchDeleteLimit
            : docs.length;
        final batch = _firestore.batch();
        for (var j = i; j < end; j++) {
          batch.delete(docs[j].reference);
        }
        await batch.commit();
      }

      await _userDoc(uid).delete();
    } on FirebaseException catch (e) {
      throw FirestoreServiceException(_mapFirestoreError(e), code: e.code);
    } catch (_) {
      throw const FirestoreServiceException(
        'Gagal menghapus seluruh data akun dari server.',
      );
    }
  }

  List<JournalEntry> _mapAndSortEntries(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final entries = docs
        .map((doc) => JournalEntry.fromMap(doc.data(), id: doc.id))
        .toList();

    entries.sort((a, b) {
      final byDate = b.tanggal.compareTo(a.tanggal);
      if (byDate != 0) return byDate;
      return b.createdAt.compareTo(a.createdAt);
    });
    return entries;
  }

  static String _mapFirestoreError(FirebaseException exception) {
    switch (exception.code) {
      case 'permission-denied':
        return 'Akses ditolak. Pastikan Anda masuk dengan akun yang sesuai.';
      case 'unavailable':
        return 'Layanan database sedang tidak terjangkau. Periksa koneksi internet Anda.';
      case 'deadline-exceeded':
        return 'Permintaan ke database melebihi batas waktu. Silakan coba lagi.';
      case 'not-found':
        return 'Data yang diminta tidak ditemukan.';
      case 'invalid-argument':
        return 'Data yang dikirim belum memenuhi format yang diizinkan.';
      default:
        return 'Terjadi kendala saat mengakses data. Silakan coba lagi.';
    }
  }
}
