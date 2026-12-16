# Minggu 8 — Mid Project Review & Code Review

## Status tengah semester

Minggu 1–7 selesai (lihat tabel progres di README utama). Fondasi yang dibawa ke paruh
kedua: proyek `07-week-7-clean-architecture/` (refactor `week5_offline_notes` menjadi
feature-first clean architecture) kini bisa di-build dari clone baru, lewat alur
issue → branch → PR → review untuk pertama kalinya, dan punya CI.

Minggu 8 **tidak membuat aplikasi baru**. Isinya mereview dan merapikan proyek tersebut.

## Status deliverable

Perubahan kode, dokumentasi, CI, dan hasil verifikasi sudah masuk ke `origin/main`.
Status week 8 masih **menunggu peer review** karena GitHub belum memiliki review
sejawat pada PR yang sudah di-merge. Check CI sempat gagal di PR #6 dan sudah
diperbaiki di PR #7. Screenshot aplikasi, hasil gate mesin lokal, dan
daftar PR sudah tersimpan (lihat bagian [Screenshot](#screenshot)). Bukti yang masih
kurang dicatat di [`screenshots/daftar-screenshot-tambahan.md`](screenshots/daftar-screenshot-tambahan.md).

## Peta issue dan PR

| GitHub | Tujuan | Branch | Commit atau merge | Status GitHub | Status codelab |
|---|---|---|---|---|---|
| Issue #1 | Validasi judul kosong | — | — | masih terbuka | perlu ditutup setelah diverifikasi |
| PR #2 | `chore: tambah pubspec dan analysis_options project minggu 7` | `feature/build-scaffold` | `83c5bc7`, merge `3ff90ed` | merged ke `develop` | belum ada review tercatat |
| PR #3 | `feat(notes): validasi judul kosong + test` | `feature/notes-title-validation` | `89b92e6`, `9acc5d8`, `d2b64b2`, merge `42f081b` | merged ke `develop` | belum ada review tercatat |
| PR #4 | `chore: rapikan format dan tambah CI` | `feature/ci-github-actions` | `39cbde2`, merge `213ed38` | merged ke `develop` | belum ada review tercatat |
| PR #5 | `docs(week8): catatan review, checklist, dan panduan alur PR` | `feature/week8-review-docs` | `c02806f`, merge `43719a4` | merged ke `develop` | belum ada review tercatat |
| PR #6 | Merge `develop` ke `main` | `develop` | merge `f0dc6e9` | merged ke `main` | integrasi selesai, check CI gagal, diperbaiki di PR #7 (lihat [Daftar Pull Request](#daftar-pull-request)) |
| PR #7 | `ci: kunci versi Flutter ke 3.47.6` | `fix/ci-flutter-version` | `785c948`, merge `93666c5` | merged ke `develop` | check CI hijau, belum ada review tercatat |

PR #2 sampai #5 dan PR #7 memakai template Masalah / Solusi / Cara uji / Screenshot dan
menargetkan `develop`. Langkah peer review dan penutupan Issue #1 yang masih tertunda
dicatat di [`docs/review-checklist.md`](docs/review-checklist.md) bagian 3.

## Temuan review utama

Ringkasan hasil review (AI + verifikasi mandiri), detail lengkap di
[`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md):

1. **Blocker** — hasil `AddNote` dibuang begitu saja; kegagalan simpan tidak pernah
   terlihat user → diperbaiki (SnackBar gagal simpan).
2. **Blocker** — controller dialog dipakai setelah di-dispose saat animasi tutup →
   diperbaiki (dialog jadi `_AddNoteDialog` StatefulWidget), ketahuan dari widget test.
3. Assertion test menguji hardcode fake → diperbaiki.
4–5. Dua saran lain **ditolak dengan alasan teknis** (validasi domain bukan duplikasi UI;
   ekstraksi konstanta = abstraksi prematur).

## Fitur yang disentuh minggu ini

- Validasi judul kosong pada use case `AddNote` (domain) + umpan balik error di dialog.
- Notifikasi gagal simpan (SnackBar) di halaman catatan.
- Widget test dialog tambah catatan (error state + happy path).
- `pubspec.yaml`, `analysis_options.yaml`, PR template, dan GitHub Actions CI
  (analyze + format + test per pull request).
- Versi Flutter di CI dikunci ke 3.47.6 agar sama dengan Flutter lokal (PR #7).

## Teknologi

Flutter, Dart, flutter_riverpod, go_router, sqflite, dio, shared_preferences,
flutter_test, GitHub Actions.

## Cara menjalankan

```bash
git clone https://github.com/Adidtiasmara/244107020094-mobile-course.git
cd 244107020094-mobile-course/07-week-7-clean-architecture
flutter pub get
flutter create . --platforms=android,windows   # sekali saja, folder platform tidak di-commit
flutter run
```

## Hasil

Dijalankan dari folder `07-week-7-clean-architecture/` di mesin lokal:

```
$ flutter analyze
No issues found! (ran in 2.0s)

$ dart format --output=none --set-exit-if-changed .
Formatted 36 files (0 changed) in 0.09 seconds.

$ flutter test
00:08 +15: All tests passed!
```

Grep sterilitas Minggu 7 tetap nol hasil (cek ulang di
[`docs/review-checklist.md`](docs/review-checklist.md)). Bukti terminal ada di
bagian [Screenshot](#screenshot).

## Screenshot

### Validasi judul kosong

Dialog "Catatan baru" setelah Simpan ditekan tanpa judul. Pesan "Judul tidak boleh
kosong" muncul di bawah field Judul dan dialog tidak tertutup.

<p align="center">
  <img src="screenshots/judul-tidakblh-kosong.jpeg" width="260" alt="Dialog catatan baru dengan error judul tidak boleh kosong">
</p>

### Gate mesin lokal

`flutter pub get`, `flutter analyze`, `dart format`, dan `flutter test` dari folder
`07-week-7-clean-architecture/`: 0 issue, 36 file tanpa perubahan format, 15 test lulus.

<p align="center">
  <img src="screenshots/flutter-test.jpeg" width="560" alt="Output flutter analyze, dart format, dan flutter test">
</p>

### Daftar Pull Request

Lima PR berstatus merged: #2 sampai #5 ke `develop`, lalu #6 (`develop` ke `main`).

<p align="center">
  <img src="screenshots/pr.jpeg" width="620" alt="Daftar pull request yang sudah di-merge">
</p>

Tanda `✗ 0/1` pada PR #6 berarti check CI gagal. Log GitHub Actions menunjukkan job
`analyze-and-test` berhenti di langkah `flutter analyze` dengan 8 issue
`deprecated_member_use`. Runner memakai Flutter stable 3.50.3, yang menandai
`package:flutter/material.dart` sebagai deprecated dan menyarankan
`package:material_ui/material_ui.dart`. Flutter lokal (stable 3.47.6) belum menandai
hal ini, sehingga analyze lokal tetap 0 issue.

[PR #7](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/7) mengunci
versi Flutter di `.github/workflows/ci.yml` ke 3.47.6. Check CI pada PR #7 lulus:
format 36 file tanpa perubahan, `flutter analyze` 0 issue, dan 15 test lulus.
Migrasi ke `package:material_ui` belum dilakukan dan tetap diperlukan sebelum CI
memakai Flutter 3.50 atau lebih baru.

### CI setelah perbaikan

Riwayat commit di GitHub setelah PR #7, #8, dan #9 di-merge. Commit
`docs(week8): tambah screenshot dan perbarui status CI` (PR #8) dan merge commit
PR #8 (PR #9 ke `main`) sama-sama menampilkan check CI `✓ 1/1`.

<p align="center">
  <img src="screenshots/ci-berhasil.png" width="620" alt="Riwayat commit dengan check CI berhasil 1/1">
</p>

## Daftar isi folder

- `docs/review-checklist.md` — audit riwayat commit, asesmen kesiapan tengah semester, checklist peer review.
- `docs/ai-review-vs-keputusan.md` — prompt, tabel temuan AI vs keputusan + bukti.
- `screenshots/` — screenshot aplikasi, terminal, daftar PR, dan CI berhasil, plus daftar bukti yang masih kurang.
