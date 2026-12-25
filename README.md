# Pemrograman Mobile — JTI Polinema

Dokumentasi praktikum mingguan mata kuliah Pemrograman Mobile, Jurusan Teknologi
Informasi, Politeknik Negeri Malang. Semua proyek dikerjakan dengan Flutter SDK
dan bahasa Dart.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Progress](https://img.shields.io/badge/progres-minggu%201--15%20dari%2016-informational)]()

## Identitas

| | |
|---|---|
| Nama | Muhammad Firman Aditiasmara |
| Program Studi | D4 Teknik Informatika |
| Jurusan | Teknologi Informasi |
| Institusi | Politeknik Negeri Malang |

## Progres Modul

| Minggu | Topik | Status | Direktori |
| :---: | :--- | :---: | :--- |
| 01 | Mobile Development Ecosystem & Flutter Refresh | Selesai | [`01-...`](./01-week-1-mobile-development-ecosystem-flutter-refresh/) |
| 02 | Declarative UI & Responsive Design | Selesai | [`02-...`](./02-week-2-declarative-ui-responsive-design/) |
| 03 | Navigation & State Management (Riverpod) | Selesai | [`03-...`](./03-week-3-navigation-state-management/) |
| 04 | Networking & REST API | Selesai | [`04-...`](./04-week-4-networking-rest-api/) |
| 05 | Local Storage & Offline-First | Selesai | [`05-...`](./05-week-5-local-storage-offline-first/) |
| 06 | Authentication, Security & FCM | Selesai | [`06-...`](./06-week-6-authentication-security-fcm/) |
| 07 | Clean Architecture | Selesai | [`07-...`](./07-week-7-clean-architecture/) |
| 08 | Mid Project Review & Code Review | Menunggu peer review | [`08-...`](./08-week-8-mid-project-review/) |
| 09 | AI-assisted Development / Vibe Coding | Dalam pengerjaan | [`09-...`](./09-week-9-ai-assisted-development/) |
| 10 | AI Feature Integration | Dalam pengerjaan | [`10-...`](./10-week-10-ai-feature-integration/) |
| 11 | Performance Optimization | Dalam pengerjaan | [`11-...`](./11-week-11-performance-optimization/) |
| 12 | Testing & Quality Assurance | Dalam pengerjaan | [`12-...`](./12-week-12-testing-quality-assurance/) |
| 13 | CI/CD & Automation | Dalam pengerjaan | [`13-...`](./13-week-13-ci-cd-automation/) |
| 14 | Deployment & Monitoring | Dalam pengerjaan | [`14-...`](./14-week-14-deployment-monitoring/) |
| 15 | Secure Mobile Development | Dalam pengerjaan | [`15-...`](./15-week-15-secure-mobile-development/) |
| 16 | Final Project Expo | Belum mulai | [`16-...`](./16-week-16-final-project-expo/) |

## Minggu yang Sudah Selesai

### Minggu 1 — Ekosistem Mobile & Flutter Refresh
- `flutter doctor` bersih untuk target Android dan `flutter devices` mendeteksi
  emulator/perangkat.
- Latihan mandiri: fungsi `hitungLuasPersegiPanjang`, kelas `Profil` dengan
  penanganan email kosong.
- Mini assignment: aplikasi profil mahasiswa dengan NIM dan satu informasi
  tambahan memakai widget dasar.
- Catatan: perbedaan hot reload dan hot restart.

Detail: [`01-.../README.md`](./01-week-1-mobile-development-ecosystem-flutter-refresh/README.md)

### Minggu 2 — Declarative UI & Responsive Design
- Halaman Academic Overview: header profil dan empat kartu informasi
  (Assignments, Attendance, GPA, Current Week).
- Layout responsif dengan `LayoutBuilder`: satu kolom di layar sempit, dua kolom
  di layar lebar.
- Light/dark theme lewat `CupertinoSwitch`, dilengkapi label `Semantics`.
- Widget test untuk tampilan responsif.

Detail: [`02-.../README.md`](./02-week-2-declarative-ui-responsive-design/README.md)

### Minggu 3 — Navigation & State Management
- Navigasi multi-halaman dengan GoRouter: `/`, `/produk`, `/stats`, dan rute
  detail dengan path parameter.
- State management Riverpod: `Notifier` untuk daftar tugas, provider turunan
  untuk filter (Semua, Aktif, Selesai).
- Penanganan `AsyncValue` untuk kondisi loading, error (tombol Coba lagi),
  success, dan empty.
- Enam test lulus dan `dart analyze` bersih.

Detail: [`03-.../README.md`](./03-week-3-navigation-state-management/README.md)

### Minggu 4 — Networking & REST API
- Klien HTTP terpusat `dio` (base URL, timeout 10 detik, interceptor) dan model
  `Post`/`Comment` dengan `fromJson` aman null.
- Repository pattern: UI hanya membaca provider, tidak pernah memanggil Dio
  langsung.
- Empat state UI: loading, error (+ tombol Coba lagi), empty, dan success.
- Pagination infinite scroll 10 item per halaman dengan guard request ganda.
- Halaman detail `/post/:id` dengan GoRouter dan daftar komentar.
- `dart analyze` bersih dan 10 test lulus (unit, provider palsu, widget).

Detail: [`04-.../README.md`](./04-week-4-networking-rest-api/README.md)

### Minggu 5 — Local Storage & Offline-First
- Preferensi tema gelap/terang + waktu terakhir dibuka dengan
  `SharedPreferences` melalui `PrefsRepository`.
- CRUD catatan persisten dengan SQLite (`sqflite`) melalui `NoteRepository` +
  Riverpod, diurutkan `updated_at` terbaru.
- Pola offline-first: cache-first read (`cached_posts`), dirty flag, dan
  `syncNotes` dengan aturan konflik last-write-wins.
- Halaman detail `/note/:id` dengan GoRouter membaca dari repository lokal.
- `dart analyze` bersih dan 7 test lulus (model, provider palsu, widget).

Detail: [`05-.../README.md`](./05-week-5-local-storage-offline-first/README.md)

### Minggu 6 — Authentication, Security & FCM
- Token access/refresh disimpan di `flutter_secure_storage` (bukan
  SharedPreferences) melalui `TokenStore`, dan Dio otomatis refresh sekali saat
  401 lalu retry; refresh mati memaksa login ulang.
- Guard route GoRouter: belum login selalu diarahkan ke `/login`.
- Siklus hidup FCM: minta izin, `getToken`, `onTokenRefresh` yang dikirim ke
  `POST /devices`, dan langganan topik `pengumuman-kampus`.
- Notifikasi gabungan `notification + data`; klik dari foreground, background,
  dan terminated semuanya masuk ke `/pengumuman/:id`.
- Halaman Debug menampilkan token terpotong, rotasi token, dan simulasi tiap
  app state.
- `dart analyze` bersih dan 20 test lulus (parsing rute, masking token,
  repository auth, status login).

Detail: [`06-.../README.md`](./06-week-6-authentication-security-fcm/README.md)

### Minggu 7 — Clean Architecture
- Refactor project Minggu 5 menjadi struktur **feature-first**: `lib/features/{notes,posts,settings}/{domain,data,presentation}`.
- Tiga lapisan terpisah dengan dependency rule mengarah ke dalam; `domain` dan `core` bebas import Flutter/Dio/SQLite (dibuktikan tiga grep sterilitas, nol hasil).
- Interface repository di `domain`, implementasi di `data`, mapping hanya di `model` (`toMap/fromMap/toEntity`).
- Use case di `domain` (`GetNotes`, `AddNote`, `SyncNotes`, dst.) diuji dengan repository palsu tanpa SQLite/Dio.
- Exception mentah dipetakan ke `Failure` yang ramah pengguna sebelum mencapai UI.
- `flutter analyze` bersih dan 10 test lulus (use case, model, widget).

Detail: [`07-.../README.md`](./07-week-7-clean-architecture/README.md)

### Minggu 8 — Mid Project Review & Code Review
- Audit riwayat Git: 33 commit semuanya langsung ke `main`; tabel perbaikan
  pesan commit (before/after) di `08-.../docs/review-checklist.md`.
- Alur GitFlow pertama kali: branch `develop`, tiga PR kecil dengan template
  (Masalah / Solusi / Cara uji / Screenshot) yang di-review lalu di-merge.
- Perbaikan hasil review: validasi judul kosong pindah ke use case `AddNote`
  (domain), gagal simpan tampil sebagai SnackBar, dialog dibuat StatefulWidget
  agar controller tidak dipakai setelah di-dispose. Tambah 5 test (3 unit + 2
  widget), total 15 lulus.
- AI review challenge: 5 temuan AI diverifikasi — 3 diterima dengan bukti
  (grep/test/commit), 2 ditolak dengan alasan teknis; tercatat di
  `08-.../docs/ai-review-vs-keputusan.md`.
- Proyek Minggu 7 kini bisa di-build dari clone baru (pubspec tidak lagi
  di-ignore) dan punya CI GitHub Actions (format + analyze + test per PR).

Detail: [`08-.../README.md`](./08-week-8-mid-project-review/README.md)

### Minggu 9 — AI-Assisted Development / Vibe Coding
- Aplikasi Minggu 7 disalin ke `09-week-9-ai-assisted-development/` agar sumber
  lama tetap tidak berubah.
- Fitur pencarian judul catatan dengan empty state: case-insensitive, query
  kosong/spasi tanpa filter, dan tombol Hapus pencarian.
- Siklus AI lengkap didokumentasikan: prompt 5 slot, output awal, verifikasi,
  red test, refactor ke `SearchNotes` di domain, dan AI review.
- Verifikasi lokal: `flutter analyze` 0 issue, format 38 file bersih, dan 22 test
  lulus.

Detail: [`09-.../README.md`](./09-week-9-ai-assisted-development/README.md)

### Minggu 10 — Integrasi Fitur AI
- Aplikasi Week 9 disalin ke folder Week 10 tanpa mengubah sumber Week 9.
- Fitur **Asisten Catatan** berbasis Gemini Chat dengan streaming response,
  secure storage untuk API key, dan fallback saat layanan AI gagal.
- Verifikasi lokal: `flutter analyze` 0 issue, format 45 file bersih, dan 27 test
  lulus. APK debug juga berhasil dibangun.

Detail: [`10-.../README.md`](./10-week-10-ai-feature-integration/README.md)

### Minggu 11 — Optimasi Performa
- Aplikasi Week 10 disalin ke folder Week 11 tanpa mengubah sumber Week 10.
- Optimasi rebuild chat dengan Riverpod selector, `RepaintBoundary`, batas history
  12 pesan, single-flight request posts, dan isolasi paint daftar catatan.
- Verifikasi lokal: `flutter analyze` 0 issue, format 46 file bersih, dan 29 test
  lulus.

Detail: [`11-.../README.md`](./11-week-11-performance-optimization/README.md)

### Minggu 12 — Testing dan Quality Assurance
- Aplikasi Week 11 disalin ke folder Week 12 tanpa mengubah project sumber.
- Unit test, widget test, fake repository, integration test, dan coverage report
  ditambahkan untuk alur tambah lalu cari catatan.
- Verifikasi lokal: `flutter analyze` 0 issue, format 48 file bersih, 29 test
  lulus, dan integration test berhasil menghasilkan screenshot otomatis.

Detail: [`12-.../README.md`](./12-week-12-testing-quality-assurance/README.md)

### Minggu 13 — CI/CD dan Otomatisasi
- Aplikasi Week 12 disalin ke folder Week 13 tanpa mengubah sumber Week 12.
- Workflow GitHub Actions menjalankan format, analyze, coverage test, build APK,
  build AAB, dan upload artifact `android-builds`.
- Version project dinaikkan ke `1.1.0+2`; permission workflow dibatasi read-only
  dan concurrency membatalkan run lama.

Detail: [`13-.../README.md`](./13-week-13-ci-cd-automation/README.md)

### Minggu 14 — Deployment dan Monitoring
- Aplikasi Week 13 disalin ke folder Week 14 tanpa mengubah project sumber.
- Kandidat beta dinaikkan ke versi `1.1.0+3` dan workflow release candidate
  membangun AAB serta menyimpan artifact `week14-beta-aab`.
- Release report mendokumentasikan distribusi, perangkat beta, monitoring,
  Crashlytics/Analytics, dan batasan akses layanan.

Detail: [`14-.../README.md`](./14-week-14-deployment-monitoring/README.md)

### Minggu 15 — Secure Mobile Development
- Aplikasi Week 14 disalin ke folder Week 15 tanpa mengubah project sumber.
- Security review dengan OWASP Mobile Top 10: 10 temuan, 7 diperbaiki.
- Hardening pada API key, pesan error, jaringan, backup, izin, dan obfuscation.
- Threat model, risk register, dan workflow pemeriksaan keamanan.

Detail: [`15-.../README.md`](./15-week-15-secure-mobile-development/README.md)

## Cara Menjalankan

1. Cek kesiapan environment:
   ```bash
   flutter doctor
   ```
2. Masuk ke direktori proyek minggu yang dituju (contoh minggu 3):
   ```bash
   cd 03-week-3-navigation-state-management/week3_todo
   ```
3. Pasang dependensi lalu jalankan:
   ```bash
   flutter pub get
   flutter run
   ```

## Referensi

- Modul Praktikum: [Codelabs Pemrograman Mobile JTI Polinema](https://jti-polinema.github.io/flutter-codelab/)
- [Dokumentasi Flutter](https://docs.flutter.dev/) · [Panduan Dart](https://dart.dev/guides) · [Riverpod](https://riverpod.dev/docs)

---
