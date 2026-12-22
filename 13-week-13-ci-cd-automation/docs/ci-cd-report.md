# CI/CD Report — Minggu 13

## Pipeline

Workflow `.github/workflows/flutter-ci.yml` memakai event `push`, `pull_request`, dan
`workflow_dispatch`. Pipeline menjalankan job `test-and-build` pada Ubuntu dengan
Flutter 3.47.6.

## Tahap pipeline

| Tahap | Perintah/Action | Tujuan |
|---|---|---|
| Checkout | `actions/checkout@v4` | Mengambil commit yang sedang diperiksa |
| Setup | `subosito/flutter-action@v2` | Menyamakan versi Flutter |
| Dependencies | `flutter pub get` | Mengambil dependency terkunci |
| Format | `dart format --output=none --set-exit-if-changed .` | Menolak format yang berubah |
| Analyze | `flutter analyze --fatal-infos` | Menolak issue analyzer dan info fatal |
| Test | `flutter test --coverage` | Menjalankan suite dan menghasilkan coverage |
| Android runner | `flutter create . --platforms=android` | Membuat platform yang tidak disimpan di repo |
| Build APK | `flutter build apk --release` | Artifact instalasi internal |
| Build AAB | `flutter build appbundle --release` | Artifact distribusi Play Store |
| Upload | `actions/upload-artifact@v4` | Menyimpan APK dan AAB selama 7 hari |

## Permission dan concurrency

```yaml
permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

Workflow hanya mendapat akses baca source. Run lama pada ref yang sama dibatalkan
ketika commit baru masuk.

## Versioning

```yaml
version: 1.1.0+2
```

Tag release harus diarahkan ke commit yang sudah lulus pipeline. Build number dinaikkan
untuk setiap artifact baru.

## Risiko keamanan

- API key dan credential tidak ditulis di workflow.
- Signing produksi tidak dijalankan pada pull request.
- Keystore produksi harus disimpan sebagai GitHub Actions Secret pada workflow release.
- Log tidak boleh mencetak nilai secret.
- `--dart-define` bukan tempat aman untuk API key client-side.

## Artifact

Artifact bernama `android-builds` berisi:

```text
build/app/outputs/flutter-apk/app-release.apk
build/app/outputs/bundle/release/app-release.aab
```

## Pemeriksaan lokal

```text
flutter analyze: No issues found!
dart format: 48 files, 0 changed
flutter test: 29 tests passed
```

Screenshot workflow GitHub dan artifact diambil setelah workflow berjalan pada branch
atau pull request yang sebenarnya.
