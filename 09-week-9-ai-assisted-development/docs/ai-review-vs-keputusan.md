# AI Review vs Keputusan — Minggu 9

Review AI dijadikan hipotesis. Setiap temuan dibaca ulang, diuji, lalu diterima
atau ditolak dengan alasan teknis. Review dilakukan pada implementasi pencarian
judul di salinan aplikasi Minggu 9.

## Prompt review

```text
Review kode search Flutter ini sebagai senior developer.
Konteks: feature-first (presentation->domain<-data), Riverpod, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 3 temuan dengan level blocker/saran dan alasan teknis.
```

## Temuan dan keputusan

| # | Level | Temuan AI | Verifikasi | Keputusan | Tindak lanjut |
|---|---|---|---|---|---|
| 1 | Saran | Query yang hanya berisi spasi dapat dianggap sebagai pencarian aktif dan menghasilkan empty state yang menyesatkan. | Test `SearchNotes query spasi mengembalikan semua catatan` membuktikan kontrak yang dipilih: query spasi harus berarti tanpa filter. | **Terima** | `SearchNotes` memakai `query.trim().toLowerCase()` sebelum memeriksa query kosong. |
| 2 | Saran | Tambahkan debounce sekitar 300 ms agar filter tidak berjalan setiap keystroke. | Data berasal dari list lokal dan filter hanya O(n). Belum ada bukti profiling bahwa filter lambat. Debounce juga menambah timer dan state lifecycle. | **Tolak** | Tetap sinkron dan sederhana. Profiling diperlukan lebih dulu jika ukuran data membesar. |
| 3 | Saran | Perluas pencarian dari `title` ke `body`. | Prompt fitur secara eksplisit meminta pencarian judul. Memasukkan body akan mengubah kontrak fitur dan test tanpa kebutuhan pengguna. | **Tolak** | Tetap title-only. Pencarian body harus menjadi fitur terpisah dengan prompt dan test baru. |

## Temuan verifikasi tambahan

Selain temuan pada prompt review, test navigasi menemukan state query tertinggal:
provider query masih berisi nilai lama setelah `NotesPage` dibuang, sedangkan
controller halaman baru kosong. Perbaikannya menggunakan `NotifierProvider.autoDispose`.
Bukti red test sebelum perbaikan ada di
[`../screenshots/terminal-red-test-navigation.txt`](../screenshots/terminal-red-test-navigation.txt).

## Checklist modul

- [x] Minimal satu temuan AI diuji dan diimplementasikan.
- [x] Minimal satu temuan AI ditolak dengan alasan teknis tertulis.
- [x] Keputusan per file dicatat di `docs/ai-log.md`.
- [x] Domain tidak mengimpor Flutter, Dio, atau SQLite.
- [x] `flutter analyze` bersih.
- [x] `dart format` bersih.
- [x] `flutter test` hijau.
- [x] Aplikasi Minggu 7 tetap tidak berubah karena fitur dikerjakan pada salinannya.
