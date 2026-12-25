# Panduan PR Minggu 10

## Scope

PR Week 10 hanya berisi:

- salinan aplikasi Week 9 di `10-week-10-ai-feature-integration/`;
- fitur Asisten Catatan Gemini Chat;
- secure storage API key;
- streaming response dan fallback;
- test AI chat;
- dokumentasi, refleksi, dan bukti Week 10.

Jangan mengubah folder Week 9 atau Week 7. Folder platform Android, build, `.metadata`,
dan IDE tidak perlu di-commit.

## Cara uji mesin

Dari folder Week 10:

```powershell
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

Hasil final harus ditulis di README dan disimpan di
`screenshots/terminal-analyze-format-test.txt`.

## Cara uji manual

1. Buka aplikasi dan tekan ikon **Asisten AI**.
2. Pastikan halaman chat kosong menampilkan penjelasan privasi.
3. Tekan ikon kunci dan masukkan API key uji. Jangan screenshot nilai key.
4. Kirim pertanyaan pendek, misalnya `Apa fungsi aplikasi ini?`.
5. Pastikan respons muncul bertahap dan indikator loading tampil saat request berjalan.
6. Matikan jaringan atau gunakan repository fallback dalam test.
7. Pastikan pesan error ramah dan jawaban fallback tampil.
8. Tekan **Percakapan baru** dan pastikan history terhapus.
9. Tekan **Kembali** dan pastikan kembali ke daftar catatan.

## Checklist deliverable modul

- [x] Satu fitur AI diintegrasikan ke project Week 9.
- [x] Prompt sistem dan user prompt didokumentasikan.
- [x] API key memakai secure storage, bukan source code.
- [x] Chat screen memiliki streaming response.
- [x] Error handling dan fallback tersedia.
- [x] Tabel risiko privasi dan biaya tersedia di README.
- [x] Unit/widget test menggunakan fake repository.
- [x] `docs/ai-log.md` dan review AI tersedia.
- [x] `flutter analyze` final dicatat.
- [x] `flutter test` final dicatat.
- [x] Screenshot chat kosong, streaming, fallback, dan dialog key diambil.
- [ ] Peer review dan PR.
