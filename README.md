# Jurnal Harian — Aplikasi Catatan Pribadi & Pelacak Suasana Hati

Aplikasi multiplatform (**Android & Web**) berbasis Flutter untuk mencatat refleksi harian, memantau suasana hati (*mood tracker*), serta merekam kondisi cuaca terkini secara otomatis. Proyek ini disusun sebagai Proyek Akhir **Modul 10 — Pemrograman Multiplatform**.

---

## Identitas Pembuat
- **Nama:** Eliyana Marsela Cikmura
- **NIM:** 20240810085
- **Kelas / Program Studi:** TINFC-2024-04 / Teknik Informatika
- **Universitas:** Universitas Kuningan

---

## Tujuan & Target Pengguna
- **Tujuan:** Menyediakan ruang pencatatan harian yang aman, privat, dan nyaman untuk mendokumentasikan cerita keseharian sekaligus memantau pola emosi dari waktu ke waktu.
- **Target Pengguna:** Mahasiswa dan individu yang ingin membangun kebiasaan *journaling* serta menjaga kesadaran kesehatan emosional.

---

## Fitur Utama
1. **Autentikasi Lengkap (Firebase Auth):** Registrasi akun baru, Login, Lupa Kata Sandi (*reset email*), Ganti Kata Sandi dengan re-autentikasi, Logout, serta Hapus Akun beserta seluruh data terkait.
2. **Manajemen Jurnal (CRUD Cloud Firestore):** Membuat, membaca daftar & detail entri, memperbarui, dan menghapus catatan jurnal secara *real-time* yang tersimpan khusus per pengguna (`users/{uid}/entries/{id}`).
3. **Pencarian & Filter Cerdas:** Mencari jurnal berdasarkan kata kunci judul/isi serta menyaring berdasarkan skala mood (1–5) dan tag.
4. **Integrasi API Publik (Open-Meteo):** Pencarian kota (*Geocoding API*) dan informasi suhu serta kondisi cuaca saat ini (*Current Weather API*) lengkap dengan *shimmer loading* dan penanganan error.
5. **Statistik Suasana Hati (`fl_chart`):** Visualisasi tren mood harian, distribusi frekuensi mood, rata-rata mood, dan *streak* konsistensi menulis.
6. **Personalisasi & UI Responsif:** Mendukung 4 pilihan nuansa warna (*Dusty Rose*, *Lavender*, *Sage*, *Ocean*), *Dark Mode*, serta tata letak adaptif (`NavigationBar` pada layar `< 600 px` dan `NavigationRail` pada layar `>= 600 px`).

---

## Teknologi yang Digunakan
- **Framework:** Flutter (Material 3) — target Android & Web
- **Backend & Database:** Firebase Authentication & Cloud Firestore (dilengkapi `firestore.rules`)
- **State Management & Navigasi:** `provider` & `go_router` (*auth guard*)
- **API Publik:** Open-Meteo API (`http`)
- **UI & Visualisasi:** `google_fonts` (*Playfair Display* & *Poppins*), `fl_chart`, `flutter_animate`, `shimmer`, `shared_preferences`

---

## Cara Menjalankan Proyek
1. Pastikan **Flutter SDK** terpasang di perangkat.
2. Clone repositori ini dan masuk ke folder proyek:
   ```bash
   git clone (https://github.com/eliyanamarselaaa21/jurnal_harian.git)
   cd jurnal_harian

   ---

   **## Link Aplikasi Online (Live Web)** 
- **Firebase Hosting:** https://jurnal-harian-4f62b.web.app 
