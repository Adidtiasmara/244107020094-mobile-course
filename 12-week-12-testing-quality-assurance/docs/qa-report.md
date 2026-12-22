# QA Report — Minggu 12

## Matriks pengujian

| Area | Skenario | Jenis | Hasil |
|---|---|---|---|
| AddNote | Judul kosong/spasi ditolak | Unit | Lulus |
| AddNote | Judul valid diteruskan | Unit | Lulus |
| SearchNotes | Cocok, case-insensitive, kosong, spasi, tidak cocok | Unit | Lulus |
| SyncNotes | Dirty notes ditandai synced | Unit | Lulus |
| Chat | Streaming response dan history | Unit/widget | Lulus |
| Chat | Input kosong ditolak | Unit | Lulus |
| Chat | Fallback saat AI error | Unit | Lulus |
| Chat | Dialog API key lifecycle | Widget | Lulus |
| Posts | Request aktif tidak diduplikasi | Unit | Lulus |
| Notes UI | Empty state dan reset search | Widget | Lulus |
| Notes UI | Tambah catatan dan validasi dialog | Widget | Lulus |
| Main flow | Tambah catatan lalu cari | Integration | Lulus |

## Hasil command

```text
flutter analyze
No issues found! (ran in 9.7s)
dart format --output=none --set-exit-if-changed .
Formatted 48 files (0 changed).
flutter test
00:12 +29: All tests passed!
flutter test --coverage
00:22 +29: All tests passed!
```

## Integration test dan screenshot otomatis

Command yang digunakan:

```powershell
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d 102752535Q010426
```

Hasil:

```text
00:10 +2: All tests passed!
All tests passed.
```

Driver menyimpan screenshot otomatis ke:

```text
screenshots/automated/
├── qa-initial.png
├── qa-invalid-title.png
├── qa-add-note.png
└── qa-search-note.png
```

## Coverage

Perintah `flutter test --coverage` berhasil dan menghasilkan:

```text
coverage/lcov.info
```

Coverage digunakan sebagai petunjuk area yang belum tersentuh, bukan sebagai satu-
satunya ukuran kualitas. Kasus penting tetap diperiksa lewat assertion perilaku.
