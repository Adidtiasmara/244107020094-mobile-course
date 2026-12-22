# Laporan Minggu 13 — CI/CD dan Otomatisasi

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 13 — CI/CD dan Otomatisasi |
| Project sumber | `12-week-12-testing-quality-assurance/` |
| Project yang dipipeline | `13-week-13-ci-cd-automation/` |
| Versi aplikasi | `1.1.0+2` |
| Workflow utama | `.github/workflows/flutter-ci.yml` |
| Status | Workflow dan build artifact siap dijalankan di GitHub Actions |

## 1. Ruang lingkup

Week 13 memakai salinan aplikasi Week 12 agar project sebelumnya tidak berubah.
Project ini menambahkan pipeline GitHub Actions untuk menjalankan pemeriksaan kode,
test, build Android, dan upload artifact.

Alur pipeline:

```text
commit / pull request
        ↓
checkout source
        ↓
setup Flutter 3.47.6
        ↓
pub get → format → analyze → test coverage
        ↓
generate Android runner di CI
        ↓
build APK release + AAB release
        ↓
upload artifact 7 hari
```

## 2. Workflow CI/CD

Workflow berada di:

```text
.github/workflows/flutter-ci.yml
```

Workflow dijalankan ketika:

- push ke branch `main` yang mengubah project Week 13;
- pull request menuju `main` yang mengubah project Week 13;
- workflow dijalankan manual melalui `workflow_dispatch`.

Permission dibatasi dengan:

```yaml
permissions:
  contents: read
```

Concurrency membatalkan run lama pada branch/ref yang sama agar runner dan artifact
tidak terbuang untuk commit yang sudah tidak terbaru.

## 3. Pemeriksaan pipeline

Step pemeriksaan:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
```

Hasil lokal dari salinan Week 12:

```text
flutter analyze
No issues found!

dart format
Formatted 48 files (0 changed).

flutter test
00:12 +29: All tests passed!
```

## 4. Build dan artifact

Platform Android tidak disimpan di repository. Workflow membuat runner Android di
CI dengan:

```powershell
flutter create . --platforms=android
```

Setelah pemeriksaan lulus, workflow membangun:

```powershell
flutter build apk --release
flutter build appbundle --release
```

Artifact yang diupload:

```text
android-builds
├── app-release.apk
└── app-release.aab
```

Artifact disimpan selama 7 hari dan dapat diunduh dari halaman GitHub Actions run.
APK digunakan untuk instalasi dan uji internal. AAB digunakan sebagai format
distribusi Google Play.

## 5. Versioning

Versi project Week 13:

```yaml
version: 1.1.0+2
```

- `1.1.0` adalah versi fitur minor yang tetap kompatibel.
- `2` adalah build number.
- Build number perlu dinaikkan untuk setiap artifact yang akan diunggah ulang.
- Tag release harus dibuat hanya pada commit yang sudah lulus pipeline.

## 6. Secret dan keamanan

Workflow tidak menyimpan API key Gemini, password, keystore, atau credential signing.
Secret tidak diperlukan untuk test dan build debug/release tanpa signing produksi.

Untuk release bertanda tangan, keystore dan password harus dimasukkan sebagai GitHub
Actions Secrets pada workflow release yang dibatasi. Secret tidak boleh digunakan
pada pull request dari fork dan tidak boleh dicetak ke log.

Nilai konfigurasi publik boleh memakai `--dart-define`, tetapi API key tetap tidak
boleh dimasukkan ke aplikasi client karena dapat diekstrak dari APK.

## 7. Bukti workflow

Screenshot yang perlu diambil dari GitHub Actions:

- workflow run berhasil pada tab Actions;
- semua step format, analyze, test, dan build hijau;
- artifact `android-builds` dapat diunduh;
- commit atau PR yang memicu run terlihat pada halaman run.

Simpan bukti di folder `screenshots/`. Jangan masukkan secret atau credential ke
screenshot.

## 8. Refleksi

1. Pemeriksaan otomatis menemukan kegagalan lebih awal sebelum perubahan dapat
   dianggap siap merge. Format, analyze, test, dan build dijalankan pada runner yang
   bersih sehingga hasilnya tidak bergantung pada cache komputer lokal.
2. Saat build gagal, informasi yang dibutuhkan adalah step yang gagal, commit SHA,
   versi Flutter/Dart, log Gradle, dan artifact/log dari run tersebut.
3. Pemeriksaan manual masih diperlukan untuk review UI, instalasi APK, perilaku pada
   device nyata, release signing, permission, dan keputusan rilis produksi.
4. Workflow pull request hanya memeriksa kualitas dan build. Signing produksi sengaja
   dipisahkan agar material sensitif tidak masuk ke workflow biasa.

## Dokumentasi pendukung

- [`docs/ci-cd-report.md`](docs/ci-cd-report.md) — laporan pipeline, versioning, artifact, dan risiko.
- [`screenshots/daftar-screenshot-manual.md`](screenshots/daftar-screenshot-manual.md) — daftar bukti Actions.
- [`screenshots/terminal-ci-local.txt`](screenshots/terminal-ci-local.txt) — hasil pemeriksaan lokal.
