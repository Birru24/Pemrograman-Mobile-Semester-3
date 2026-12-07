# BOT CERDAS

Aplikasi chatbot sederhana berbasis Flutter.
Repository ini dibuat **hanya untuk keperluan tugas** mata kuliah Pemrograman Mobile.

## Cara Membuka

### Prasyarat
- Flutter SDK
- PHP
- Google Chrome atau emulator Android

### 1. Jalankan server API
Buka terminal di folder `abot`, lalu jalankan:
```bash
php -S 0.0.0.0:8080
```
Biarkan terminal ini tetap terbuka.

### 2. Jalankan aplikasi Flutter
Buka terminal baru di folder project ini, lalu jalankan:
```bash
flutter pub get
flutter run -d chrome
```
Untuk emulator Android, nyalakan emulator terlebih dahulu lalu jalankan `flutter run`.

### 3. Mulai chat
Ketik pesan di kolom bawah, lalu tekan tombol kirim. Balasan bot akan muncul sebagai bubble kuning.

> **Catatan:** Port server di `lib/main.dart` harus sama dengan port PHP (`8080`).

## Anggota Kelompok

| No | Nama | NIM |
|----|------|-----|
| 1 | Quhadja Afafa Birru Auliya | 25.11.6301 |
| 2 | Muhammad Alexandria Muzis | 25.11.6302 |
| 3 | Cokrowijoyo Maspeke | 25.11.6310 |
| 4 | Muchammad Nurul Huda | 25.11.6305 |
| 5 | Yusuf Annafimusyaffa Hibatullah | 25.11.6312 |
| 6 | Renaldy Farros Firmansyah | 25.11.6338 |
