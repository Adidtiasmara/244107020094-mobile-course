# Screenshot manual — uji tiga query

Screenshot berikut harus diambil dari aplikasi Minggu 9 yang benar-benar berjalan.
Jangan membuat gambar rekaan.

## 1. Query cocok, case-insensitive

1. Jalankan aplikasi dari folder `09-week-9-ai-assisted-development/`.
2. Buat dua atau tiga catatan, misalnya `Belajar Flutter` dan `Belanja mingguan`.
3. Ketik `belajar` dengan huruf kecil.
4. Pastikan catatan dengan judul `Belajar ...` tetap tampil.
5. Simpan screenshot sebagai `search-query-cocok.jpeg`.

## 2. Query tidak cocok, empty state

1. Ganti query menjadi `zzz-tidak-ada`.
2. Pastikan pesan `Tidak ada catatan dengan judul "zzz-tidak-ada".` tampil.
3. Pastikan tombol **Hapus pencarian** tampil.
4. Simpan screenshot sebagai `search-empty-state.jpeg`.
5. Tekan **Hapus pencarian** dan pastikan daftar kembali normal.

## 3. Query kosong atau spasi

1. Kosongkan kotak pencarian atau isi dengan spasi saja.
2. Pastikan semua catatan tampil dan empty state palsu tidak muncul.
3. Simpan screenshot sebagai `search-query-kosong.jpeg`.

## 4. Gate mesin

Bukti mesin sudah tersedia di:

- `terminal-analyze-format-test.txt` — analyze, format, dan test hijau.
- `terminal-red-test.txt` — bug case-sensitive dari output awal AI.
- `terminal-red-test-navigation.txt` — bug state query yang tertinggal saat navigasi.

## Menjalankan aplikasi

```bash
cd 09-week-9-ai-assisted-development
flutter pub get
flutter create . --platforms=windows
flutter run -d windows
```

Folder platform dan build boleh dibuat untuk menjalankan aplikasi, tetapi tidak perlu
ikut di-commit jika sudah masuk `.gitignore`.
