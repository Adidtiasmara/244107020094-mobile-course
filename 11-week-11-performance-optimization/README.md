# Laporan Minggu 11 — Optimasi Performa

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 11 — Optimasi Performa |
| Project sumber | `10-week-10-ai-feature-integration/` |
| Project yang dioptimalkan | `11-week-11-performance-optimization/` |
| Arsitektur | Feature-first Clean Architecture + Riverpod |
| Mode profiling | Flutter Profile Mode + DevTools |
| Status | Implementasi dan bukti mesin selesai; bukti DevTools tersedia |

## 1. Ruang lingkup

Week 11 menggunakan salinan aplikasi Week 10 agar project sebelumnya tetap aman.
Folder Week 10 tidak diubah. Semua optimasi, test, dokumentasi, dan screenshot pada
laporan ini berada di folder Week 11.

Optimasi difokuskan pada empat area yang relevan dengan aplikasi:

- rebuild widget pada chat streaming;
- paint ulang pada daftar chat dan catatan;
- pertumbuhan payload history chat;
- request posts yang dapat berjalan ganda.

## 2. Masalah performa yang ditemukan

### 2.1 Rebuild berlebih pada chat

`AiChatPage` sebelumnya mendengarkan seluruh `ChatState`. Setiap potongan response
streaming membuat AppBar, banner error, daftar pesan, composer, dan tombol ikut
membangun ulang.

### 2.2 History chat tumbuh tanpa batas

Setiap pertanyaan baru mengirim seluruh history percakapan. Semakin panjang chat,
semakin besar payload request dan proses penyalinan list di sisi aplikasi.

### 2.3 Request posts berpotensi ganda

Provider posts melakukan pembacaan cache dan refresh jaringan. Refresh background
dari halaman dapat berjalan bersamaan dengan request awal ketika cache kosong.

### 2.4 Paint list belum diisolasi

Daftar catatan dan chat sudah memakai `ListView.builder`, tetapi area paint list
belum dipisahkan dari bagian halaman lain.

## 3. Optimasi yang diterapkan

### 3.1 Selector Riverpod dan pemisahan widget

Chat dipecah menjadi komponen dengan tanggung jawab lebih kecil:

- `_ChatNotice` hanya membaca `error` dan `usedFallback`;
- `_ChatMessages` hanya membaca `messages`;
- `_ChatComposer` hanya membaca `isSending`;
- AppBar hanya membaca apakah pesan tersedia.

Dengan cara ini, perubahan pada satu bagian state tidak membangun ulang seluruh
halaman chat.

### 3.2 RepaintBoundary

`RepaintBoundary` ditambahkan pada daftar chat dan daftar catatan agar proses paint
kedua area tersebut terisolasi dari bagian halaman lain.

### 3.3 Pembatasan history chat

History dibatasi maksimal 12 pesan terbaru. Batas ini mengurangi ukuran payload dan
menjaga memori percakapan tetap terkendali. Test memastikan history tidak melewati
batas tersebut.

### 3.4 Single-flight request posts

`PostsNotifier` menyimpan Future request yang sedang berjalan. Request baru akan
menggunakan Future yang sama jika request sebelumnya belum selesai. Cara ini
mencegah dua request posts yang identik berjalan bersamaan.

### 3.5 List tetap lazy

`ListView.builder` dipertahankan. List tidak diganti dengan `Column` atau
`ListView(children: ...)` karena kedua pendekatan tersebut dapat membangun terlalu
banyak widget sekaligus.

## 4. Hasil profiling

Profiling dilakukan dengan Flutter DevTools pada profile mode menggunakan skenario
interaksi yang sama sebelum dan sesudah optimasi.

| Metrik | Sebelum optimasi | Sesudah optimasi | Bukti |
|---|---:|---:|---|
| Rata-rata FPS | 59 FPS | 60 FPS | `before-profile.jpeg`, `after-profile.jpeg` |
| UI frame terpilih | 0,5 ms | 0,3 ms | Frame Analysis/tooltip |
| Paint frame terpilih | 1,3 ms | Tidak terlihat pada screenshot after | Frame Analysis |
| Raster frame terpilih | 7,3 ms | 16,6 ms | Frame Analysis/tooltip |
| Dart Heap | 10,7 MB | 10,7 MB | `memory-before.jpeg`, `memory-after.jpeg` |
| Request posts bersamaan | Tidak tercatat | Tidak tercatat | Perlu Network timeline khusus |

Jumlah frame merah dan kuning tidak dihitung sebagai angka karena tidak terbaca
secara pasti dari screenshot. Perbandingan FPS 59 ke 60 menunjukkan hasil yang
hampir sama, sehingga screenshot ini belum cukup untuk menyatakan peningkatan
performa besar. Optimasi tetap diverifikasi melalui perubahan rebuild scope,
batas history, single-flight request, dan test.

## 5. Screenshot profiling

### Performance sebelum optimasi

![Performance sebelum optimasi](screenshots/before-profile.jpeg)

### Performance sesudah optimasi

![Performance sesudah optimasi](screenshots/after-profile.jpeg)

### Memory sebelum navigasi

![Memory sebelum navigasi](screenshots/memory-before.jpeg)

### Memory sesudah navigasi

![Memory sesudah navigasi](screenshots/memory-after.jpeg)

## 6. Verifikasi mesin

Dijalankan dari folder `11-week-11-performance-optimization/`:

```text
$ flutter analyze
No issues found! (ran in 9.3s)

$ dart format --output=none --set-exit-if-changed .
Formatted 46 files (0 changed) in 0.19 seconds.

$ flutter test
00:08 +29: All tests passed!
```

Bukti output tersedia di
[`screenshots/test-result.jpeg`](screenshots/test-result.jpeg).

Test tambahan Week 11 mencakup:

- batas history chat maksimal 12 pesan;
- request posts tidak berjalan ganda ketika request sebelumnya masih aktif.

## 7. Risiko dan trade-off

| Optimasi | Dampak | Trade-off |
|---|---|---|
| Selector Riverpod dan widget terpisah | Rebuild lebih sempit saat streaming | Struktur widget bertambah |
| RepaintBoundary | Paint list/chat lebih terisolasi | Menambah layer compositing |
| History maksimal 12 pesan | Payload dan memori lebih kecil | Konteks percakapan lama bisa hilang |
| Single-flight request | Menghindari request jaringan ganda | Lifecycle Future perlu dikelola |

## 8. Refleksi

Optimasi paling jelas secara arsitektur adalah isolasi rebuild chat karena streaming
response tidak lagi memaksa AppBar dan composer ikut bergantung pada seluruh state.
Batas history dan single-flight request mengurangi biaya CPU, memori, serta jaringan,
tetapi hasil numeriknya perlu diukur lagi dengan skenario yang lebih panjang dan
Network timeline yang direkam secara khusus.

Optimasi tidak dinilai hanya dari perasaan aplikasi lebih cepat. Validasi dilakukan
dengan DevTools, test behavior, dan analyzer. Optimasi premature dihindari dengan
tetap mempertahankan `ListView.builder` serta tidak menambahkan pagination atau cache
baru tanpa bukti bottleneck.

## 9. Dokumentasi pendukung

- [`docs/performance-findings.md`](docs/performance-findings.md) — temuan dan alasan optimasi.
- [`docs/performance-report.md`](docs/performance-report.md) — laporan before/after dan refleksi.
- [`screenshots/daftar-screenshot-manual.md`](screenshots/daftar-screenshot-manual.md) — prosedur profiling.
- [`screenshots/terminal-analyze-format-test.txt`](screenshots/terminal-analyze-format-test.txt) — bukti analyze, format, dan test.
