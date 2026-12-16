# Review Checklist — Minggu 8

## 1. Audit riwayat Git

Hasil `git log --oneline`, `git branch -a`, `git status` (sebelum Minggu 8):

- 33 commit, **semua langsung ke `main`**, tidak pernah ada branch lain.
- Ada merge commit `Merge branch 'main' of github.com:...` dua kali — tanda lupa
  `git pull` sebelum push (bukan hasil PR).
- Sebagian besar pesan commit belum memakai format conventional.

### Tabel perbaikan pesan commit (before → after)

| Before | After (usulan) | Alasan |
|--------|----------------|--------|
| `upd: week 3,5,6 update readme dan stuktur repository` | `docs: perbarui README dan struktur repo minggu 3, 5, 6` | `upd` bukan tipe konvensional, ada typo `stuktur`, dan satu commit mencampur README + struktur. |
| `screenshot update and modified week 5` | `docs(week5): perbarui screenshot` | Tanpa tipe, deskripsi kabur ("update and modified"), tidak bisa di-revert per logika. |
| `ignore update` | `chore: perbarui .gitignore folder minggu 3` | Tidak menjelaskan apa yang di-ignore/diubah; reviewer harus buka diff untuk tahu isinya. |

Pesan yang sudah benar sejak awal (dipertahankan sebagai contoh):
`feat: create week 1 Flutter profile app`, `feat(week5): CRUD, preferensi, dan offline-first`.

## 2. Kesiapan tengah semester

Struktur proyek yang direview: `07-week-7-clean-architecture/` (refactor
`week5_offline_notes` dari Minggu 7).

| Aspek | Status | Bukti |
|-------|--------|-------|
| Struktur feature-first (domain/data/presentation) | ✅ | `lib/features/{notes,posts,settings}`, `lib/core`, `lib/infra` |
| Grep sterilitas #1 — presentation bebas Dio/SQLite/Prefs | ✅ nol hasil | `grep -rn -E "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode" lib/features/*/presentation` → 0 |
| Grep sterilitas #2 — domain bebas import framework | ✅ nol hasil | `grep -rn -E "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase" lib/features/*/domain lib/core` → 0 |
| `flutter analyze` | ✅ 0 issue (lokal, Flutter 3.47.6) | `screenshots/flutter-test.jpeg` |
| `dart format --set-exit-if-changed .` | ✅ bersih (36 file) | file yang sama |
| `flutter test` | ✅ 15/15 (10 lama + 5 baru) | file yang sama |
| Repo bisa di-build dari clone baru | ✅ sejak PR-1 | `pubspec.yaml` + `analysis_options.yaml` ter-commit (sebelumnya di-ignore `.gitignore`) |
| README, cara jalan, screenshot | ⚠️ | README, cara jalan, dan screenshot error judul kosong, terminal, daftar PR, serta CI berhasil tersedia; screenshot catatan tersimpan dan detail PR masih pending |
| CI GitHub Actions | ✅ sejak PR #7 | Run pada PR #6 gagal di `flutter analyze` (8 issue `deprecated_member_use` karena runner memakai Flutter 3.50.3, `screenshots/pr.jpeg`). PR #7 mengunci CI ke Flutter 3.47.6 dan check-nya hijau (`screenshots/ci-berhasil.png`) |
| Peer review sejawat | ❌ | Belum ada review GitHub yang tercatat; lihat bagian 3 |
| PR kecil (< 300 baris) + commit konvensional | ✅ | PR #2 sampai #5, masing-masing satu tujuan |

Yang dinilai di titik ini bukan jumlah fitur, tetapi fondasi paruh kedua: dependency
rule terjaga, gate mesin hijau, dan alur issue, branch, PR, serta review memiliki bukti.

## 3. Status peer review

Pemeriksaan GitHub pada 16 Desember 2026 menunjukkan PR #2 sampai #6 sudah
merged, tetapi belum ada review sejawat yang tercatat pada PR tersebut. Karena itu
checklist di bawah belum boleh ditandai selesai. Codelab mewajibkan reviewer
checkout branch, menjalankan aplikasi dan test, lalu memberikan komentar yang dapat
ditindaklanjuti sebelum merge.

Minimal yang harus dihasilkan reviewer:

- [ ] **2 temuan kebenaran**: null safety (`note.id!` di `notes_page.dart`), state
      `AsyncValue`, jalur error sync (`SyncNotes`), atau edge case judul spasi.
- [ ] **1 temuan arsitektur**: tidak ada import lintas layer, repository tidak dibuat
      manual di widget, dan entity tidak bocor ke UI.
- [ ] **1 temuan test**: kasus sukses dan gagal tersedia, serta fake tidak menutupi
      perilaku nyata.
- [ ] **1 saran keterbacaan**: saran opsional yang tetap spesifik dan dapat diterapkan.
- [ ] **Keputusan akhir**: `Approve` atau `Request changes`, dengan pola observasi,
      dampak, dan usulan konkret.
- [ ] **Bukti**: tautan komentar atau screenshot halaman review GitHub.

Issue #1 juga masih terbuka di GitHub. PR #3 mencantumkan `Closes #1`, tetapi PR
tersebut ditargetkan ke `develop`, bukan branch default `main`, sehingga penutupan
issue perlu diverifikasi dan dilakukan dari GitHub.

## 4. Refactoring challenge Minggu 8

- [ ] Semua komentar *request changes* dari peer reviewer diterapkan sampai approve.
      Perbaikan dari review AI sudah diterapkan, tetapi belum menggantikan review
      sejawat.
- [x] Temuan gaya yang berulang dipindah ke otomatisasi: `dart format` + CI
      (`.github/workflows/ci.yml`).
- [x] Pekerjaan dipecah menjadi PR kecil: PR #2 sampai #5 masing-masing memiliki
      satu tujuan dan perubahan di bawah 300 baris menurut catatan PR.
