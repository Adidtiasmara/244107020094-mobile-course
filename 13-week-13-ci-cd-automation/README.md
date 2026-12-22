# Laporan Minggu 13 — CI/CD dan Otomatisasi

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 13 — CI/CD dan Otomatisasi |
| Project sumber | `12-week-12-testing-quality-assurance/` |
| Project yang dipipeline | `13-week-13-ci-cd-automation/` |
| Versi aplikasi | `1.1.0+2` |
| Workflow utama | `.github/workflows/flutter-ci.yml` |
| Status | Workflow berhasil dan artifact tersedia |

## 1. Ruang lingkup

Week 13 memakai salinan aplikasi Week 12 agar project sebelumnya tidak berubah.
Pipeline GitHub Actions menjalankan pemeriksaan kode, test, build Android, dan upload
artifact secara otomatis.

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

Workflow dijalankan melalui push ke `main`, pull request menuju `main`, atau
`workflow_dispatch`. Permission dibatasi:

```yaml
permissions:
  contents: read
```

Concurrency membatalkan run lama pada ref yang sama agar runner dan artifact tidak
terbuang untuk commit yang sudah tidak terbaru.

## 3. Pemeriksaan pipeline

Step pemeriksaan:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
```

Hasil lokal:

```text
flutter analyze
No issues found!

dart format
Formatted 48 files (0 changed).

flutter test
00:11 +29: All tests passed!
```

## 4. Build dan artifact

Platform Android tidak disimpan di repository. Workflow membuat runner Android di CI:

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

Artifact disimpan selama 7 hari. APK digunakan untuk instalasi internal dan AAB
adalah format distribusi Google Play.

## 5. Versioning dan keamanan

Versi project:

```yaml
version: 1.1.0+2
```

Build number dinaikkan untuk setiap artifact baru. API key, password, keystore, dan
credential signing tidak disimpan di repository atau dicetak ke log. Signing produksi
harus memakai GitHub Actions Secrets pada workflow release yang dibatasi.

## 6. Bukti workflow

Workflow Week 13 berhasil dijalankan pada Pull Request #18 dan merge ke `main`.
Semua step build berwarna hijau dan artifact `android-builds` tersedia.

<table>
  <tr>
    <td align="center"><strong>Workflow berhasil</strong><br><br>
      <img src="screenshots/actions-success.jpeg" width="360" alt="Daftar workflow GitHub Actions Week 13 berhasil"></td>
    <td align="center"><strong>Semua step hijau</strong><br><br>
      <img src="screenshots/actions-steps-green.jpeg" width="360" alt="Step CI CD Week 13 berwarna hijau"></td>
  </tr>
  <tr>
    <td align="center"><strong>Artifact APK</strong><br><br>
      <img src="screenshots/actions-artifact.jpeg" width="360" alt="Artifact android-builds tersedia"></td>
    <td align="center"><strong>Commit dan Pull Request</strong><br><br>
      <img src="screenshots/actions-commit.jpeg" width="360" alt="Pull Request Week 13 dan commit pemicu workflow"></td>
  </tr>
</table>

Workflow menampilkan satu warning deprecation Node.js dari GitHub Actions, tetapi job
`test-and-build` tetap berhasil dan artifact dapat diunduh.

## 7. Refleksi

1. Pemeriksaan otomatis menemukan kegagalan lebih awal sebelum perubahan dapat merge.
   Format, analyze, test, dan build dijalankan pada runner bersih.
2. Saat build gagal, informasi yang dibutuhkan adalah step yang gagal, commit SHA,
   versi Flutter/Dart, log Gradle, dan artifact/log dari run tersebut.
3. Pemeriksaan manual masih diperlukan untuk review UI, instalasi APK, perilaku pada
   device nyata, release signing, permission, dan keputusan rilis produksi.
4. Signing produksi dipisahkan agar material sensitif tidak masuk ke workflow biasa.

## Dokumentasi pendukung

- [`docs/ci-cd-report.md`](docs/ci-cd-report.md) — laporan pipeline, versioning, artifact, dan risiko.
- [`screenshots/daftar-screenshot-manual.md`](screenshots/daftar-screenshot-manual.md) — daftar bukti Actions.
- [`screenshots/terminal-ci-local.txt`](screenshots/terminal-ci-local.txt) — hasil pemeriksaan lokal.
