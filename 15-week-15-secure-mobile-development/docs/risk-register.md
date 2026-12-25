# Risk Register: Clean Notes 1.1.1+4

Diperbarui: 26 Desember 2026, setelah hardening. Pemilik semua risiko: Muhammad Firman
Aditiasmara.

| ID | Risiko sisa | Temuan | Kemungkinan | Dampak | Tingkat | Keputusan |
|---|---|---|---|---|---|---|
| R-01 | Catatan terbaca di HP yang di-root | SEC-010 | Rendah | Sedang | Sedang | **Diterima** untuk beta |
| R-02 | APK diubah lalu ditandatangani ulang dengan debug key | SEC-009 | Sedang | Tinggi | Tinggi | **Tahan** rilis publik |
| R-03 | Key klien Firebase dipakai untuk mengirim data palsu | SEC-007 | Rendah | Rendah | Rendah | **Mitigasi** di Google Cloud Console |
| R-04 | Pengguna mengirim data pribadi ke Gemini | - | Sedang | Sedang | Sedang | **Diterima** dengan peringatan |
| R-05 | Monitoring aktif tanpa pilihan menolak | - | Sedang | Sedang | Sedang | **Mitigasi** sebelum tester bertambah |
| R-06 | Tidak ada certificate pinning | - | Rendah | Sedang | Rendah | **Diterima** |
| R-07 | Catatan hilang saat ganti HP karena backup dimatikan | SEC-004 | Sedang | Rendah | Rendah | **Diterima** |
| R-08 | Layar aplikasi dapat di-screenshot karena `FLAG_SECURE` tidak dipakai | - | Sedang | Rendah | Rendah | **Diterima** untuk beta |

## Alasan menerima risiko

- **R-01:** aplikasi masih beta dan hanya memuat catatan uji. Sandbox Android melindungi file
  dari aplikasi lain, dan backup sudah dimatikan. Enkripsi SQLite membutuhkan paket baru,
  pengelolaan kunci, dan migrasi data. Ditinjau ulang jika aplikasi menyimpan data pribadi asli.
- **R-04:** fitur AI tidak dapat bekerja tanpa mengirim pertanyaan. Pengguna harus memasukkan
  key sendiri dan melihat peringatan sebelum bertanya.
- **R-06:** semua domain milik pihak ketiga, sehingga pinning lebih mungkin memutus layanan
  daripada mencegah serangan. Ditinjau ulang jika ada backend sendiri.
- **R-07:** kerahasiaan catatan diutamakan. Ekspor manual dapat ditambahkan nanti.
- **R-08:** API key selalu disamarkan di layar, dan tester perlu screenshot untuk melaporkan
  masalah. Ditinjau ulang jika ada layar yang menampilkan data sensitif.

## Tindak lanjut

| Risiko | Tindakan | Syarat selesai |
|---|---|---|
| R-02 | Buat keystore produksi dan simpan sebagai CI secret | APK tidak lagi memakai sertifikat Android Debug |
| R-03 | Batasi key ke paket dan sertifikat aplikasi | Pembatasan aktif, Analytics dan Crashlytics tetap menerima data |
| R-05 | Tambahkan pengaturan untuk mematikan monitoring | Tidak ada event baru saat pengaturan mati |
