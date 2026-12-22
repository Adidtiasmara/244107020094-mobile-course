# Bukti Week 12 — Testing dan QA

## Screenshot otomatis dari integration test

Integration test mengambil screenshot secara otomatis melalui
`binding.takeScreenshot()` dan menyimpannya lewat driver ke:

```text
screenshots/automated/
```

File yang dihasilkan:

```text
qa-initial.png
qa-invalid-title.png
qa-add-note.png
qa-search-note.png
```

Jalankan dengan perangkat Android aktif:

```powershell
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d <device_id>
```

## Bukti mesin

- `terminal-analyze-format-test.txt` — analyze, format, unit/widget test, dan coverage.
- `integration-test-result.txt` — hasil atau kendala integration test.

## Keamanan

Jangan tampilkan API key, token, data pribadi, atau isi secure storage pada screenshot.
