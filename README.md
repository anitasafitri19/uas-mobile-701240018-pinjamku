# PINJAMKU - Aplikasi Penyewaan Perlengkapan Kuliah Mahasiswa

## Identitas
- Nama: Anita Safitri
- NIM: 701240018
- Kelas: SI 5C

## Deskripsi
PinjamKu adalah aplikasi penyewaan perlengkapan kuliah. Aplikasi ini membantu mahasiswa yang membutuhkan perlengkapan kuliah untuk sementara tanpa harus membelinya.

## Unduhan
- APK: https://github.com/anitasafitri19/uas-mobile-701240018-pinjamku/releases/tag/v1.0.0
- Video: https://youtu.be/Wprzr1Lw87o

Flutter + Dart, SQLite, SharedPreferences, Image Picker, Date Picker.

## Menjalankan dan build APK

Butuh Flutter SDK stable terbaru (template Android memakai Gradle 9.5.0, AGP 9.3.1,
Kotlin 2.4.20), Android SDK, dan JDK 17 atau lebih baru.

```bash
cd pinjamku
flutter pub get
flutter run                  # uji di HP/emulator
flutter build apk --release  # hasil: build/app/outputs/flutter-apk/app-release.apk
```

Jalankan `flutter pub get` dulu sebelum membuka folder `android` di Android Studio,
karena `android/local.properties` dibuat oleh Flutter.

- Application ID: `com.pinjamku.app`
- APK release ditandatangani dengan debug key: bisa dipasang untuk tugas/demo,
  tetapi untuk Play Store harus memakai keystore sendiri.
- iOS hanya bisa di-build di macOS dengan Xcode.
- Jika Flutter lama dan Gradle error: hapus folder `android`, lalu jalankan
  `flutter create . --project-name pinjamku --platforms=android`.

## Menjalankan di Chrome

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup   # cukup sekali, perlu internet
flutter run -d chrome --web-port=5000
```

Pakai port yang sama setiap kali, karena data tersimpan per alamat di browser.

## Akun

- Admin demo: `admin@pinjamku.id` / `admin123`
- Mahasiswa: daftar lewat halaman Registrasi

## Alur uji

1. Daftar sebagai mahasiswa, pilih barang, pilih tanggal, checkout.
2. Keluar, masuk sebagai admin, buka Profil > Kelola pesanan.
3. Ubah status: Menunggu > Disetujui > Sedang Disewa > Selesai.
4. Masuk lagi sebagai mahasiswa untuk melihat notifikasi dan riwayat.

## Aturan hitung

- Durasi = tanggal selesai - tanggal mulai + 1 (maksimal 30 hari).
- Subtotal = harga per hari x jumlah x durasi.
- Biaya layanan Rp2.000 per pesanan; barang dengan periode sama digabung.
- Harga barang di data awal hanya contoh, bisa diubah lewat Kelola barang.

## Batasan

- Semua data tersimpan di satu perangkat (belum ada server).
- Notifikasi pengembalian tampil di dalam aplikasi (dialog, lonceng, halaman
  Notifikasi), bukan notifikasi sistem saat aplikasi tertutup.
- Belum ada payment gateway. Pembayaran dikonfirmasi manual ke admin via WhatsApp
  0823-6104-6271, lalu admin mengubah status pesanan.

## Struktur

```
lib/
  main.dart, theme.dart, models.dart, db.dart, seed.dart,
  session.dart, utils.dart, widgets.dart
  pages/   halaman aplikasi
```
## Screenshot
<img src="screenshots/1.png" width="400"> <img src="screenshots/2.png" width="400">
<img src="screenshots/3.png" width="400"> <img src="screenshots/4.png" width="400">
<img src="screenshots/5.png" width="400">