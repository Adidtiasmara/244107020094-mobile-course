<div align="center">

# Pemrograman Mobile

**Portofolio praktikum Flutter, dari widget dasar sampai aplikasi yang dirilis, dipantau, dan diamankan**

Jurusan Teknologi Informasi · Politeknik Negeri Malang

[![Flutter](https://img.shields.io/badge/Flutter-3.47.6-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Monitoring-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)](https://firebase.google.com/)
[![Progres](https://img.shields.io/badge/Progres-15%20dari%2016-2E7D32?style=for-the-badge)](#progres-modul)

[Aplikasi](#clean-notes) · [Progres](#progres-modul) · [Ringkasan](#ringkasan-mingguan) · [CI/CD](#cicd) · [Cara Menjalankan](#cara-menjalankan)

</div>

---

## Identitas

| | |
|---|---|
| **Nama** | Muhammad Firman Aditiasmara |
| **NIM** | 244107020094 |
| **Program Studi** | D4 Teknik Informatika |
| **Institusi** | Politeknik Negeri Malang |

## Clean Notes

Aplikasi catatan offline-first yang dikembangkan bertahap sejak Minggu 5. Mulai Minggu 9,
setiap minggu memakai salinan baru agar hasil sebelumnya tetap bisa dibandingkan.

<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="14-week-14-deployment-monitoring/screenshots/beta-main-flow.png" width="190" alt="Catatan ditemukan lewat pencarian"><br>
      <strong>Catatan</strong><br>
      <sub>Tambah dan cari tanpa internet</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="10-week-10-ai-feature-integration/screenshots/ai-chat-streaming.jpeg" width="190" alt="Percakapan dengan Asisten Catatan"><br>
      <strong>Asisten AI</strong><br>
      <sub>Jawaban streaming dari Gemini</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="14-week-14-deployment-monitoring/screenshots/monitoring-log.png" width="190" alt="Halaman Monitoring dengan log uji"><br>
      <strong>Monitoring</strong><br>
      <sub>Crashlytics dan Analytics</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="15-week-15-secure-mobile-development/screenshots/halaman-keamanan.png" width="190" alt="Halaman Keamanan dengan tiga uji lulus"><br>
      <strong>Keamanan</strong><br>
      <sub>Uji kontrol langsung di HP</sub>
    </td>
  </tr>
</table>

| 57 test | 10 temuan | 4 workflow | 1.1.1+4 |
|:---:|:---:|:---:|:---:|
| lulus di versi terakhir | keamanan, 7 diperbaiki | GitHub Actions | versi terakhir |

### Teknologi

| Kebutuhan | Teknologi |
|---|---|
| State dan navigasi | Riverpod, GoRouter |
| Jaringan dan AI | Dio, http, Gemini API |
| Penyimpanan | SQLite, SharedPreferences, flutter_secure_storage |
| Rilis dan monitoring | Firebase App Distribution, Crashlytics, Analytics |
| Kualitas | flutter_test, integration_test, GitHub Actions |

## Progres Modul

| Minggu | Topik | Status | Laporan |
|:---:|:---|:---:|:---:|
| 01 | Mobile Development Ecosystem & Flutter Refresh | ✅ | [Buka](./01-week-1-mobile-development-ecosystem-flutter-refresh/README.md) |
| 02 | Declarative UI & Responsive Design | ✅ | [Buka](./02-week-2-declarative-ui-responsive-design/README.md) |
| 03 | Navigation & State Management | ✅ | [Buka](./03-week-3-navigation-state-management/README.md) |
| 04 | Networking & REST API | ✅ | [Buka](./04-week-4-networking-rest-api/README.md) |
| 05 | Local Storage & Offline-First | ✅ | [Buka](./05-week-5-local-storage-offline-first/README.md) |
| 06 | Authentication, Security & FCM | ✅ | [Buka](./06-week-6-authentication-security-fcm/README.md) |
| 07 | Clean Architecture | ✅ | [Buka](./07-week-7-clean-architecture/README.md) |
| 08 | Mid Project Review & Code Review | ✅ | [Buka](./08-week-8-mid-project-review/README.md) |
| 09 | AI-Assisted Development | ✅ | [Buka](./09-week-9-ai-assisted-development/README.md) |
| 10 | AI Feature Integration | ✅ | [Buka](./10-week-10-ai-feature-integration/README.md) |
| 11 | Performance Optimization | ✅ | [Buka](./11-week-11-performance-optimization/README.md) |
| 12 | Testing & Quality Assurance | ✅ | [Buka](./12-week-12-testing-quality-assurance/README.md) |
| 13 | CI/CD & Automation | ✅ | [Buka](./13-week-13-ci-cd-automation/README.md) |
| 14 | Deployment & Monitoring | ✅ | [Buka](./14-week-14-deployment-monitoring/README.md) |
| 15 | Secure Mobile Development | ✅ | [Buka](./15-week-15-secure-mobile-development/README.md) |
| 16 | Final Project Expo | ⬜ | [Buka](./16-week-16-final-project-expo/README.md) |

<sub>✅ Selesai · 🟡 Selesai, menunggu peer review · ⬜ Belum mulai</sub>

## Ringkasan Mingguan

Klik setiap bagian untuk membuka ringkasannya.

<details>
<summary><strong>Minggu 1–4: Dasar Flutter</strong></summary>

<br>

| Minggu | Hasil utama |
|:---:|:---|
| 01 | Environment Android siap, latihan Dart, dan aplikasi profil mahasiswa |
| 02 | Halaman Academic Overview yang responsif, tema terang/gelap, dan widget test |
| 03 | Navigasi GoRouter dan daftar tugas Riverpod dengan filter |
| 04 | Klien Dio, repository pattern, infinite scroll, dan halaman komentar |

</details>

<details>
<summary><strong>Minggu 5–8: Data dan Arsitektur</strong></summary>

<br>

| Minggu | Hasil utama |
|:---:|:---|
| 05 | CRUD catatan SQLite, cache-first read, dan sinkronisasi last-write-wins |
| 06 | Secure storage, refresh token otomatis, guard route, dan notifikasi FCM |
| 07 | Refactor menjadi domain, data, dan presentation, dengan error yang ramah pengguna |
| 08 | Alur Pull Request dan CI pertama; dari 5 temuan review AI, 3 diterima dan 2 ditolak |

</details>

<details>
<summary><strong>Minggu 9–12: AI, Performa, dan Kualitas</strong></summary>

<br>

| Minggu | Hasil utama | Test |
|:---:|:---|:---:|
| 09 | Pencarian catatan, dengan siklus prompt, verifikasi, dan red test | 22 |
| 10 | Asisten Catatan Gemini dengan streaming dan jawaban cadangan | 27 |
| 11 | Rebuild lebih sedikit, histori chat dibatasi, dan request tidak ganda | 29 |
| 12 | Integration test dengan screenshot otomatis dan laporan coverage | 29 |

</details>

<details>
<summary><strong>Minggu 13–15: Rilis dan Keamanan</strong></summary>

<br>

| Minggu | Hasil utama | Test |
|:---:|:---|:---:|
| 13 | Pipeline format, analyze, test, serta build APK dan AAB | 29 |
| 14 | Beta lewat Firebase App Distribution, Crashlytics, dan Analytics | 37 |
| 15 | Review OWASP Mobile Top 10, hardening, threat model, dan risk register | 57 |

**Keputusan rilis saat ini:** layak untuk beta terbatas, belum untuk rilis publik. Alasannya
ada di [risk register](./15-week-15-secure-mobile-development/docs/risk-register.md).

</details>

## CI/CD

| Workflow | Yang diperiksa |
|---|---|
| [`ci.yml`](.github/workflows/ci.yml) | Format, analyze, dan test Minggu 7 serta 9–15 di setiap Pull Request |
| [`flutter-ci.yml`](.github/workflows/flutter-ci.yml) | Test dan build APK/AAB Minggu 13 |
| [`release-candidate-week14.yml`](.github/workflows/release-candidate-week14.yml) | Build AAB kandidat beta Minggu 14 |
| [`security-week15.yml`](.github/workflows/security-week15.yml) | Secret, test, obfuscation, dan manifest APK Minggu 15 |

## Cara Menjalankan

```bash
git clone https://github.com/Adidtiasmara/244107020094-mobile-course.git
cd 244107020094-mobile-course/15-week-15-secure-mobile-development
flutter pub get
flutter create . --platforms=android
flutter run
```

> [!NOTE]
> `flutter create` melengkapi file platform yang tidak disimpan di Git. Minggu 1, 7, dan 9–15
> menyimpan project yang bisa dijalankan.

> [!IMPORTANT]
> Asisten AI membutuhkan Gemini API key yang dimasukkan lewat ikon kunci di aplikasi. 

## Referensi

[Codelabs JTI Polinema](https://jti-polinema.github.io/flutter-codelab/) ·
[Flutter](https://docs.flutter.dev/) ·
[Dart](https://dart.dev/guides) ·
[Riverpod](https://riverpod.dev/docs) ·
[OWASP Mobile Top 10](https://owasp.org/www-project-mobile-top-10/)
