# AI Log — Minggu 10

## 1. Fitur dan keputusan awal

Fitur yang dipilih adalah **Asisten Catatan berbasis Gemini Chat**. Chat dipilih
daripada OCR atau Speech-to-Text karena aplikasi sudah memiliki domain catatan dan
fitur chat dapat diuji tanpa kamera/mikrofon. Integrasi tetap menyediakan fallback
agar UI dapat diuji tanpa API key.

Aplikasi Week 9 disalin ke folder Week 10 sebelum perubahan dilakukan. Folder Week 9
sendiri tidak menjadi target perubahan.

## 2. Prompt 5 slot

```text
Peran: senior Flutter developer yang memahami Clean Architecture dan keamanan mobile.

Konteks: aplikasi catatan offline-first hasil Week 9, feature-first
(presentation -> domain <- data), Riverpod, GoRouter, SQLite, Dio.
Project sudah memiliki halaman daftar catatan dan routing.

Tugas: tambahkan satu fitur Asisten Catatan berbasis Gemini Chat dengan
chat interface, streaming response, system prompt Bahasa Indonesia, secure
storage untuk API key, dan fallback jika API key belum ada atau request gagal.

Batas:
- jangan mengubah dependency rule;
- widget tidak boleh memanggil HTTP atau secure storage langsung;
- jangan menulis API key di source code, log, atau screenshot;
- batasi output maksimal 256 token;
- gunakan package http dan flutter_secure_storage;
- sertakan unit test domain/provider dan widget test chat.

Output: struktur file, kode, test, cara uji, risiko privasi/biaya, dan fallback.
```

Tidak ada token, API key, password, atau data pengguna yang dimasukkan ke prompt.

## 3. Output awal dan verifikasi

Output awal AI mengusulkan satu `AiService` yang langsung dipanggil dari widget.
Usulan itu tidak diterima mentah karena melanggar dependency rule Week 7. Usulan
tersebut dipecah menjadi:

- kontrak `AiChatRepository` di domain;
- `SendChatMessage` sebagai use case;
- `GeminiChatRepository` di data untuk HTTP, streaming, dan secure storage;
- provider Riverpod untuk dependency injection dan state chat;
- `AiChatPage` yang hanya menangani input, tampilan, dan navigasi.

Verifikasi dilakukan dengan membaca API yang dipakai, memeriksa import layer,
menjalankan analyzer, menulis fake repository, dan menjalankan widget test.

## 4. Desain request dan streaming

Repository mengirim `contents` dengan role `user` dan `model`, system instruction
Bahasa Indonesia, `temperature` rendah, dan `maxOutputTokens` 256. Endpoint streaming
menggunakan `streamGenerateContent` dengan format SSE. Setiap event `data:` diparse
dan bagian teks diteruskan sebagai chunk ke notifier.

Respons tidak dikirim ke log. API key hanya dibaca dari secure storage ketika request
akan dilakukan.

## 5. Verifikasi risiko

| Risiko | Pemeriksaan |
|---|---|
| API key hardcode | `grep` source tidak boleh menemukan key nyata atau placeholder rahasia. |
| HTTP dipanggil widget | Import `http` dan `flutter_secure_storage` hanya boleh berada di data/provider wiring. |
| Respons kosong | Repository melempar `NetworkFailure`, notifier menampilkan fallback. |
| Request tidak dibatasi | `maxOutputTokens` dan system prompt membatasi ukuran jawaban. |
| API error | Fake repository yang melempar `NetworkFailure` diuji pada widget fallback. |

## 6. Keputusan refactor

| File | Keputusan |
|---|---|
| `domain/entities/chat_message.dart` | Diterima: entity murni tanpa Flutter/http. |
| `domain/repositories/ai_chat_repository.dart` | Diterima: kontrak domain untuk streaming dan penyimpanan key. |
| `domain/usecases/send_chat_message.dart` | Diterima: validasi pertanyaan dilakukan sebelum repository. |
| `data/repositories/gemini_chat_repository.dart` | Diterima setelah memindahkan HTTP, SSE, dan secure storage keluar dari widget. |
| `presentation/providers/ai_chat_providers.dart` | Diterima: Riverpod merakit repository dan mengelola fallback/state. |
| `presentation/pages/ai_chat_page.dart` | Diterima setelah UI dibatasi pada input, pesan, loading, error, dan navigasi. |
| `test/ai_chat_test.dart` | Diterima: fake repository membuktikan streaming, validasi kosong, dan fallback. |

## 7. Refleksi

1. Fitur AI yang dipilih adalah chat karena paling sesuai dengan aplikasi catatan dan
   dapat diuji pada perangkat tanpa kamera atau mikrofon.
2. Privasi dilindungi dengan tidak menyimpan API key di source code, menyimpannya di
   secure storage, dan memberi peringatan agar pengguna tidak mengirim data sensitif.
3. Jika API error atau key belum tersedia, aplikasi menampilkan pesan penyebab dan
   jawaban fallback lokal agar pengguna tidak melihat layar kosong.
4. Pelajaran UX utama adalah streaming membutuhkan indikator loading, pesan error yang
   dapat dipahami, tombol konfigurasi key, dan cara kembali yang jelas.
