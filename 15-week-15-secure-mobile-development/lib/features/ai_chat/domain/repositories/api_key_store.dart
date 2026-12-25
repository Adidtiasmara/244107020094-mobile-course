/// Kontrak penyimpanan API key milik pengguna.
///
/// Dipisahkan dari klien HTTP agar siklus hidup key (simpan, baca, hapus)
/// dapat diuji dengan implementasi palsu.
abstract interface class ApiKeyStore {
  Future<void> save(String key);

  Future<String?> read();

  Future<void> clear();
}
