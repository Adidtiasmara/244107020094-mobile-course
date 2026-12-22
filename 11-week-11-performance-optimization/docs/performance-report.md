# Performance Report — Minggu 11

## Fitur yang diukur

Aplikasi Week 10 disalin ke Week 11. Pengukuran memakai profile mode dengan skenario
interaksi yang sama sebelum dan sesudah optimasi.

## Baseline dan hasil yang terlihat pada screenshot

Nilai berikut hanya mencatat informasi yang terlihat pada screenshot DevTools. Jumlah
frame merah/kuning dan jumlah request posts tidak dapat dihitung dengan pasti dari
screenshot yang tersedia, sehingga tidak dibuat sebagai angka rekaan.

| Metrik | Sebelum optimasi | Sesudah optimasi | Bukti |
|---|---|---|---|
| Rata-rata FPS | 59 FPS terlihat pada frame chart | 60 FPS terlihat pada frame chart | `before-profile.jpeg`, `after-profile.jpeg` |
| Frame merah/kuning | Terlihat beberapa frame merah dan biru; jumlah pasti tidak tercatat | Terlihat beberapa frame merah dan biru; jumlah pasti tidak tercatat | Performance chart |
| Detail frame terpilih | UI 0,5 ms; Paint 1,3 ms; Raster 7,3 ms | UI 0,3 ms; Raster 16,6 ms pada tooltip yang terlihat | Frame Analysis/tooltip |
| Heap/Dart Heap | 10,7 MB | 10,7 MB | `memory-before.jpeg`, `memory-after.jpeg` |
| Request posts bersamaan | Tidak terlihat pada screenshot | Tidak terlihat pada screenshot | Perlu Network timeline jika ingin diukur |

Perbandingan FPS pada dua screenshot belum membuktikan peningkatan besar. Screenshot
after menunjukkan 60 FPS dibanding 59 FPS pada baseline, sementara detail frame yang
dipilih berasal dari frame berbeda. Karena itu hasil optimasi dinilai dari perubahan
struktur kode dan test single-flight, bukan dari klaim peningkatan performa yang belum
terukur secara konsisten.

## Optimasi yang diterapkan

| Optimasi | Alasan | Hasil verifikasi |
|---|---|---|
| Isolasi rebuild chat dengan selector | Streaming sebelumnya mengubah seluruh page. | `_ChatNotice`, `_ChatMessages`, dan `_ChatComposer` memakai state yang lebih sempit. |
| RepaintBoundary pada list | Pisahkan area paint list dari status/input. | List chat dan notes dibungkus `RepaintBoundary`. |
| Batas history 12 pesan | Kurangi payload, copy list, dan memori. | Test memastikan state chat tidak melebihi 12 pesan. |
| Single-flight posts request | Hindari request network ganda. | Test fake repository memastikan hanya satu fetch aktif. |

## Bukti

- `screenshots/before-profile.jpeg`
- `screenshots/after-profile.jpeg`
- `screenshots/memory-before.jpeg`
- `screenshots/memory-after.jpeg`
- `screenshots/terminal-analyze-format-test.txt`

## Refleksi

1. Dampak terbesar belum dapat ditentukan hanya dari screenshot karena skenario dan
   frame yang dipilih belum memiliki metrik yang identik. Profiling lanjutan dengan
   DevTools Network dan Rebuild Stats diperlukan.
2. Verifikasi dilakukan dengan mengulang skenario yang sama di profile mode,
   membandingkan frame chart dan heap, serta menjalankan test. Perubahan kode tidak
   dianggap berhasil hanya karena terasa lebih cepat.
3. Trade-off terbesar adalah history chat dibatasi 12 pesan. Payload dan memori lebih
   terkendali, tetapi konteks percakapan lama dapat hilang.
4. Optimasi premature dihindari dengan mempertahankan `ListView.builder` dan hanya
   mengubah area yang punya alasan performa jelas: rebuild scope, paint scope,
   ukuran history, dan request ganda.
