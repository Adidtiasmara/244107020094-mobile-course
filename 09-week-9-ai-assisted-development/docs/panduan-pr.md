# Panduan PR Minggu 9

## Scope PR

PR Minggu 9 hanya boleh membawa:

- salinan aplikasi ke `09-week-9-ai-assisted-development/`;
- fitur pencarian judul dan empty state;
- test pencarian;
- `docs/`, `screenshots/`, dan README Minggu 9;
- perubahan root README yang hanya memperbarui status Minggu 9, bila diperlukan.

Folder `07-week-7-clean-architecture/` adalah sumber Minggu 7 dan harus tetap
bersih. Sebelum commit, jalankan:

```bash
git diff -- 07-week-7-clean-architecture/
```

Perintah tersebut harus tidak menghasilkan perubahan dari pekerjaan Minggu 9.

## Cara uji

Dari folder aplikasi Minggu 9:

```bash
cd 09-week-9-ai-assisted-development
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

Hasil yang diharapkan:

- `flutter analyze` — 0 issue;
- format — 38 file, 0 berubah;
- `flutter test` — 22 test lulus.

Uji manual:

1. Ketik `belajar`; catatan dengan judul `Belajar ...` tetap tampil.
2. Ketik `zzz-tidak-ada`; empty state dan tombol **Hapus pencarian** tampil.
3. Kosongkan query atau isi spasi; semua catatan tampil.
4. Buka salah satu catatan lalu kembali ke daftar; filter lama tidak tertinggal.

## Isi PR

```markdown
## Masalah
Daftar catatan belum dapat dicari dan pengguna harus melakukan scroll manual.

## Solusi
- Salin aplikasi Minggu 7 ke folder Minggu 9 agar sumber lama tetap aman.
- Tambahkan pencarian title-only dengan `SearchNotes` di domain.
- Gunakan query case-insensitive; query kosong/spasi berarti tanpa filter.
- Tambahkan empty state dan tombol Hapus pencarian.
- Gunakan provider query auto-dispose supaya state lama tidak tertinggal saat navigasi.
- Sertakan prompt, output awal AI, red test, keputusan review, dan bukti gate mesin.

## Cara uji
- `flutter analyze` bersih.
- `dart format --output=none --set-exit-if-changed .` bersih.
- `flutter test` 22 test lulus.
- Uji tiga query manual dan alur kembali dari detail.

## Screenshot
- query cocok;
- empty state;
- query kosong/spasi;
- output gate mesin.
```

Reviewer harus memeriksa folder salinan, menjalankan test dari folder Minggu 9,
dan memastikan folder Minggu 7 tidak berubah. Setelah review selesai, merge dengan
**Create a merge commit** sesuai pola repository sebelumnya.

## Checklist deliverable

- [x] Fitur kecil berbasis AI: search title-only + empty state.
- [x] Prompt 5 slot dan konteks tanpa secret di `docs/ai-log.md`.
- [x] Output awal AI dan verifikasi dicatat.
- [x] Minimal satu bug dibuktikan dengan red test.
- [x] Logika search direfactor ke use case domain.
- [x] Satu temuan AI diterima dan dua ditolak dengan alasan teknis.
- [x] Refleksi modul ditulis di `docs/ai-log.md`.
- [x] Gate mesin lokal hijau.
- [x] Aplikasi Minggu 7 tetap tidak berubah.
- [x] Tiga screenshot manual dari aplikasi yang berjalan.
- [ ] Peer review dan merge PR.
