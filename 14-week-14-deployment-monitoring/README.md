# Laporan Minggu 14 — Deployment dan Monitoring

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 14 — Deployment dan Monitoring |
| Project sumber | `13-week-13-ci-cd-automation/` |
| Project kandidat beta | `14-week-14-deployment-monitoring/` |
| Versi | `1.1.0+3` |
| Candidate workflow | `.github/workflows/release-candidate-week14.yml` |
| Status | Kandidat beta dan laporan monitoring siap diverifikasi di layanan distribusi |

## 1. Ruang lingkup

Week 14 memakai salinan aplikasi Week 13 dan menaikkan build number dari `1.1.0+2`
menjadi `1.1.0+3`. Project Week 13 tetap tidak diubah.

Fokus Week 14:

- menyiapkan kandidat beta yang dapat ditelusuri ke commit;
- membangun AAB release melalui GitHub Actions;
- menyimpan artifact kandidat beta selama 14 hari;
- menyiapkan release report, risiko, dan rencana monitoring;
- mendokumentasikan batasan Firebase/Play Console tanpa membuat bukti dashboard palsu.

## 2. Candidate release

Version candidate:

```yaml
version: 1.1.0+3
```

Candidate harus dikaitkan dengan:

- commit SHA pada Pull Request;
- hasil `flutter analyze` dan `flutter test`;
- artifact AAB dari workflow `Release Candidate Week 14`;
- catatan batasan signing dan distribusi.

Workflow membuat artifact:

```text
week14-beta-aab
└── app-release.aab
```

AAB ini adalah kandidat untuk internal QA. Artifact belum dianggap rilis produksi
karena belum memakai signing production dan belum didistribusikan melalui Play
Console atau Firebase App Distribution.

## 3. Pemeriksaan lokal

```powershell
cd 14-week-14-deployment-monitoring
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
flutter build appbundle --release
```

Hasil test dan analyzer dari project sumber Week 13 dipertahankan sebagai baseline.
Hasil final Week 14 dicatat di `screenshots/terminal-release-candidate.txt` setelah
verifikasi lokal dijalankan.

## 4. Distribusi beta

Jalur utama yang disiapkan modul:

1. Buka Google Play Console.
2. Pilih track **Internal testing**.
3. Tambahkan tester melalui email atau grup.
4. Upload `app-release.aab` dari artifact `week14-beta-aab`.
5. Isi release notes dan tinjau peringatan console.
6. Bagikan opt-in link hanya kepada tester yang ditentukan.

Jika akses Play Console belum tersedia, alternatifnya adalah Firebase App Distribution
atau distribusi privat yang disetujui dosen. Bukti distribusi hanya boleh ditambahkan
setelah benar-benar dilakukan.

## 5. Monitoring dan telemetry

Aplikasi terhubung ke project Firebase `clean-notes-adidtiasmara` dengan ID aplikasi
`com.adidtiasmara.cleannotes`. Error uji non-fatal dari HP sudah diterima Crashlytics,
dan event `beta_feedback_sent` sudah terlihat di Analytics DebugView.

- Crashlytics mencatat Flutter fatal error dan error async yang tidak tertangani
  (`lib/infra/firebase_telemetry.dart`).
- Analytics mencatat event non-sensitif `beta_feedback_sent` saat tester menekan
  **Tandai umpan balik beta terkirim** di halaman Monitoring. Parameter `screen_name`
  berisi nama layar tempat tombol ditekan.
- Halaman Monitoring (**Pengaturan → Monitoring**) menampilkan status Firebase dan log
  setiap uji. Log ini mencatat pengiriman dari HP, bukan bukti penerimaan di server.
- Error uji non-fatal hanya bisa dikirim dari build uji:
  `flutter run --release --dart-define=BETA_TOOLS=true`.
- Pengumpulan ID iklan perangkat oleh Analytics dimatikan di `AndroidManifest.xml`.
- Isi catatan, email, token, API key, dan pengenal pengguna tidak dikirim sebagai
  parameter event.
- Error uji hanya dipicu pada perangkat beta, bukan pada data produksi.

## 6. Risiko release

| Risiko | Mitigasi |
|---|---|
| Build belum signed production | Kandidat hanya untuk internal QA; signing production dipisahkan ke workflow terbatas. |
| Crash setelah distribusi | Kirim error uji dan periksa laporannya di dashboard Crashlytics. |
| Data pribadi terkirim ke monitoring | Batasi event pada nama layar dan aksi agregat non-sensitif. |
| Artifact salah commit | Kaitkan AAB dengan commit SHA dan workflow run. |
| Distribusi terlalu luas | Mulai dari internal tester dan perluas hanya setelah triage. |

## 7. Bukti yang perlu diambil

- Workflow release candidate berhasil.
- Artifact `week14-beta-aab` tersedia.
- Version `1.1.0+3` terlihat pada source/workflow.
- Bukti instalasi dan uji pada device beta.
- Dashboard Crashlytics dan Analytics setelah event dan error uji benar-benar diterima.

Simpan screenshot di `screenshots/` dan jangan tampilkan secret, keystore, token,
email tester, atau data produksi.

## 8. Refleksi

1. Distribusi beta baru boleh diperluas setelah analyze, test, build, instalasi, dan
   uji alur utama lulus pada tester terbatas.
2. Rilis ditahan jika crash berdampak pada alur utama, ada data sensitif yang bocor,
   atau stack trace belum dapat direproduksi.
3. Monitoring tidak perlu mengirim isi catatan, API key, email, token, atau pengenal
   perangkat yang tidak diperlukan.
4. AI boleh membantu mengelompokkan log yang sudah disamarkan, tetapi hipotesisnya
   harus diverifikasi dengan stack trace, kode, test, dan reproduksi perangkat.

## Dokumentasi pendukung

- [`docs/release-report.md`](docs/release-report.md) — catatan kandidat, distribusi, monitoring, dan keputusan.
- [`docs/monitoring-ai-log.md`](docs/monitoring-ai-log.md) — penggunaan AI pada log yang disamarkan.
- [`screenshots/daftar-screenshot-manual.md`](screenshots/daftar-screenshot-manual.md) — bukti pipeline dan release.
