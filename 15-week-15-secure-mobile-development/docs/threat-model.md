# Threat Model: Clean Notes

Versi yang ditinjau: `1.1.0+3` (Week 14), sebelum hardening. Tanggal: 26 Desember 2026.

## Ruang lingkup

Aplikasi tidak punya login maupun backend sendiri, sehingga tidak ada access token,
refresh token, atau data milik pengguna lain. Kredensial satu-satunya adalah API key
Gemini yang dimasukkan sendiri oleh pengguna.

```text
Pengguna -> Aplikasi Flutter -> SQLite (catatan, cache post)
                             -> Secure storage (API key Gemini)
                             -> HTTPS: Gemini, JSONPlaceholder, Firebase
```

## Aset, ancaman, dan kontrol awal

Risiko awal = kemungkinan x dampak, sebelum perbaikan Week 15.

| Aset | Klasifikasi | Ancaman | Kontrol yang sudah ada | Kemungkinan | Dampak | Risiko awal |
|---|---|---|---|---|---|---|
| API key Gemini | Terbatas | Terbaca dari URL di log atau proxy; tertinggal di perangkat | Secure storage, HTTPS | Sedang | Tinggi | **Tinggi** |
| Isi catatan | Konfidensial | Ikut ter-backup, muncul di pesan error, dibaca di perangkat yang di-root | Sandbox aplikasi | Sedang | Sedang | **Sedang** |
| Percakapan AI | Konfidensial | Pengguna mengirim data pribadi ke pihak ketiga | Peringatan di layar, riwayat hanya di memori, maksimal 12 pesan | Sedang | Sedang | **Sedang** |
| Lalu lintas API | Internal | Penyadapan jika base URL memakai HTTP | Base URL bawaan HTTPS | Rendah | Tinggi | **Sedang** |
| Integritas aplikasi | Internal | APK dibongkar, diubah, lalu dibagikan ulang | Tidak ada | Sedang | Sedang | **Sedang** |
| Data monitoring | Internal | Data pribadi ikut terkirim ke Firebase | Event hanya memuat nama layar, ID iklan dimatikan | Rendah | Sedang | **Rendah** |
| Repositori publik | Publik | Secret ikut ter-commit | `.gitignore` | Rendah | Tinggi | **Sedang** |

## Pihak yang berpotensi menyalahgunakan

- Orang dengan akses fisik ke HP yang tidak terkunci atau di-root.
- Penyerang di jaringan yang sama, misalnya Wi-Fi publik.
- Pembaca repositori publik atau orang yang memperoleh APK.
- Paket pihak ketiga yang disusupi.

## Pemetaan OWASP Mobile Top 10 (2024)

| Kode | Kondisi pada aplikasi | Temuan |
|---|---|---|
| M1 Improper Credential Usage | API key dikirim lewat URL dan tidak bisa dihapus | SEC-001, SEC-007, SEC-008 |
| M2 Inadequate Supply Chain Security | Versi dikunci di `pubspec.lock`, semua paket dari pub.dev | Dicek di CI |
| M3 Insecure Authentication/Authorization | Tidak berlaku: tidak ada akun atau backend sendiri | - |
| M4 Insufficient Input/Output Validation | Judul divalidasi di domain, SQL memakai parameter, tipe JSON diperiksa | Tidak ada temuan |
| M5 Insecure Communication | Base URL HTTP diterima | SEC-003 |
| M6 Inadequate Privacy Controls | Isi catatan muncul di pesan error; izin iklan tersisa | SEC-002, SEC-005 |
| M7 Insufficient Binary Protections | Simbol Dart terbaca, ditandatangani dengan debug key | SEC-006, SEC-009 |
| M8 Security Misconfiguration | Backup aktif, tidak ada network security config | SEC-004, SEC-005 |
| M9 Insecure Data Storage | Catatan tidak terenkripsi di SQLite | SEC-010 |
| M10 Insufficient Cryptography | Tidak ada kriptografi buatan sendiri | Tidak ada temuan |
