# Minggu 9 — AI-Assisted Development / Vibe Coding

## Ruang lingkup

Minggu 9 melanjutkan aplikasi catatan dari Minggu 7, tetapi aplikasinya **disalin ke
folder ini terlebih dahulu**. Perubahan fitur Minggu 9 hanya dilakukan di
`09-week-9-ai-assisted-development/`; sumber di
`07-week-7-clean-architecture/` tetap tidak berubah.

Salinan ini berisi `lib/`, `test/`, `pubspec.yaml`, `pubspec.lock`, dan
`analysis_options.yaml`. Folder `android/`, `windows/`, `build/`, serta metadata
platform tidak disimpan karena dapat dibuat ulang dengan `flutter create` dan
berisi artefak platform/build.

## Fitur yang dibuat dengan AI

**Pencarian judul catatan + empty state** pada aplikasi catatan offline-first:

- Kotak pencarian di halaman daftar catatan.
- Hasil berubah langsung saat query diketik.
- Pencarian tidak peka huruf besar/kecil. Query `belajar` menemukan
  `Belajar Flutter`.
- Query kosong atau hanya spasi berarti tidak ada filter, sehingga semua catatan
  tampil.
- Query yang tidak cocok menampilkan pesan
  `Tidak ada catatan dengan judul "<query>".` dan tombol **Hapus pencarian**.
- Aturan pencarian hidup di `SearchNotes` pada layer domain, bukan di widget.
- State query memakai provider Riverpod auto-dispose agar filter lama tidak
  tertinggal ketika halaman daftar dibuka kembali.
- Halaman detail memiliki tombol **Kembali** yang mengarah ke daftar catatan.

## Siklus AI yang dijalankan

Alur yang dipakai mengikuti modul:

`prompt → generate → verify → test → refactor → explain`

1. Prompt 5 slot berisi peran, konteks arsitektur, tugas, batasan, dan output.
2. Output awal AI dicatat apa adanya di [`docs/ai-log.md`](docs/ai-log.md).
3. Verifikasi menemukan filter awal yang case-sensitive. Red test membuktikan
   query `belajar` tidak menemukan judul `Belajar ...`.
4. Perbaikan menormalisasi query dan judul dengan `toLowerCase()`.
5. Logika dipindahkan dari presentation ke `domain/usecases/search_notes.dart`.
6. Verifikasi lanjutan menemukan state query yang tersisa ketika kembali dari
   halaman detail. Provider query dibuat auto-dispose dan ditambahkan widget test.
7. Tiga temuan pada AI Prompt Challenge dicatat di
   [`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md): satu
   diterima dengan bukti test dan dua ditolak dengan alasan teknis.

## Teknologi dan arsitektur

Flutter, Dart, `flutter_riverpod`, GoRouter, SQLite, Dio, dan `flutter_test`.
Tidak ada package baru. Struktur aplikasi tetap feature-first Clean Architecture:

```text
lib/
├── core/
├── features/
│   ├── notes/{data,domain,presentation}/
│   ├── posts/{data,domain,presentation}/
│   └── settings/{data,domain,presentation}/
├── infra/
└── routes.dart
```

## Cara menjalankan

```bash
cd 09-week-9-ai-assisted-development
flutter pub get
flutter create . --platforms=windows   # hanya jika folder platform belum ada
flutter run -d windows
```

Hasil uji manual tiga query ada di bagian [Screenshot](#screenshot).

## Hasil verifikasi lokal

Dijalankan dari folder `09-week-9-ai-assisted-development/`:

```text
$ flutter analyze
No issues found!

$ dart format --output=none --set-exit-if-changed .
Formatted 38 files (0 changed).

$ flutter test
00:00 +22: All tests passed!
```

Test search terdiri dari lima unit test dan dua widget test. Satu widget test
menguji empty state dan tombol reset; satu widget test memastikan query tidak
tertinggal ketika halaman daftar dibuka kembali.

Bukti output lengkap ada di
[`screenshots/terminal-analyze-format-test.txt`](screenshots/terminal-analyze-format-test.txt).
Workflow GitHub Actions juga sudah memakai matrix untuk menguji project Minggu 7 dan
salinan project Minggu 9 pada setiap pull request.
Bukti red test untuk bug state query ada di
[`screenshots/terminal-red-test-navigation.txt`](screenshots/terminal-red-test-navigation.txt).

## Screenshot

Diambil dari aplikasi Week 9 yang berjalan di HP Android.

<table>
  <tr>
    <td align="center" valign="top" width="260"><strong>Query cocok</strong><br>
      <img src="screenshots/search-query-cocok.jpeg" width="220" alt="Hasil pencarian BELAJAR"><br>
      <sub>Query <code>BELAJAR</code> menemukan dua judul "Belajar", jadi huruf besar/kecil tidak berpengaruh.</sub></td>
    <td align="center" valign="top" width="260"><strong>Query tidak cocok</strong><br>
      <img src="screenshots/search-empty-state.jpeg" width="220" alt="Empty state pencarian Memancing"><br>
      <sub>Query <code>Memancing</code> menampilkan pesan kosong dan tombol <strong>Hapus pencarian</strong>.</sub></td>
    <td align="center" valign="top" width="260"><strong>Query kosong</strong><br>
      <img src="screenshots/search-query-kosong.jpeg" width="220" alt="Semua catatan tampil saat pencarian kosong"><br>
      <sub>Tanpa kata kunci, ketiga catatan tetap tampil.</sub></td>
  </tr>
</table>

## Daftar isi folder

- `lib/` dan `test/` — salinan aplikasi Minggu 7 yang menjadi basis Minggu 9,
  ditambah fitur pencarian dan test-nya.
- `docs/ai-log.md` — prompt, output awal, verifikasi, red test, keputusan, dan refleksi modul.
- `docs/ai-review-vs-keputusan.md` — tabel temuan AI, bukti, dan keputusan terima/tolak.
- `docs/panduan-pr.md` — checklist PR Minggu 9.
- `screenshots/` — screenshot uji pencarian, bukti gate mesin, dan red test.
