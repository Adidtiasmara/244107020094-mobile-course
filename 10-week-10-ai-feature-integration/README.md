# Minggu 10 — Integrasi Fitur AI

## Ruang lingkup

Week 10 melanjutkan aplikasi Week 9. Aplikasi Week 9 disalin ke folder ini terlebih
dahulu sehingga sumber Week 9 tetap tidak berubah. Semua kode fitur AI, test,
dokumentasi, dan bukti Week 10 berada di:

```text
10-week-10-ai-feature-integration/
```

## Fitur AI yang diintegrasikan

Fitur yang dipilih adalah **Asisten Catatan berbasis Gemini Chat**:

- Tombol **Asisten AI** tersedia dari halaman daftar catatan.
- Chat screen menampilkan percakapan user dan model.
- Respons AI dibaca dengan streaming Server-Sent Events sehingga teks dapat muncul
  bertahap.
- System prompt meminta jawaban singkat dalam Bahasa Indonesia dan melarang
  pengarang-ngarangan data pribadi.
- API key dimasukkan dari dialog dan disimpan memakai `flutter_secure_storage`.
- API key tidak ditulis di source code, log, README, atau screenshot.
- Jika API key belum diatur atau layanan AI gagal, aplikasi menampilkan pesan
  ramah dan jawaban fallback lokal.
- Tombol **Kembali** tersedia pada halaman chat.
- Percakapan dapat dihapus dengan tombol **Percakapan baru**.

## Arsitektur

```text
ChatPage
  -> ChatNotifier (Riverpod, state dan streaming)
  -> SendChatMessage (domain use case)
  -> AiChatRepository (domain contract)
  -> GeminiChatRepository (data, HTTP + secure storage)
  -> Gemini API
```

Widget tidak memanggil HTTP atau secure storage secara langsung. Dependency
repository dirakit di `aiChatRepositoryProvider`.

## Teknologi

Flutter, Dart, Riverpod, GoRouter, `http`, `flutter_secure_storage`, Dio, SQLite,
SharedPreferences, dan `flutter_test`.

Package baru Week 10:

- `http` untuk request dan streaming response Gemini;
- `flutter_secure_storage` untuk menyimpan API key secara lokal.

## Cara menjalankan

```powershell
cd 10-week-10-ai-feature-integration
flutter pub get
flutter create . --platforms=android
flutter run -d <id-perangkat>
```

Untuk memakai AI sungguhan:

1. Buka halaman **Asisten AI** dari ikon bintang di halaman catatan.
2. Tekan ikon kunci.
3. Masukkan Gemini API key secara langsung pada perangkat.
4. Jangan menaruh key di file Dart, `pubspec.yaml`, README, screenshot, atau commit.
5. Kirim pertanyaan dan amati respons yang muncul bertahap.

Tanpa API key, aplikasi tetap dapat diuji menggunakan fallback lokal.

## Prompt AI

System prompt yang dikirim ke model:

```text
Kamu adalah Asisten Catatan yang ramah. Jawab dalam Bahasa Indonesia,
maksimal tiga kalimat, jangan mengarang data pribadi, dan katakan jika
informasi tidak tersedia.
```

User prompt berasal dari text field chat. History percakapan dikirim sebagai
pesan dengan role `user` dan `model`.

## Privasi, biaya, dan fallback

| Risiko | Mitigasi |
|---|---|
| API key bocor | Key disimpan di `flutter_secure_storage` dan tidak ditulis ke source/log. |
| Data pribadi terkirim ke pihak ketiga | UI memperingatkan pengguna agar tidak mengirim data sensitif. System prompt melarang pengungkapan data pribadi. |
| Biaya request membesar | `maxOutputTokens` dibatasi 256 dan jawaban diminta maksimal tiga kalimat. |
| API error atau tidak ada internet | Error dipetakan ke pesan yang ramah dan jawaban fallback lokal ditampilkan. |
| Respons kosong | Repository menganggap respons kosong sebagai error dan notifier memakai fallback. |

## Hasil verifikasi

Dijalankan dari folder `10-week-10-ai-feature-integration/`:

```text
$ flutter analyze
No issues found! (ran in 7.4s)

$ dart format --output=none --set-exit-if-changed .
Formatted 45 files (0 changed) in 0.17 seconds.

$ flutter test
00:12 +27: All tests passed!
```

Bukti terminal final tersedia di
[`screenshots/terminal-analyze-format-test.txt`](screenshots/terminal-analyze-format-test.txt).

### Screenshot hasil verifikasi

![Hasil flutter analyze dan flutter test](screenshots/hasil-test.png)

## Screenshot aplikasi

Diambil dari aplikasi Week 10 yang berjalan di HP Android.

<table>
  <tr>
    <td align="center" valign="top" width="260"><strong>Halaman awal</strong><br>
      <img src="screenshots/ai-chat-empty.jpeg" width="220" alt="Halaman Asisten Catatan sebelum percakapan"><br>
      <sub>Sebelum ada pesan, pengguna diingatkan agar tidak mengirim data pribadi.</sub></td>
    <td align="center" valign="top" width="260"><strong>Dialog API key</strong><br>
      <img src="screenshots/ai-chat-api-key-dialog.jpeg" width="220" alt="Dialog Atur API key"><br>
      <sub>API key dimasukkan lewat dialog. Field masih kosong, jadi tidak ada key yang terlihat.</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="260"><strong>Fallback tanpa API key</strong><br>
      <img src="screenshots/ai-chat-fallback.jpeg" width="220" alt="Pesan fallback saat API key belum diatur"><br>
      <sub>Tanpa key, aplikasi menjelaskan penyebabnya dan memberi jawaban cadangan.</sub></td>
    <td align="center" valign="top" width="260"><strong>Jawaban Gemini</strong><br>
      <img src="screenshots/ai-chat-streaming.jpeg" width="220" alt="Percakapan dengan jawaban Gemini"><br>
      <sub>Balasan pertama adalah fallback. Setelah key diatur, dua balasan berikutnya berasal dari Gemini.</sub></td>
  </tr>
</table>

## Dokumentasi proses AI

- `docs/ai-log.md` — prompt, output awal, verifikasi, refactor, risiko, dan refleksi.
- `docs/ai-review-vs-keputusan.md` — temuan AI, bukti, dan keputusan terima/tolak.
- `docs/panduan-pr.md` — checklist PR dan langkah uji.
- `screenshots/` — bukti Week 10 saja; jangan memakai ulang screenshot Week 9.
