# Laporan Minggu 14 — Deployment dan Monitoring

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 14 — Deployment dan Monitoring |
| Project sumber | `13-week-13-ci-cd-automation/` |
| Project kandidat beta | `14-week-14-deployment-monitoring/` |
| Versi | `1.1.0+3` |
| Candidate workflow | `.github/workflows/release-candidate-week14.yml` |
| Status | Kandidat beta sudah dibagikan ke satu tester lewat Firebase App Distribution |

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
karena belum memakai signing production. Yang dibagikan ke tester adalah APK dari
versi yang sama, lihat bagian 4.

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
atau distribusi privat yang disetujui dosen.

**Jalur yang dipakai:** Firebase App Distribution. Pada 26 Desember 2026, APK
`1.1.0 (3)` dibagikan ke satu tester dan dipasang dari undangan. Play Console tidak
dipakai karena AAB masih ditandatangani dengan debug key. Catatan rilis ada di
[`docs/release-notes.md`](docs/release-notes.md).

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

## 7. Bukti

Diuji di Infinix X6833B (Android 14) dengan APK release.
Lima screenshot aplikasi pertama diambil dari build uji yang dipasang lewat USB;
versi yang sama kemudian dibagikan lewat Firebase App Distribution.

<table>
  <tr>
    <td align="center" valign="top" width="240"><strong>Aplikasi terpasang di HP uji</strong><br>
      <img src="screenshots/beta-installation.png" width="220" alt="Aplikasi terpasang di HP uji"><br>
      <sub>Build release terbuka normal. Daftar masih kosong karena baru dipasang.</sub></td>
    <td align="center" valign="top" width="240"><strong>Tambah dan cari catatan</strong><br>
      <img src="screenshots/beta-main-flow.png" width="220" alt="Tambah dan cari catatan"><br>
      <sub>Catatan uji tersimpan dan ditemukan lewat kata kunci “Week14”.</sub></td>
    <td align="center" valign="top" width="240"><strong>AI Chat dengan jawaban fallback</strong><br>
      <img src="screenshots/beta-ai-chat.png" width="220" alt="AI Chat dengan jawaban fallback"><br>
      <sub>Tanpa API key, aplikasi menjelaskan penyebabnya dan memberi jawaban cadangan.</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="240"><strong>Posts dari cache saat offline</strong><br>
      <img src="screenshots/beta-offline-fallback.png" width="220" alt="Posts dari cache saat offline"><br>
      <sub>Saat jaringan diputus, muncul pesan gagal dan data tetap tampil dari cache.</sub></td>
    <td align="center" valign="top" width="240"><strong>Halaman Monitoring dan log uji</strong><br>
      <img src="screenshots/monitoring-log.png" width="220" alt="Halaman Monitoring dan log uji"><br>
      <sub>Status Firebase aktif. Event Analytics dan error uji tercatat beserta jamnya.</sub></td>
    <td align="center" valign="top" width="240"><strong>Unduh dari App Distribution</strong><br>
      <img src="screenshots/beta-download.png" width="220" alt="Halaman unduh App Distribution di HP"><br>
      <sub>Tester membuka undangan di HP dan mengunduh versi 1.1.0 (3).</sub></td>
  </tr>
</table>

<p align="center">
  <strong>Rilis di Firebase App Distribution</strong><br>
  <img src="screenshots/beta-distribution.png" width="720" alt="Status rilis 1.1.0 (3) di App Distribution"><br>
      <sub>Satu tester diundang, menerima undangan, dan mengunduh aplikasi.</sub>
</p>

<p align="center">
  <strong>Workflow Release Candidate Week 14 berhasil</strong><br>
  <img src="screenshots/release-workflow-success.png" width="720" alt="Workflow Release Candidate Week 14 berstatus Success"><br>
      <sub>Format, analyze, test, dan build AAB lulus dalam 6 menit 1 detik.</sub>
</p>

<p align="center">
  <strong>Artifact AAB kandidat beta</strong><br>
  <img src="screenshots/release-artifact-aab.png" width="720" alt="Artifact week14-beta-aab di GitHub Actions"><br>
      <sub>Workflow menyimpan <code>week14-beta-aab</code> (51,8 MB) selama 14 hari.</sub>
</p>

<p align="center">
  <strong>Event <code>beta_feedback_sent</code> di Analytics DebugView</strong><br>
  <img src="screenshots/analytics-event.png" width="720" alt="Event beta_feedback_sent di Analytics DebugView"><br>
      <sub>Event dari HP uji diterima Analytics: 7 kali dalam 30 menit terakhir.</sub>
</p>

Commit kandidat, link workflow, dan data error uji dari Crashlytics tercatat di
[`docs/release-report.md`](docs/release-report.md).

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
