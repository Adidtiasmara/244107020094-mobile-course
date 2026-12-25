# Monitoring AI Log — Minggu 14

## Prompt yang digunakan

```text
Analisis log crash beta yang sudah disamarkan.
Konteks: aplikasi Flutter, versi 1.1.0+3, device dan OS tersedia.
Jangan menebak akar masalah tanpa stack trace.
Berikan hipotesis, bukti yang mendukung, langkah reproduksi, dan risiko.
Jangan meminta atau menampilkan token, email, API key, URL privat, atau isi data user.
```

## Redaction checklist

Sebelum log diberikan ke AI, hapus atau ganti:

- token dan API key;
- email dan username;
- user ID dan device ID;
- URL privat;
- payload request yang berisi data pengguna.

## Output dan verifikasi

Output AI hanya dianggap hipotesis. Verifikasi dilakukan dengan:

1. mencocokkan stack trace dengan source code;
2. membuat reproduksi minimal;
3. menulis test regresi;
4. mengulangi langkah pada device beta;
5. memastikan solusi tidak mencetak data sensitif.

## Contoh analisis: error uji Crashlytics, 26 Desember 2026

Alat AI: Claude Code. Log berasal dari error uji yang sengaja dikirim lewat halaman
Monitoring pada HP uji, bukan dari data produksi.

### Log yang sudah disamarkan

```text
Issue      : Bad state: Error uji non-fatal Week 14
Tipe       : NON_FATAL
Aplikasi   : com.adidtiasmara.cleannotes 1.1.0 (3)
Perangkat  : Infinix X6833B, Android 14, ARM64
Jumlah     : 2 event, 1 pengguna
Instalasi  : [DIHAPUS]
Sesi       : [DIHAPUS]

FirebaseTelemetry.recordTestError (infra/firebase_telemetry.dart:27)
MonitoringLogNotifier.sendTestError.<fn> (monitoring_providers.dart:41)
MonitoringLogNotifier._run (monitoring_providers.dart:56)
MonitoringLogNotifier.sendTestError (monitoring_providers.dart:36)
_InkResponseState.handleTap (flutter/src/material/ink_well.dart:1224)
```

ID instalasi, ID sesi, dan ID event dihapus karena tidak diperlukan untuk analisis.
Laporan tidak memuat email, token, API key, atau isi catatan.

### Hipotesis AI

| Hipotesis | Bukti pendukung | Keyakinan |
|---|---|---|
| Error berasal dari tombol **Kirim error uji**, bukan dari bug aplikasi. | Frame teratas adalah `recordTestError`, dan stack trace berawal dari `handleTap`. | Tinggi |
| Pengguna tidak terdampak karena aplikasi tidak crash. | Tipe `NON_FATAL`. | Tinggi |

### Verifikasi

| Cara | Hasil |
|---|---|
| Cocokkan stack trace dengan kode | `firebase_telemetry.dart:27` memang memanggil `StackTrace.current` di dalam `recordTestError`. |
| Reproduksi di perangkat | Tombol ditekan pada dua build uji; jumlah event di Crashlytics naik dari 1 menjadi 2. |
| Test otomatis | `test/telemetry_test.dart` memastikan tombol memanggil `recordTestError` tepat satu kali dan hanya muncul pada build uji. |

Kesimpulan: bukan bug, sehingga tidak perlu perbaikan kode.

### Keterbatasan

- Error ini buatan, jadi contoh ini membuktikan alur monitoring, bukan kemampuan AI
  menemukan akar masalah bug sungguhan.
- Verifikasi di atas dijalankan dengan bantuan AI yang sama. Pemeriksaan ulang oleh
  mahasiswa: `[isi: tanggal dan hasil]`.
