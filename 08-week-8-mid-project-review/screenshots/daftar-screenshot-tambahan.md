# Daftar bukti screenshot

## Sudah tersedia

| File | Isi |
|---|---|
| `judul-tidakblh-kosong.jpeg` | Dialog "Catatan baru" dengan pesan "Judul tidak boleh kosong" setelah Simpan ditekan tanpa judul. |
| `flutter-test.jpeg` | Output `flutter pub get`, `flutter analyze` (0 issue), `dart format` (36 file, 0 berubah), dan `flutter test` (15 lulus) dari folder `07-week-7-clean-architecture/`. |
| `pr.jpeg` | Daftar PR #2 sampai #6 berstatus merged. PR #6 menampilkan check CI gagal (`✗ 0/1`). |
| `ci-berhasil.png` | Riwayat commit setelah PR #7, #8, dan #9 di-merge. Commit PR #8 dan merge commit PR #8 menampilkan check CI `✓ 1/1`. |

## Masih diperlukan

Ambil dari aplikasi atau GitHub yang sebenarnya. Jangan membuat gambar rekaan.

1. `catatan-berhasil-tersimpan`: daftar catatan setelah judul valid disimpan.
2. `pr-halaman`: halaman detail satu PR yang memuat bagian Masalah, Solusi, Cara uji,
   dan Screenshot.
3. `peer-review`: halaman review GitHub dari teman sekelas (Approve atau Request
   changes beserta komentarnya).

PR yang dapat dijadikan bukti:

- [PR #2: build scaffold](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/2)
- [PR #3: validasi judul](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/3)
- [PR #4: format dan CI](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/4)
- [PR #5: dokumentasi week 8](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/5)
- [PR #6: develop ke main](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/6)
- [PR #7: kunci versi Flutter di CI](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/7)
- [PR #8: screenshot dan status CI](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/8)
- [PR #9: develop ke main](https://github.com/Adidtiasmara/244107020094-mobile-course/pull/9)

Untuk mengambil screenshot aplikasi:

```bash
cd 07-week-7-clean-architecture
flutter pub get
flutter create . --platforms=android,windows
flutter run
```
