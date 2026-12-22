# Bukti profiling manual Week 11

Ambil semua screenshot dari aplikasi Week 11 yang berjalan dalam profile mode.
Jangan memakai screenshot Week 10 atau membuat angka rekaan.

## Sebelum optimasi

1. Jalankan:
   ```powershell
   flutter run --profile -d <id-perangkat>
   ```
2. Buka DevTools dan tab **Performance**.
3. Record skenario: buka daftar, scroll, ketik search, buka chat, kirim prompt,
   buka posts, refresh, buka detail, dan kembali.
4. Simpan Flame Chart sebagai `before-profile.jpeg`.
5. Buka tab Memory dan simpan snapshot awal sebagai `memory-before.jpeg`.

## Sesudah optimasi

1. Jalankan skenario yang sama dengan build Week 11.
2. Record Performance lagi.
3. Simpan Flame Chart sebagai `after-profile.jpeg`.
4. Ulangi navigasi detail lima kali.
5. Simpan Heap Snapshot sebagai `memory-after.jpeg`.

## Bukti mesin

`terminal-analyze-format-test.txt` berisi analyze, format, dan test Week 11.

## Keamanan

Jangan tampilkan API key Gemini, token, data pribadi, atau isi secure storage pada
screenshot DevTools maupun screenshot aplikasi.
