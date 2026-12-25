# Release Report — Minggu 14

## Candidate

| Item | Nilai |
|---|---|
| Version | `1.1.0+3` |
| Source project | Week 13 CI/CD |
| Candidate artifact | `week14-beta-aab/app-release.aab` |
| Commit SHA | `461a56a7425db0945a089b01a0ded2535d9feb52` |
| Workflow URL | [Release Candidate Week 14, run 51829731639](https://github.com/Adidtiasmara/244107020094-mobile-course/actions/runs/51829731639) |
| Distribution route | Firebase App Distribution, 1 tester, 2026-12-26 |

## Verification

| Pemeriksaan | Hasil | Bukti |
|---|---|---|
| Format | Pass, 54 files, 0 changed | `screenshots/terminal-release-candidate.txt` |
| Analyze | Pass, no issues | `screenshots/terminal-release-candidate.txt` |
| Unit/widget test | Pass, 37 tests | `screenshots/terminal-release-candidate.txt` |
| AAB build | Pass locally (52.1MB) and in CI; artifact `week14-beta-aab` (51.8 MB on GitHub, kept until 2027-01-08) | `screenshots/terminal-release-candidate.txt`, `screenshots/release-workflow-success.png`, `screenshots/release-artifact-aab.png`, [workflow run](https://github.com/Adidtiasmara/244107020094-mobile-course/actions/runs/51829731639) |
| Install from App Distribution | Pass on Infinix X6833B / Android 14; the installed APK has the same SHA-256 as the uploaded one (`5d379701…`) | `screenshots/beta-distribution.png`, `screenshots/beta-download.png` |
| Install over USB | Pass on Infinix X6833B / Android 14, test build with `BETA_TOOLS=true` | `screenshots/beta-installation.png` |

## Beta testing

| Device/OS | Version | Scenario | Expected | Actual | Result |
|---|---|---|---|---|---|
| Infinix X6833B / Android 14 | `1.1.0+3` | Open notes | Notes list appears | Notes page appears with its empty state | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Mark beta feedback | Event is logged with the screen name only | Entry appears in the Monitoring log | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Send non-fatal test error | Report is sent after restart | Entry appears in the Monitoring log; report queued for upload after restart | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Add and search note | Note is saved and searchable | Note saved, found by title, and still there after restart; an empty title is rejected | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Open Posts online | Posts load from the network | Posts load in the release build | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Open AI chat | Chat screen appears | Screen appears; without an API key it shows the fallback answer. A real Gemini answer was not tested | pass |
| Infinix X6833B / Android 14 | `1.1.0+3` | Offline fallback | Friendly fallback appears | Cached posts and a clear message appear; notes stay readable. See finding F1 | pass |

The build from App Distribution was also opened on the same device: Firebase is active,
`beta_feedback_sent` was logged at 01:55, and the test error button is hidden as intended.

The tests in the table were run on 2026-12-26 over USB on the
build with `BETA_TOOLS=true`. Offline was simulated by blocking the network for this app only.

### Screenshots

<table>
  <tr>
    <td align="center" valign="top" width="240"><strong>Aplikasi terpasang di HP uji</strong><br>
      <img src="../screenshots/beta-installation.png" width="220" alt="Aplikasi terpasang di HP uji"><br>
      <sub>Build release terbuka normal. Daftar masih kosong karena baru dipasang.</sub></td>
    <td align="center" valign="top" width="240"><strong>Tambah dan cari catatan</strong><br>
      <img src="../screenshots/beta-main-flow.png" width="220" alt="Tambah dan cari catatan"><br>
      <sub>Catatan uji tersimpan dan ditemukan lewat kata kunci “Week14”.</sub></td>
    <td align="center" valign="top" width="240"><strong>AI Chat dengan jawaban fallback</strong><br>
      <img src="../screenshots/beta-ai-chat.png" width="220" alt="AI Chat dengan jawaban fallback"><br>
      <sub>Tanpa API key, aplikasi menjelaskan penyebabnya dan memberi jawaban cadangan.</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="240"><strong>Posts dari cache saat offline</strong><br>
      <img src="../screenshots/beta-offline-fallback.png" width="220" alt="Posts dari cache saat offline"><br>
      <sub>Saat jaringan diputus, muncul pesan gagal dan data tetap tampil dari cache.</sub></td>
    <td align="center" valign="top" width="240"><strong>Halaman Monitoring dan log uji</strong><br>
      <img src="../screenshots/monitoring-log.png" width="220" alt="Halaman Monitoring dan log uji"><br>
      <sub>Status Firebase aktif. Event Analytics dan error uji tercatat beserta jamnya.</sub></td>
    <td align="center" valign="top" width="240"><strong>Unduh dari App Distribution</strong><br>
      <img src="../screenshots/beta-download.png" width="220" alt="Halaman unduh App Distribution di HP"><br>
      <sub>Tester membuka undangan di HP dan mengunduh versi 1.1.0 (3).</sub></td>
  </tr>
</table>

<p align="center">
  <strong>Rilis di Firebase App Distribution</strong><br>
  <img src="../screenshots/beta-distribution.png" width="720" alt="Status rilis 1.1.0 (3) di App Distribution"><br>
      <sub>Satu tester diundang, menerima undangan, dan mengunduh aplikasi.</sub>
</p>

<p align="center">
  <strong>Workflow Release Candidate Week 14 berhasil</strong><br>
  <img src="../screenshots/release-workflow-success.png" width="720" alt="Workflow Release Candidate Week 14 berstatus Success"><br>
      <sub>Format, analyze, test, dan build AAB lulus dalam 6 menit 1 detik.</sub>
</p>

<p align="center">
  <strong>Artifact AAB kandidat beta</strong><br>
  <img src="../screenshots/release-artifact-aab.png" width="720" alt="Artifact week14-beta-aab di GitHub Actions"><br>
      <sub>Workflow menyimpan <code>week14-beta-aab</code> (51,8 MB) selama 14 hari.</sub>
</p>

<p align="center">
  <strong>Event <code>beta_feedback_sent</code> di Analytics DebugView</strong><br>
  <img src="../screenshots/analytics-event.png" width="720" alt="Event beta_feedback_sent di Analytics DebugView"><br>
      <sub>Event dari HP uji diterima Analytics: 7 kali dalam 30 menit terakhir.</sub>
</p>

## Findings

| ID | Finding | Impact | Severity | Status |
|---|---|---|---|---|
| F1 | When a refresh failed after posts were loaded from the network, the Posts page showed "Menampilkan cache" and "Dari jaringan" together. `PostsNotifier.refresh()` kept `fromCache: false`. | The data source label was confusing; no data was lost. | Low | Fixed before distribution; covered by `test/posts_performance_test.dart` and retested on the device |
| F2 | The AI chat banner showed a double period after the API key message. | Cosmetic. | Low | Fixed before distribution; covered by `test/ai_chat_test.dart` and retested on the device |

Steps to reproduce F1: open Posts online, go back, disconnect the network, open Posts again.
No fatal crash was seen in the device log during these tests.

## Monitoring

Firebase Crashlytics and Analytics are configured for project
`clean-notes-adidtiasmara`, app `com.adidtiasmara.cleannotes`. Both have
received test data: a non-fatal error in Crashlytics and `beta_feedback_sent` in Analytics.

Non-sensitive event, sent from the Monitoring page (Settings > Monitoring):

```text
beta_feedback_sent
parameters: screen_name
```

Test on 2026-12-26, read from the device log:

| Signal | Device result | Dashboard result |
|---|---|---|
| `beta_feedback_sent`, `screen_name=settings` (first test, before the button moved to the Monitoring page) | Uploaded, server response 204 | Sent before Analytics was enabled; not checked in the dashboard |
| `beta_feedback_sent`, `screen_name=monitoring` | Uploaded in debug mode, server response 204 | Received in Analytics DebugView: 7 events in 30 minutes (`screenshots/analytics-event.png`) |
| Non-fatal error `Error uji non-fatal Week 14` | Report queued for upload after app restart | Received by Crashlytics: 2 non-fatal event(s), 1 user, version 1.1.0, source `FirebaseTelemetry.recordTestError` (read through the Firebase CLI) |

Data explicitly excluded from telemetry:

- note contents;
- API keys and tokens;
- email addresses;
- passwords;
- private URLs;
- device identifiers that are not needed for triage.

## Decision

Current decision: **hold expansion**.

Reason: the main flows pass on one device, and Crashlytics and Analytics receive data.
CI passes for the candidate commit, and the build was installed from App Distribution. The
only tester so far is the developer, on one device, so there is no independent feedback yet.
F1 and F2 are fixed in this candidate.

## Next steps

1. Invite testers other than the developer, on other devices, and record their feedback.
2. Review the decision using tester reports and Crashlytics.
