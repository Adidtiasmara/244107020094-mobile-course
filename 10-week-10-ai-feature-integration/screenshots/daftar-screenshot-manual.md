# Screenshot manual Week 10

Ambil screenshot dari aplikasi Week 10 yang benar-benar berjalan. Jangan tampilkan
API key, token, data pribadi, atau isi secure storage.

## Wajib

1. `ai-chat-empty.jpeg` — halaman Asisten AI sebelum ada pesan, dengan input dan
   penjelasan privasi.
2. `ai-chat-streaming.jpeg` — percakapan dengan pertanyaan user dan jawaban model
   yang sudah tampil. Ambil saat teks streaming terlihat atau tepat setelah selesai.
3. `ai-chat-fallback.jpeg` — kondisi tanpa API key atau API error, dengan pesan
   fallback dan penjelasan error yang ramah.
4. `ai-chat-api-key-dialog.jpeg` — dialog pengaturan API key dengan field kosong
   atau nilai disamarkan. Jangan simpan screenshot yang memperlihatkan key nyata.

## Uji manual

```text
Buka daftar catatan -> tekan ikon Asisten AI -> ambil ai-chat-empty.jpeg.
Atur key pada perangkat uji -> kirim pertanyaan -> ambil ai-chat-streaming.jpeg.
Hapus key atau matikan jaringan -> kirim pertanyaan -> ambil ai-chat-fallback.jpeg.
Buka dialog key tanpa menampilkan nilainya -> ambil ai-chat-api-key-dialog.jpeg.
```

## Bukti mesin

- `terminal-analyze-format-test.txt` — analyze, format, dan test final.
- `terminal-red-test.txt` — bila ada test merah selama pengembangan.

Jangan menyalin screenshot Week 9 ke folder ini karena setiap minggu harus memiliki
bukti fitur dan hasil uji sendiri.
