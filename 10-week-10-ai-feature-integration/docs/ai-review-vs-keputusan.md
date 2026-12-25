# AI Review vs Keputusan — Minggu 10

## Prompt review

```text
Review fitur chat AI Flutter ini sebagai senior developer.
Konteks: feature-first (presentation->domain<-data), Riverpod, HTTP,
flutter_secure_storage, dan Gemini streaming API.
Fokus: keamanan API key, kebenaran parsing streaming, arsitektur, error handling,
test, dan biaya. Berikan 5 temuan dengan level blocker/saran.
```

## Temuan dan keputusan

| # | Level | Temuan | Verifikasi | Keputusan | Tindak lanjut |
|---|---|---|---|---|---|
| 1 | Blocker | API key tidak boleh berada di source code atau log. | Pemeriksaan source dan desain repository menunjukkan key hanya dibaca dari secure storage. | **Terima** | `GeminiChatRepository` memakai `FlutterSecureStorage`; key tidak dicetak atau dimasukkan ke prompt. |
| 2 | Blocker | Widget tidak boleh memanggil HTTP langsung. | Import `http` dan secure storage dipisahkan dari page; page hanya membaca provider. | **Terima** | HTTP/SSE berada di repository data dan wiring berada di provider. |
| 3 | Saran | Tanpa fallback, API error membuat chat berhenti pada loading atau layar kosong. | Fake repository yang melempar `NetworkFailure` diuji pada test notifier/provider. | **Terima** | Notifier menampilkan pesan error dan jawaban fallback lokal. |
| 4 | Saran | Simpan seluruh history tanpa batas dapat meningkatkan biaya request. | Feature masih kecil dan tidak melakukan summarization otomatis. | **Terima sebagian** | Output dibatasi 256 token dan prompt meminta maksimal tiga kalimat. Batas history lanjutan menjadi pekerjaan optimasi berikutnya, bukan menambah kompleksitas sekarang. |
| 5 | Saran | Streaming perlu diganti response biasa agar implementasi lebih sederhana. | Modul Week 10 meminta chat interface dengan streaming response; repository sudah memproses SSE per event. | **Tolak** | Streaming dipertahankan karena merupakan tujuan UX dan pembelajaran modul. |

## Checklist verifikasi

- [x] API key tidak di-hardcode.
- [x] HTTP dan secure storage tidak dipanggil dari widget.
- [x] Streaming response diproses sebagai event SSE.
- [x] Error API memiliki pesan dan fallback.
- [x] Unit test menggunakan fake repository.
- [x] Widget test memverifikasi streaming UI dan dialog API key.
- [x] Screenshot perangkat selesai diambil.
- [x] `flutter analyze` dan `flutter test` final dicatat di README.
