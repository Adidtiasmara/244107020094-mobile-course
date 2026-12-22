# Performance Findings — Minggu 11

## Baseline profile

Skenario yang direkam:

- daftar catatan: buka, scroll cepat, dan ketik pencarian;
- Asisten Catatan: kirim pesan dengan streaming;
- Posts: buka halaman dan refresh;
- navigasi: detail catatan lalu kembali.

| Area | Bukti | Temuan | Prioritas |
|---|---|---|---|
| Chat rebuild | `before-profile.jpeg` | Chat awal mendengarkan seluruh `ChatState`, sehingga setiap chunk dapat membangun ulang AppBar, list, dan composer. | Tinggi |
| Chat payload | Kode provider dan AI log | History bertambah tanpa batas pada setiap request. | Sedang |
| Posts network | Kode `PostsNotifier` | Initial provider load dan refresh background dapat berjalan bersamaan saat cache kosong. | Tinggi |
| Notes paint | Performance chart | List dan bagian halaman lain berada pada repaint scope yang sama. | Sedang |

## Optimasi yang diterapkan

1. Memecah chat menjadi `_ChatNotice`, `_ChatMessages`, dan `_ChatComposer`.
   Masing-masing memakai Riverpod `select` sesuai state yang diperlukan.
2. Membungkus list chat dan list catatan dengan `RepaintBoundary`.
3. Membatasi history chat ke 12 pesan terbaru.
4. Menambahkan single-flight guard pada `PostsNotifier` untuk request yang sedang
   berjalan.
5. Mempertahankan `ListView.builder`; list tidak diganti dengan `Column` atau
   `ListView` berisi semua child.

## Pengamatan screenshot

- `before-profile.jpeg` menampilkan tab Performance dengan rata-rata 59 FPS dan
  beberapa frame merah/biru.
- `after-profile.jpeg` menampilkan rata-rata 60 FPS. Tooltip yang terlihat menunjukkan
  UI 0,3 ms dan Raster 16,6 ms pada frame yang dipilih.
- `memory-before.jpeg` dan `memory-after.jpeg` sama-sama menampilkan sekitar 10,7 MB
  Dart Heap. Screenshot memory memperlihatkan kondisi sebelum dan sesudah navigasi,
  tetapi tidak cukup untuk membuktikan adanya memory leak atau peningkatan heap.
- Jumlah pasti frame merah/kuning dan request network tidak dicatat karena tidak
  terlihat jelas pada screenshot. Angka tersebut tidak diada-adakan.

## Bukti kode

- `lib/features/ai_chat/presentation/pages/ai_chat_page.dart`
- `lib/features/ai_chat/presentation/providers/ai_chat_providers.dart`
- `lib/features/notes/presentation/pages/notes_page.dart`
- `lib/features/posts/presentation/providers/posts_providers.dart`
- `test/ai_chat_test.dart`
- `test/posts_performance_test.dart`

## Verifikasi after profile

Bukti saat ini sudah memiliki Performance sebelum/sesudah dan Memory sebelum/sesudah.
Jika diperlukan hasil yang lebih kuat, ulangi kedua skenario dengan Rebuild Stats dan
Network timeline terbuka, lalu catat jumlah rebuild dan request posts secara eksplisit.
