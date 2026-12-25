# Security Review: Clean Notes

- Versi sebelum: `1.1.0+3` (Week 14)
- Versi sesudah: `1.1.1+4` (Week 15)
- Perangkat uji: Infinix X6833B, Android 14
- Tanggal: 26 Desember 2026

Semua key pada pengujian adalah nilai palsu `FAKE_KEY_FOR_TEST`. Hasil lengkap ada di
[`bukti-sebelum-sesudah.txt`](../screenshots/bukti-sebelum-sesudah.txt).

## Ringkasan temuan

| ID | Temuan | OWASP | Severity | Status |
|---|---|---|---|---|
| SEC-001 | API key Gemini dikirim lewat URL | M1 | **Tinggi** | Diperbaiki |
| SEC-002 | Isi catatan muncul di pesan error | M6 | Sedang | Diperbaiki |
| SEC-003 | Base URL HTTP diterima pada build release | M5 | Sedang | Diperbaiki |
| SEC-004 | Backup dan transfer data aplikasi terbuka | M8, M9 | Sedang | Diperbaiki |
| SEC-005 | Konfigurasi jaringan dan izin iklan belum dibatasi | M6, M8 | Rendah | Diperbaiki |
| SEC-006 | Simbol Dart terbaca di APK | M7 | Rendah | Diperbaiki |
| SEC-007 | Key klien Firebase ada di repositori publik | M1 | Rendah | Terbuka |
| SEC-008 | API key tidak bisa dihapus dari perangkat | M1 | Sedang | Diperbaiki |
| SEC-009 | Release ditandatangani dengan debug key | M7, M8 | **Tinggi** untuk rilis nyata | Terbuka |
| SEC-010 | Catatan tidak terenkripsi di SQLite | M9 | Sedang | Diterima |

## Detail temuan yang diperbaiki

### SEC-001: API key Gemini dikirim lewat URL

- **Bukti:** `gemini_chat_repository.dart` Week 14 membuat URL `...?alt=sse&key=<API key>`.
  Probe dengan key palsu menunjukkan key itu di URL permintaan.
- **Reproduksi:** simpan key, kirim pertanyaan, lalu periksa `request.url`.
- **Dampak:** URL sering tercatat di log proxy, log server, dan pesan error. Orang yang
  membacanya dapat memakai kuota milik pengguna.
- **Kemungkinan:** sedang.
- **Mitigasi:** key dikirim lewat header `x-goog-api-key`. Redirect dimatikan supaya header
  itu tidak terkirim ke host lain. Pesan mentah dari server tidak lagi ditampilkan.
- **Verifikasi:** `test/security_test.dart` memeriksa URL, header, redirect, dan enam
  respons error. Di HP, layanan menolak key palsu dan aplikasi menampilkan pesan yang aman.

### SEC-002: isi catatan muncul di pesan error

- **Bukti:** repository Week 14 memakai `'Gagal menyimpan catatan: $e'`. `toString()` dari
  `DatabaseException` memuat SQL beserta argumennya, yaitu judul dan isi catatan.
- **Reproduksi:** buat pembukaan database gagal dengan pesan berisi argumen SQL.
- **Dampak:** isi catatan terlihat di layar, screenshot, atau laporan bug.
- **Kemungkinan:** rendah, karena hanya terjadi saat database gagal.
- **Mitigasi:** pengguna menerima pesan umum. Log debug hanya mencatat tipe error.
- **Verifikasi:** test menjalankan keenam operasi repository dan memastikan pesannya tidak
  memuat isi catatan.

### SEC-003: base URL HTTP diterima pada build release

- **Bukti:** `--dart-define=API_BASE_URL=http://api.example.com` diterima tanpa peringatan.
- **Dampak:** salah konfigurasi saat build membuat lalu lintas dapat disadap.
- **Kemungkinan:** rendah.
- **Mitigasi:** `requireSecureBaseUrl` menolak selain HTTPS. HTTP hanya boleh ke komputer
  pengembang pada build debug. Pemeriksaan ada di Dart karena `dart:io` tidak mengikuti
  `usesCleartextTraffic` dan network security config Android.
- **Verifikasi:** enam URL tidak aman ditolak. Test lain menjalankan server TLS dengan
  sertifikat self-signed; koneksi gagal dan server tidak menerima permintaan apa pun.

### SEC-004: backup dan transfer data aplikasi terbuka

- **Bukti:** `dumpsys package` pada Week 14 menampilkan `ALLOW_BACKUP`.
- **Dampak:** database catatan dapat ikut ke backup atau perangkat lain. Data secure storage
  yang ikut dipulihkan juga tidak dapat didekripsi karena kuncinya tetap di Keystore lama.
- **Kemungkinan:** sedang, karena backup Android aktif secara bawaan.
- **Mitigasi:** `allowBackup="false"` dan `data_extraction_rules.xml`. File kedua diperlukan
  karena sejak Android 12 `allowBackup` saja tidak selalu menghentikan transfer antar perangkat.
- **Verifikasi:** flag `ALLOW_BACKUP` hilang di HP. Transfer ke perangkat lain tidak diuji.
- **Konsekuensi:** catatan hilang jika aplikasi dihapus atau HP diganti.

### SEC-005: konfigurasi jaringan dan izin iklan

- **Bukti:** manifest Week 14 tidak punya network security config. APK masih meminta
  `ACCESS_ADSERVICES_AD_ID` dan `ACCESS_ADSERVICES_ATTRIBUTION` dari Firebase Analytics.
- **Mitigasi:** cleartext ditolak untuk kode native, hanya CA sistem yang dipercaya, dan
  kedua izin dihapus.
- **Verifikasi:** `aapt2 dump` pada APK release, dan pemeriksaan yang sama di CI.
- **Komponen exported:** `MainActivity` diperlukan sebagai launcher. `ProfileInstallReceiver`
  dari AndroidX dilindungi izin `DUMP`. Komponen lain tidak diekspor.

### SEC-006: simbol Dart terbaca di APK

- **Bukti:** nama kelas dan path paket terbaca di `libapp.so` Week 14.
- **Mitigasi:** build release memakai `--obfuscate --split-debug-info=build/symbols`.
- **Verifikasi:** nama yang sama tidak ditemukan lagi. Daftar catatan, Posts, dan AI Chat tetap
  berjalan di HP setelah obfuscation.
- **Batas:** obfuscation bukan enkripsi. String seperti URL tetap terbaca. Folder simbol harus
  disimpan supaya stack trace Crashlytics dapat dibaca.

### SEC-008: API key tidak bisa dihapus dari perangkat

- **Bukti:** Week 14 hanya punya `saveApiKey`. Key baru hilang jika data aplikasi dihapus.
- **Dampak:** key tertinggal saat HP dipinjamkan atau dijual.
- **Mitigasi:** `ApiKeyStore` memisahkan simpan, baca, dan hapus. Dialog menampilkan
  **Hapus key** jika ada key, tetapi tidak pernah menampilkan nilainya.
- **Verifikasi:** setelah dihapus, `hasApiKey` bernilai salah dan tidak ada permintaan yang
  dikirim. Tombol hapus dan halaman Keamanan juga diuji di HP.
- **Batas:** menghapus key di HP tidak mencabutnya di Google. Pencabutan dilakukan di Google
  AI Studio.

## Temuan yang belum diperbaiki

- **SEC-007:** `google-services.json` memuat key klien Firebase. Key ini memang tertanam di
  setiap APK dan bukan rahasia, tetapi perlu dibatasi di Google Cloud Console untuk paket
  `com.adidtiasmara.cleannotes` dan sertifikatnya. Belum dikerjakan.
- **SEC-009:** build masih memakai debug key. Rilis ke Play Store ditahan sampai keystore
  produksi dibuat dan disimpan di luar repositori.
- **SEC-010:** lihat keputusan di [`risk-register.md`](risk-register.md).

## Pemeriksaan secret dan dependensi

- Pencarian pola Google API key dan private key di seluruh riwayat Git hanya menemukan key
  klien Firebase pada commit Week 14 (SEC-007).
- Pencarian `api_key|secret|password|token` di `lib` hanya menemukan nama variabel, komentar,
  dan nama kunci penyimpanan.
- Semua paket berasal dari pub.dev dan dikunci. `go_router` 16.3.0 tertinggal dari 18.2.1;
  versi lama dipertahankan karena naik versi mayor dapat mengubah navigasi dan bukan
  perbaikan keamanan yang diketahui.

## Demo penyimpanan di HP

API key palsu `FAKE_KEY_FOR_TEST` disimpan lewat aplikasi, lalu file dibaca dengan `run-as`
pada build debug milik sendiri.

```text
FlutterSharedPreferences.xml
  <string name="flutter.last_opened_at">2026-12-26T02:36:52.656143</string>

FlutterSecureStorage.xml
  <string name="..._ai_api_key">rOfnMXAnCpeR5CLT2kx1tFQe/w7pq/e1c1p/M3rPmtZ3vX+i9N2ESIpt39mp</string>
```

| Penyimpanan | Isi | Terbaca? |
|---|---|---|
| SharedPreferences | Waktu terakhir dibuka | Ya, teks biasa |
| Secure storage | API key palsu | Tidak, hanya ciphertext |
| SQLite | Catatan uji | Ya, sesuai risiko SEC-010 |

Setelah **Hapus key** ditekan, entri key hilang dari file. Pada build release, `run-as` ditolak
karena aplikasi tidak debuggable. Hasil lengkap: [`demo-penyimpanan.txt`](../screenshots/demo-penyimpanan.txt).

## Certificate pinning

Pinning **tidak diterapkan**. Modul melarang pinning domain pihak ketiga yang tidak
dikendalikan, sedangkan semua server aplikasi ini milik Google dan JSONPlaceholder. Jika
sertifikat mereka berganti, aplikasi akan berhenti berfungsi. Validasi sertifikat bawaan tetap
aktif dan jalur gagalnya diuji pada SEC-003.

## Privacy review

| Data | Klasifikasi | Lokasi | Retensi | Dikirim ke |
|---|---|---|---|---|
| Catatan | Konfidensial | SQLite | Sampai dihapus pengguna | Tidak dikirim |
| Cache Posts | Publik | SQLite | Sampai diperbarui | Tidak dikirim |
| Tema, waktu terakhir dibuka | Internal | SharedPreferences | Sampai aplikasi dihapus | Tidak dikirim |
| API key Gemini | Terbatas | Secure storage | Sampai dihapus pengguna | Google, untuk autentikasi |
| Percakapan AI | Konfidensial | Memori | Sampai aplikasi ditutup | Google Gemini |
| `beta_feedback_sent` | Internal | Firebase | Mengikuti pengaturan Firebase | Google Analytics |
| Crash dan info perangkat | Internal | Firebase | Mengikuti pengaturan Firebase | Crashlytics |

Analytics dan Crashlytics aktif tanpa pilihan untuk menolak. Ini masih terbuka sebagai R-05.

## AI Challenge

**Alat:** Claude Code. AI membaca kode proyek ini langsung, mencari temuan, dan membantu
menulis perbaikan. Tidak ada kredensial asli di dalam kode yang dibaca.

**Prompt:**

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, Dio, http, SQLite, secure storage, tanpa backend sendiri.
Tugas: petakan kode berikut ke OWASP Mobile Top 10 (2024). Untuk setiap temuan, berikan
kategori, alasan, dampak, bukti yang perlu diperiksa, dan langkah verifikasi.
Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.
```

| Hipotesis AI | Cara memeriksa | Keputusan |
|---|---|---|
| Key di URL dapat bocor | Probe pada kode Week 14 | Diterima, SEC-001 |
| Pesan `$e` memuat isi catatan | Kode `sqflite_common` dan probe | Diterima, SEC-002 |
| `LogInterceptor` Dio menulis log di build release | Logcat APK Week 14 saat memuat Posts, lalu kode Dio 5.11.1 | **Ditolak.** Dio mencetak di dalam `assert`, yang dibuang pada release. Log debug tetap diganti versi yang disamarkan. |
| Certificate pinning perlu ditambahkan | Daftar pemilik domain | **Ditolak.** Semua domain milik pihak ketiga. |
| Opsi `encryptedSharedPreferences: true` dari modul perlu dipakai | Kode `flutter_secure_storage` 11 | **Ditolak.** Opsi itu tidak ada lagi. Versi ini sudah memakai AES-GCM dengan kunci di Keystore. |

**Refactoring yang dipilih:** SEC-001. Alasannya, severity tertinggi yang dapat diperbaiki di
kode, dan hasilnya dapat diuji otomatis.

## Keterbatasan

- Tidak ada pengujian pada HP yang di-root, MobSF, atau penyadapan dengan proxy.
- Permintaan ke Gemini hanya diuji dengan key palsu.
- Test otomatis memeriksa logika, bukan keamanan perangkat.
