# AI Log — Minggu 9

## Ringkasan fitur

Fitur yang dikerjakan adalah **pencarian judul catatan + empty state** pada salinan
aplikasi Minggu 7 di `09-week-9-ai-assisted-development/`. Aplikasi Minggu 7 tidak
diedit. Semua perubahan kode fitur dan test berada di folder Minggu 9.

Siklus yang dijalankan:

`prompt → generate → verify → test → refactor → explain`

## 1. Prompt 5 slot

```text
Peran: senior Flutter developer.

Konteks: aplikasi catatan offline-first, feature-first Clean Architecture
(presentation -> domain <- data), Riverpod AsyncNotifier, GoRouter, SQLite.
Project ini adalah salinan aplikasi Minggu 7 di folder
09-week-9-ai-assisted-development.

Struktur fitur notes:
  lib/features/notes/
  ├── domain/{entities/note.dart, repositories/, usecases/}
  ├── data/{models/, repositories/}
  └── presentation/{providers/notes_providers.dart, pages/notes_page.dart, widgets/}

Entity Note: { int? id, String title, String body, DateTime updatedAt, bool dirty }
Halaman daftar: notes_page.dart (ConsumerStatefulWidget), state list di notesProvider.

Tugas: tambahkan pencarian judul catatan di halaman daftar + empty state saat
 tidak ada hasil.

Batas: jangan mengubah dependency rule, jangan memanggil SQLite/Dio dari widget,
 jangan menambah package, maksimal 80 baris kode fitur, dan jangan memasukkan
 token/API key/password ke prompt.

Output: kode, minimal tiga test case, dan langkah uji manual.
```

Konteks yang diberikan hanya struktur folder, kontrak entity, dan batasan fitur.
Tidak ada token, password, API key, atau seluruh isi repository yang ditempel ke AI.

## 2. Output awal AI

Usulan awal memakai fungsi di layer presentation dan pencarian case-sensitive:

```dart
/// Filter catatan berdasarkan kata kunci pada judul.
List<Note> filterNotes(List<Note> notes, String query) {
  if (query.isEmpty) return notes;
  return notes.where((note) => note.title.contains(query)).toList();
}
```

Usulan UI memakai `TextField` dengan state query lokal, lalu menampilkan empty state
ketika hasil `filterNotes` kosong. API Dart yang dipakai memang ada, tetapi letak
aturan bisnis di widget melanggar batas layer yang sudah dibangun pada Minggu 7.

## 3. Verifikasi enam langkah

| Langkah | Hasil |
|---|---|
| Baca setiap baris | Fungsi awal mudah dibaca, tetapi filter berada di presentation dan belum punya normalisasi query. |
| Cek import lintas layer | Tidak ada import Flutter/Dio/SQLite di domain setelah refactor. |
| Cek API nyata | `contains`, `where`, `toList`, dan API Riverpod yang dipakai tersedia pada dependency project. |
| `flutter analyze` | 0 issue setelah implementasi final. |
| Test tambahan | Test case huruf besar/kecil awalnya merah; setelah perbaikan menjadi hijau. Test navigasi juga menemukan query provider yang tertinggal. |
| Uji manual | Query cocok, query tidak cocok, dan query kosong/spasi memiliki langkah uji di `screenshots/daftar-screenshot-manual.md`. |

## 4. Bug yang ditemukan dari output awal AI

### Filter case-sensitive

Dengan judul `Belajar Flutter` dan query `belajar`, implementasi awal menghasilkan
list kosong karena memakai `title.contains(query)` tanpa normalisasi.

Test yang membuktikan bug:

```dart
test('SearchNotes mengabaikan huruf besar/kecil', () {
  final results = search.call(notes: sample(), query: 'belajar');
  expect(results, hasLength(2));
});
```

Perbaikan final menormalisasi kedua sisi:

```dart
final keyword = query.trim().toLowerCase();
if (keyword.isEmpty) return notes;
return notes
    .where((note) => note.title.toLowerCase().contains(keyword))
    .toList();
```

### State query tertinggal ketika kembali dari detail

Verifikasi widget menemukan masalah kedua: provider query biasa tetap menyimpan
`flutter` ketika `NotesPage` dibuang oleh navigasi, sementara `TextEditingController`
pada halaman baru kembali kosong. Akibatnya daftar tetap terfilter tetapi kotak
pencarian terlihat kosong.

Red test tersimpan di
[`screenshots/terminal-red-test-navigation.txt`](../screenshots/terminal-red-test-navigation.txt).
Perbaikannya adalah menggunakan `NotifierProvider.autoDispose` untuk
`noteQueryProvider`. Test navigasi kemudian memastikan halaman daftar baru dimulai
dengan query kosong dan semua catatan tampil.

## 5. Refactor ke layer yang benar

Implementasi final terdiri dari:

- `lib/features/notes/domain/usecases/search_notes.dart` — aturan pencarian murni
  Dart, tanpa import Flutter, SQLite, atau Dio.
- `lib/features/notes/presentation/providers/notes_providers.dart` — wiring
  `SearchNotes`, state query Riverpod, dan auto-dispose query.
- `lib/features/notes/presentation/pages/notes_page.dart` — hanya mengirim query
  dan menampilkan hasil/empty state; controller dikelola dalam lifecycle widget.
- `test/search_filter_test.dart` — lima unit test dan dua widget test.

## 6. AI Prompt Challenge

Prompt review yang dipakai:

```text
Review kode search Flutter ini sebagai senior developer.
Konteks: feature-first (presentation->domain<-data), Riverpod, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 3 temuan dengan level blocker/saran dan alasan teknis.
```

Tiga temuan dan keputusan akhirnya ada di
[`ai-review-vs-keputusan.md`](ai-review-vs-keputusan.md). Satu temuan diterima dan
dibuktikan dengan test. Dua temuan ditolak karena tidak sesuai scope atau belum
memiliki masalah terukur.

## 7. Keputusan per file

| File | Keputusan |
|---|---|
| `lib/features/notes/domain/usecases/search_notes.dart` | Terima dan refactor: domain murni, trim, lowercase, query spasi dianggap kosong. |
| `lib/features/notes/presentation/providers/notes_providers.dart` | Terima dan rapikan: query menjadi provider auto-dispose. |
| `lib/features/notes/presentation/pages/notes_page.dart` | Terima dan refactor: widget hanya menampilkan hasil serta mengelola controller. |
| `test/search_filter_test.dart` | Terima: unit test untuk query cocok/tidak cocok/kosong/spasi dan widget test untuk empty state serta reset saat navigasi. |
| `07-week-7-clean-architecture/` | Tidak disentuh. Fitur Minggu 9 berjalan dari salinan di folder Minggu 9. |

## 8. Pemetaan konsep modul dan refleksi

### Yang AI kuasai dan yang harus diverifikasi

| Area | Penggunaan pada fitur ini | Sikap teknis |
|---|---|---|
| Kuat: boilerplate dan pola umum | Draft `TextField`, empty state, dan test dasar. | Dipakai sebagai titik awal, lalu dibaca dan diuji. |
| Lemah: logika bisnis dan edge case | Output awal menganggap `contains` sudah cukup, tetapi gagal pada perbedaan huruf besar/kecil. State query juga perlu diuji saat navigasi. | Tidak menerima klaim AI tanpa red test dan test widget. |
| Berbahaya: secret dan aturan keamanan | Tidak ada token, API key, password, atau kredensial yang diberikan ke AI. | Tidak meminta AI menulis atau memproses secret. |

### Refleksi

1. **Halusinasi atau kesalahan AI yang ditemukan:** output awal bukan memakai
   method fiktif, tetapi memiliki logika yang yakin namun salah. `contains` yang
   case-sensitive membuat query `belajar` tidak menemukan `Belajar Flutter`.
   Kesalahan dibuktikan dengan test merah yang mengharapkan dua hasil tetapi
   menerima list kosong.
2. **Prompt yang paling membantu:** prompt 5 slot dengan konteks layer,
   batasan tidak memanggil SQLite/Dio dari widget, dan output test. Batasan ini
   membantu menilai bahwa filter harus dipindahkan ke use case domain, bukan
   dibiarkan di `NotesPage`.
3. **Refactor yang dilakukan:** fungsi filter awal di presentation dipindahkan
   ke `SearchNotes` yang murni Dart. Query dipasang pada provider Riverpod dan
   dibuat auto-dispose agar tidak membawa filter lama ke halaman daftar baru.
4. **Keputusan tersulit:** menolak debounce dan pencarian `body`. Keduanya
   terdengar masuk akal, tetapi belum ada bukti performa dan tidak sesuai scope
   fitur yang diminta. Menambahkannya akan memperbesar state dan kontrak fitur
   tanpa kebutuhan yang terukur.

Refleksi ini ditulis berdasarkan hasil verifikasi kode dan test, bukan dengan
menyalin jawaban AI.
