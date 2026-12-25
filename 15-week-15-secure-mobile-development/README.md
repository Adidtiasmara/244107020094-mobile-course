# Laporan Minggu 15: Secure Mobile Development

## Identitas modul

| Item | Keterangan |
|---|---|
| Modul | Minggu 15: Secure Mobile Development |
| Project sumber | `14-week-14-deployment-monitoring/` |
| Versi | `1.1.1+4` |
| Workflow | `.github/workflows/security-week15.yml` |

## 1. Tujuan dan ruang lingkup

Meninjau keamanan Clean Notes dengan OWASP Mobile Top 10 (2024), memperbaiki temuan
prioritas, dan mencatat risiko sisa. Yang ditinjau adalah kode Dart, konfigurasi Android,
APK release, dependensi, dan riwayat Git. Server Gemini, JSONPlaceholder, dan Firebase tidak
diuji karena milik pihak lain.

## 2. Hasil

Dari 10 temuan, **7 diperbaiki**, 2 masih terbuka, dan 1 diterima.

| Perbaikan | Sebelum (Week 14) | Sesudah (Week 15) |
|---|---|---|
| SEC-001 API key | Terlihat di URL permintaan | Dikirim lewat header, redirect ditolak |
| SEC-002 Pesan error | Memuat SQL dan isi catatan | Pesan umum, log debug hanya tipe error |
| SEC-003 Jaringan | Base URL HTTP diterima | HTTP ditolak, sertifikat self-signed terbukti ditolak |
| SEC-004 Backup | `ALLOW_BACKUP` aktif | Backup dan transfer dimatikan |
| SEC-005 Izin | Dua izin layanan iklan ikut terpasang | Izin dihapus, CA pengguna tidak dipercaya kode native |
| SEC-006 Binary | Nama kelas terbaca di APK | Release memakai obfuscation |
| SEC-008 Siklus hidup key | Tidak bisa dihapus | Tombol **Hapus key** |

Masih terbuka: pembatasan key Firebase (SEC-007) dan keystore produksi (SEC-009).
Keputusan rilis: **boleh untuk beta terbatas, belum untuk rilis publik**.

## 3. Bukti

<table>
  <tr>
    <td align="center" valign="top" width="300"><strong>Halaman Keamanan</strong><br>
      <img src="screenshots/halaman-keamanan.png" width="260" alt="Halaman Keamanan dengan tiga uji lulus"><br>
      <sub>Tiga kontrol keamanan diuji langsung di HP pada build release, dan semuanya lulus.</sub></td>
    <td align="center" valign="top" width="300"><strong>API key palsu ditolak</strong><br>
      <img src="screenshots/key-ditolak.png" width="260" alt="Pesan API key ditolak di AI Chat"><br>
      <sub>Aplikasi menjelaskan masalahnya tanpa menampilkan key atau pesan mentah server.</sub></td>
    <td align="center" valign="top" width="300"><strong>Dialog dengan tombol hapus</strong><br>
      <img src="screenshots/dialog-hapus-key.png" width="260" alt="Dialog Atur API key dengan tombol Hapus key"><br>
      <sub>Key yang tersimpan bisa dihapus, tetapi nilainya tidak pernah ditampilkan.</sub></td>
  </tr>
</table>

Hasil probe, izin APK, dan flag manifest sebelum dan sesudah ada di
[`bukti-sebelum-sesudah.txt`](screenshots/bukti-sebelum-sesudah.txt).

### Demo penyimpanan di HP

API key palsu `FAKE_KEY_FOR_TEST` disimpan lewat aplikasi, lalu file dibaca dengan `run-as`
pada build debug milik sendiri.

```text
FlutterSharedPreferences.xml
  <string name="flutter.last_opened_at">2026-12-26T02:36:52.656143</string>

FlutterSecureStorage.xml
  <string name="..._ai_api_key">rOfnMXAnCpeR5CLT2kx1tFQe/w7pq/e1c1p/M3rPmtZ3vX+i9N2ESIpt39mp</string>
```

| Penyimpanan | Isi | Terbaca? |
|---|---|---|
| SharedPreferences | Waktu terakhir dibuka | Ya, teks biasa |
| Secure storage | API key palsu | Tidak, hanya ciphertext |
| SQLite | Catatan uji | Ya, sesuai risiko SEC-010 |

Setelah **Hapus key** ditekan, entri key hilang dari file. Pada build release, `run-as` ditolak
karena aplikasi tidak debuggable. Hasil lengkap: [`demo-penyimpanan.txt`](screenshots/demo-penyimpanan.txt).

## 4. Cara verifikasi

```bash
flutter analyze --fatal-infos
flutter test
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

| Pemeriksaan | Hasil |
|---|---|
| Analyze | Tanpa masalah |
| Test | 57 lulus, 20 di antaranya baru |
| Uji release di Infinix X6833B, Android 14 | Catatan lama tetap ada setelah pembaruan; Posts dan AI Chat berjalan |
| Demo `run-as` pada build debug | Key hanya terlihat sebagai ciphertext |

Workflow `security-week15.yml` mengulang pemeriksaan ini di setiap pull request, ditambah
pemindaian secret, laporan dependensi, dan pemeriksaan manifest APK.

### Halaman Keamanan

Pengaturan > **Keamanan** menjalankan kontrol yang sama dengan yang dipakai aplikasi:

| Uji | Yang dibuktikan |
|---|---|
| Alamat HTTP ditolak | `requireSecureBaseUrl` menolak `http://` (SEC-003) |
| Log tidak memuat token | Log hanya berisi metode, host, dan path |
| Secure storage dapat dihapus | Nilai uji tersimpan, terbaca, lalu benar-benar hilang (SEC-008) |

Uji memakai nilai palsu dan entri terpisah, sehingga API key pengguna tidak dibaca, ditampilkan,
atau diubah. Halaman ini membuktikan kontrolnya berjalan di perangkat, bukan bahwa aplikasi
bebas dari celah.

## 5. Konfigurasi

| Variabel | Fungsi | Rahasia? |
|---|---|---|
| `API_BASE_URL` | Alamat API, wajib HTTPS pada release | Tidak |
| `BETA_TOOLS` | Menampilkan tombol error uji | Tidak |

API key Gemini tidak pernah diberikan saat build. Pengguna membuatnya di Google AI Studio dan
memasukkannya lewat ikon kunci.

## 6. Industry challenge: inventaris laboratorium

Skenario: mahasiswa meminjam alat lewat aplikasi, dan laboran menyetujuinya.

| Aset kritis | Ancaman |
|---|---|
| Token laboran | Dicuri untuk menyetujui peminjaman palsu |
| Riwayat peminjaman dan identitas mahasiswa | Dibaca dengan mengganti ID pada permintaan (IDOR) |
| Status stok alat | Diubah tanpa jejak |

- **Kontrol wajib:** otorisasi peran dan kepemilikan data di server; token singkat di secure
  storage yang dicabut saat logout.
- **Risiko diterima:** tanpa certificate pinning pada rilis awal, karena rotasinya belum siap;
  daftar alat di-cache tanpa enkripsi, karena isinya publik.
- **Verifikasi satu sprint:** hari 1-2 threat model dan daftar endpoint; hari 3-6 test untuk
  401, 403, dan akses data milik orang lain; hari 7-8 perbaikan; hari 9-10 uji ulang.
- **Trade-off:** token singkat membuat laboran lebih sering login. Refresh token mengurangi
  gangguan itu, tetapi menambah pekerjaan backend. Otorisasi server didahulukan karena
  pinning tidak melindungi dari akun sah yang menyalahgunakan akses.

## 7. Refleksi

1. **Risiko paling berdampak:** API key di URL, karena bocor tanpa perlu menyentuh HP
   pengguna dan dapat langsung dipakai orang lain.
2. **Kontrol yang gagal atau belum ada:** secure storage sudah dipakai, tetapi perlindungannya
   hilang saat key dimasukkan ke URL. Perbaikan diurutkan dari kredensial, isi catatan, lalu
   konfigurasi build.
3. **Hasil AI yang ditolak:** dugaan bahwa log Dio bocor di build release. Logcat menunjukkan
   log itu tidak ada, dan kode Dio membuktikan sebabnya.
4. **Risiko sisa yang diterima:** catatan belum dienkripsi, karena aplikasi masih beta dengan
   data uji. Keputusan ini berubah jika aplikasi menyimpan data pribadi asli.

## Dokumentasi

- [`docs/threat-model.md`](docs/threat-model.md): aset, ancaman, kontrol, dan risiko awal.
- [`docs/security-review.md`](docs/security-review.md): temuan, bukti, mitigasi, dan AI Challenge.
- [`docs/risk-register.md`](docs/risk-register.md): risiko sisa dan keputusannya.
