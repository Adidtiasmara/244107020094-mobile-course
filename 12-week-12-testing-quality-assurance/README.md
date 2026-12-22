# Laporan Minggu 12 — Testing dan Quality Assurance

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 12 — Pengujian dan Jaminan Kualitas |
| Project sumber | `11-week-11-performance-optimization/` |
| Project yang diuji | `12-week-12-testing-quality-assurance/` |
| Jenis test | Unit, widget, integration, coverage |
| Status | Selesai diverifikasi pada unit/widget, coverage, dan integration test |

## 1. Ruang lingkup

Week 12 memakai salinan aplikasi Week 11 agar project sebelumnya tidak berubah.
Perubahan Week 12 hanya berada di folder ini dan berfokus pada pengujian perilaku,
case edge, fake repository, widget interaction, integration flow, coverage, dan
kemudahan navigasi melalui tombol **Kembali**.

## 2. Strategi pengujian

| Jenis | Target | Bukti |
|---|---|---|
| Unit | Use case notes, model mapping, search, sync, chat streaming, fallback, dan batas history | `test/` |
| Widget | Dialog tambah catatan, empty state search, navigasi, NoteTile, chat streaming, dialog API key | `test/` |
| Integration | Pengguna menambah catatan lalu mencarinya dari perangkat | `integration_test/app_test.dart` |
| Coverage | Cakupan suite unit/widget | `coverage/lcov.info` |

### Unit test

- Judul kosong dan judul spasi ditolak oleh `AddNote`.
- Judul valid diteruskan ke fake repository.
- `SearchNotes` menangani query cocok, case-insensitive, kosong, spasi, dan tidak cocok.
- `SyncNotes` menangani catatan dirty dan hasil sinkronisasi.
- `SendChatMessage` meneruskan streaming history.
- Pertanyaan chat kosong ditolak.
- History chat dibatasi maksimal 12 pesan.
- Fallback chat dipakai ketika repository mengembalikan `NetworkFailure`.
- Posts refresh tidak mengirim request ganda yang masih berjalan.

### Widget test

- Dialog tambah catatan menampilkan error judul kosong.
- Dialog tambah catatan menyimpan judul valid.
- Empty state search dan tombol Hapus pencarian bekerja.
- Query search direset ketika halaman daftar dibuka kembali.
- Chat menampilkan streaming response.
- Dialog API key tidak menimbulkan error lifecycle controller.
- NoteTile menampilkan status dirty.

### Integration test

Integration test memeriksa alur:

```text
buka aplikasi → tambah catatan → catatan tampil → cari catatan → catatan ditemukan
```

Kontrol UI menggunakan key semantik:

- `add-note-button`;
- `note-title-field`;
- `save-note-button`;
- `note-search-field`.

Halaman Posts, Pengaturan, Detail Catatan, dan Asisten AI memiliki tombol **Kembali**
ke daftar catatan.

## 3. Perintah verifikasi

Dijalankan dari folder Week 12:

```powershell
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
flutter test --coverage
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d <device_id>
```

Hasil verifikasi:

```text
flutter analyze
No issues found! (ran in 9.7s)

dart format
Formatted 48 files (0 changed).

flutter test
00:12 +29: All tests passed!

flutter test --coverage
00:22 +29: All tests passed!

flutter drive
00:10 +2: All tests passed!
```

Bukti terminal lengkap:

```text
screenshots/terminal-analyze-format-test.txt
screenshots/integration-test-result.txt
```

## 4. Bukti screenshot

Screenshot integration dihasilkan otomatis oleh `test_driver/integration_test.dart`.
Ukuran gambar diperkecil di README agar laporan tetap rapi.

<table>
  <tr>
    <td align="center"><strong>Halaman awal</strong><br><br>
      <img src="screenshots/automated/qa-initial.png" width="220" alt="Halaman awal aplikasi"></td>
    <td align="center"><strong>Judul kosong</strong><br><br>
      <img src="screenshots/automated/qa-invalid-title.png" width="220" alt="Validasi judul kosong"></td>
  </tr>
  <tr>
    <td align="center"><strong>Catatan berhasil ditambahkan</strong><br><br>
      <img src="screenshots/automated/qa-add-note.png" width="220" alt="Catatan berhasil ditambahkan"></td>
    <td align="center"><strong>Pencarian catatan</strong><br><br>
      <img src="screenshots/automated/qa-search-note.png" width="220" alt="Pencarian catatan berhasil"></td>
  </tr>
</table>

### Hasil test terminal

<p align="center">
  <img src="screenshots/test-result.jpeg" width="620" alt="Hasil flutter analyze dan flutter test">
</p>

## 5. Temuan QA

- Fake repository membuat unit test tidak bergantung pada jaringan, API Gemini, atau
  database produksi.
- Widget test mencegah regresi lifecycle controller pada dialog API key.
- Key semantik membuat integration test tidak bergantung pada posisi atau teks visual.
- Integration test berhasil menambahkan catatan, mencari catatan, dan mengambil
  screenshot otomatis.
- Coverage dibuat melalui `flutter test --coverage` dan tersedia di `coverage/lcov.info`.

## 6. Refleksi

1. Bug yang paling mungkin terlewat tanpa test adalah error lifecycle controller,
   validasi input spasi, dan query search yang tertinggal saat navigasi.
2. Fake repository diperlukan untuk menguji sukses dan error secara konsisten tanpa
   koneksi internet, API key, atau database produksi.
3. Widget test memeriksa hasil yang terlihat pengguna pada satu layar, sedangkan
   integration test memeriksa alur dari input sampai catatan muncul dan ditemukan.
4. Screenshot otomatis membuat bukti alur dapat diulang tanpa mengambil gambar secara
   manual satu per satu.

## Dokumentasi pendukung

- [`docs/qa-report.md`](docs/qa-report.md) — matriks test, hasil, dan temuan QA.
- [`integration_test/app_test.dart`](integration_test/app_test.dart) — alur integration.
- [`test_driver/integration_test.dart`](test_driver/integration_test.dart) — penyimpan screenshot otomatis.
- [`screenshots/daftar-screenshot-manual.md`](screenshots/daftar-screenshot-manual.md) — daftar bukti.
