# Minggu 14 - Deployment dan Monitoring

# Nama: Nevita Triya Yuliana <br>
# Kelas: TI-3F <br>
# Absen: 20<br>
# NIM: 244107020208<br>

## Ringkasan

Aplikasi catatan dari minggu sebelumnya disiapkan sebagai kandidat beta
`1.1.0+2`, didistribusikan lewat Firebase App Distribution, dan dipantau dengan
Firebase Crashlytics serta Analytics. Rincian ada di
[docs/release-report.md](docs/release-report.md).

## Fitur yang ditambahkan

- Penanganan error Flutter dan platform yang dikirim ke Crashlytics.
- Event Analytics `note_added` dengan parameter `screen_name`.
- Tombol uji error non-fatal dan crash fatal, hanya pada build dengan
  `TELEMETRY_TEST=true`.

## Cara menjalankan

Buat project Firebase, lalu dari folder project:

```powershell
flutterfire configure --project=<project-id> --platforms=android
flutter pub get
flutter run --dart-define=TELEMETRY_TEST=true
```

`google-services.json` dan `firebase_options.dart` tidak disimpan di Git.

## Hasil pemeriksaan

| Pemeriksaan | Hasil |
|---|---|
| dart format | 52 file, 0 perubahan (tanpa `firebase_options.dart`) |
| flutter analyze --fatal-infos | No issues found |
| flutter test | 63 lulus, 0 gagal |
| Build AAB dan APK release | Berhasil |

## Screenshot

### Aplikasi

| Tampilan | Gambar |
|---|---|
| Daftar catatan | ![Daftar catatan](screenshots/01-daftar-catatan.png) |
| Tambah catatan | ![Tambah catatan](screenshots/02-tambah-catatan.png) |
| Pencarian | ![Pencarian](screenshots/03-pencarian.png) |
| Tombol uji telemetry | ![Tombol telemetry](screenshots/04-tombol-telemetry.png) |
| Error non-fatal terkirim | ![Error non-fatal](screenshots/05-error-non-fatal.png) |

### Distribusi

| Tampilan | Gambar |
|---|---|
| App Distribution | ![App Distribution](screenshots/distribusi-app-distribution.png) |
| Undangan tester | ![Undangan tester](screenshots/undangan-tester.png) |
| Rilis pada perangkat tester | ![Rilis tester](screenshots/rilis-tester.png) |
| Aplikasi terpasang | ![Aplikasi terpasang](screenshots/aplikasi-terpasang.png) |

### Monitoring

| Tampilan | Gambar |
|---|---|
| Analytics DebugView | ![DebugView](screenshots/analytics-debugview.png) |
| Crashlytics fatal | ![Crash fatal](screenshots/crashlytics-issues.png) |
| Crashlytics non-fatal | ![Non-fatal](screenshots/crashlytics-nonfatal.png) |

## Keterbatasan

- Release masih memakai debug signing, belum layak produksi.
- Diuji oleh satu tester pada satu perangkat.
- Tidak memakai Google Play Internal Testing; AAB dibuat tetapi tidak diunggah.
- Kode sumber Minggu 14 tidak di-push, hanya README, docs, dan screenshots.
- Pipeline GitHub Actions BELUM dijalankan.
- Integration test BELUM dijalankan ulang pada Minggu 14.

## Refleksi

**Bukti sebelum memperluas distribusi beta**
Menurut saya, aplikasi harus lulus analyze dan test, bisa dipasang oleh tester,
dan alur utamanya seperti menambah dan mencari catatan berjalan tanpa crash.
Signing release juga harus sudah benar.

**Menahan atau melanjutkan rilis**
Saya akan menahan rilis kalau ada crash di alur utama atau ada risiko data
pengguna. Kalau masalahnya sudah diperbaiki dan diuji ulang, rilis bisa
dilanjutkan.

**Data yang tidak perlu dikirim**
Judul dan isi catatan, email, identitas pengguna, token, dan API key tidak
perlu dikirim karena tidak dibutuhkan untuk memantau aplikasi.
