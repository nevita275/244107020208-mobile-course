# Minggu 13 — CI/CD dan Otomatisasi

| Data | Nilai |
|---|---|
| Nama | Nevita Triya Yuliana |
| Kelas | TI-3F |
| Absen | 20 |
| NIM | 244107020208 |

**Status Pipeline GitHub Actions:** **BELUM DIJALANKAN**

*(Workflow telah dibuat dan divalidasi secara struktural di lokal, namun belum pernah di-push atau dijalankan melalui Pull Request di GitHub Actions.)*

---

## Ringkasan CI/CD

Pada praktikum Minggu 13 ini disiapkan alur **Continuous Integration (CI)** menggunakan GitHub Actions untuk mengotomatisasi pemeriksaan kualitas kode (`flutter pub get`, `dart format`, `flutter analyze --fatal-infos`), pengujian unit dan widget beserta coverage (`flutter test --coverage`), serta proses build artefak Android rilis (**APK** dan **AAB**) setiap kali terjadi perubahan kode.

### Mengapa Menggunakan Folder `ci-app/` di Root Repository?

Berdasarkan pemeriksaan repositori remote (`origin/develop` pada commit `e035466` dan `origin/main` pada commit `471dc62`), folder `12-week-12-testing-quality-assurance/` di remote hanya menyimpan 33 file (`README.md`, `coverage/lcov.info`, `integration_test/app_test.dart`, `screenshots/`, dan `test/`), tanpa `lib/`, `android/`, `pubspec.yaml`, `pubspec.lock`, maupun `analysis_options.yaml`. Agar struktur folder **Week 12** (`README.md`, `test/`, `coverage/`, `screenshots/`) dan **Week 13** (`README.md`, `.github/`, `workflows/`, `screenshots/`) tetap terjaga tanpa perubahan, dibuat satu folder terpisah di root repository bernama `ci-app/` sebagai source khusus CI/CD.

- Sumber file `ci-app/`: **74 file** yang disalin dari project Flutter lokal Week 12 (`lib/`, `test/`, `integration_test/`, `android/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.gitignore`, dan `.metadata`).
- Dikecualikan dari `ci-app/`: `coverage/`, `build/`, `screenshots/`, seluruh file log `.txt`, `README.md`, `.dart_tool/`, `.idea/`, `.flutter-plugins-dependencies`, `*.iml`, `android/local.properties`, `android/.gradle/`, `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java`, `android/gradle/wrapper/gradle-wrapper.jar`, `android/gradlew`, `android/gradlew.bat`, serta file sensitif/keystore.
- Folder Week 10, Week 11, dan Week 12 tidak diubah maupun dihapus. Seluruh pemeriksaan, perbaikan format, build, dan pembuktian kegagalan test pada Minggu 13 dijalankan **hanya di dalam `ci-app/`**.

---

## Tujuan Praktikum

Sesuai modul [Minggu 13 — CI/CD dan Otomatisasi](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html):

1. Menjelaskan alur CI/CD dari commit hingga artefak aplikasi.
2. Membuat workflow GitHub Actions untuk format, analisis, test, dan build Android.
3. Menyimpan APK dan AAB sebagai artefak yang dapat ditinjau dengan masa simpan (*retention*) terbatas.
4. Menerapkan konsep versioning dan memahami batasan penyimpanan secret serta signing rilis.

---

## Struktur Folder Week 13

```text
13-week-13-ci-cd-automation/
├── README.md
├── .github/
│   └── workflows/
│       └── flutter-ci.yml
├── workflows/
│   └── flutter-ci.yml
└── screenshots/
    ├── 01-daftar-catatan.png
    ├── 02-tambah-catatan.png
    ├── 03-pencarian.png
    ├── 04-pengaturan.png
    ├── build-apk-aab.png
    ├── pemeriksaan-lokal.png
    ├── test-gagal.png
    └── test-lulus.png
```

Tidak ada source code aplikasi Flutter yang disalin ke dalam `13-week-13-ci-cd-automation/`.

### File Workflow Aktif di Root Repository

```text
.github/
└── workflows/
    └── flutter-ci.yml
```

Ketiga file workflow memiliki isi yang identik (`SHA-256`: `5796C389250CBDEFE7960AA1962A3A489A52E94AEBB793C8FE73C7D0E8C44C3D`). File yang **benar-benar dijalankan oleh GitHub Actions** adalah `.github/workflows/flutter-ci.yml` di root repository; dua salinan di dalam `13-week-13-ci-cd-automation/` merupakan bagian dari dokumentasi praktikum.

---

## Penjelasan Workflow

Konfigurasi utama pada `flutter-ci.yml`:

| Pengaturan | Nilai | Tujuan |
|---|---|---|
| `name` | `Flutter CI` | Nama workflow di tab GitHub Actions |
| `permissions` | `contents: read` | Prinsip hak akses minimum (*least privilege*) |
| `concurrency.group` | `${{ github.workflow }}-${{ github.ref }}` | Mengelompokkan run per workflow dan branch/ref |
| `concurrency.cancel-in-progress` | `true` | Membatalkan run lama pada ref yang sama saat ada commit baru |
| `defaults.run.working-directory` | `ci-app` | Menjalankan perintah Flutter/Dart dari folder `ci-app/` |
| `runs-on` | `ubuntu-latest` | Lingkungan runner Linux standar GitHub Actions |
| Checkout | `actions/checkout@v4` | Mengambil source code repository |
| Dependency Linux | `libsqlite3-dev` | Menjamin pustaka SQLite tersedia untuk test `sqflite_common_ffi` di Linux |
| Java | `actions/setup-java@v4` (`temurin`, `17`) | Menyesuaikan target `JavaVersion.VERSION_17` pada `android/app/build.gradle.kts` |
| Flutter | `subosito/flutter-action@v2` (`3.47.2`, `stable`) | Menyamakan versi Flutter di CI dengan versi lokal |
| Upload artifact | `actions/upload-artifact@v4` | Mengunggah APK & AAB sebagai artifact `android-builds` |
| `if-no-files-found` | `error` | Menggagalkan job jika file APK/AAB tidak ditemukan |
| `retention-days` | `7` | Menyimpan artifact selama 7 hari |

---

## Trigger GitHub Actions

Workflow dikonfigurasi untuk berjalan pada:

1. **`push`** ke branch:
   - `main`
   - `develop`
   - `feature/13-week-13-ci-cd-automation`
2. **`pull_request`** dengan target branch:
   - `main`
   - `develop`
3. **`workflow_dispatch`** untuk menjalankan workflow secara manual melalui antarmuka GitHub Actions.

---

## Tahapan Pipeline

Job `test-and-build` pada `ubuntu-latest` menjalankan tahapan berurutan berikut:

1. **Checkout repository** (`actions/checkout@v4`).
2. **Verify CI source directory** (`working-directory: .`) — memastikan `ci-app/pubspec.yaml`, `ci-app/pubspec.lock`, `ci-app/analysis_options.yaml`, `ci-app/lib`, `ci-app/test`, dan `ci-app/android` tersedia.
3. **Install SQLite library for Linux tests** (`working-directory: .`) — menjalankan `sudo apt-get update` dan `sudo apt-get install -y libsqlite3-dev`.
4. **Set up Java 17** (`actions/setup-java@v4`, distribusi `temurin`, versi `17`).
5. **Set up Flutter** (`subosito/flutter-action@v2`, versi `3.47.2`, channel `stable`).
6. **Show Flutter and Dart versions** (`flutter --version`).
7. **Install dependencies** (`flutter pub get`).
8. **Check Dart formatting** (`dart format --output=none --set-exit-if-changed .`).
9. **Analyze code** (`flutter analyze --fatal-infos`).
10. **Run tests with coverage** (`flutter test --coverage`).
11. **Build release APK** (`flutter build apk --release`).
12. **Build release AAB** (`flutter build appbundle --release`).
13. **Verify Android build outputs** (`working-directory: .`) — memeriksa keberadaan dan menampilkan ukuran `ci-app/build/app/outputs/flutter-apk/app-release.apk` dan `ci-app/build/app/outputs/bundle/release/app-release.aab`.
14. **Upload Android build artifacts** (`actions/upload-artifact@v4`, `name: android-builds`, `if-no-files-found: error`, `retention-days: 7`).

---

## Pengujian Lokal

Seluruh perintah lokal dijalankan di dalam folder `ci-app/` pada branch `feature/13-week-13-ci-cd-automation` (basis `origin/develop` / `e035466`) menggunakan toolchain lokal:

- **Flutter:** `3.47.2` (channel `stable`)
- **Dart:** `3.13.2` (stable)
- **Java lokal:** `22.0.2` *(Gradle project menargetkan Java 17; workflow CI memakai Temurin 17)*

Perintah yang dijalankan di `ci-app/`:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage -r expanded
flutter build apk --release
flutter build appbundle --release
```

### Catatan Format Kode

Pada pemeriksaan awal `dart format --output=none --set-exit-if-changed .`, ditemukan **13 dari 50 file** belum mengikuti format standar Dart:

- `lib\data\local\db.dart`
- `lib\features\notes\presentation\pages\notes_page.dart`
- `test\ai_chat\ai_chat_page_test.dart`
- `test\ai_chat\ai_chat_store_test.dart`
- `test\ai_chat\gemini_chat_repository_test.dart`
- `test\ai_chat\gemini_sse_parser_test.dart`
- `test\format_test.dart`
- `test\note_test.dart`
- `test\notes_page_test.dart`
- `test\posts_provider_test.dart`
- `test\prefs_test.dart`
- `test\search_notes_test.dart`
- `test\seed_notes_test.dart`

Seluruh 13 file tersebut diformat **hanya di dalam `ci-app/`** (`dart format .`), tanpa menyentuh file Week 12. Hasil pemeriksaan ulang: `Formatted 50 files (0 changed)`.

---

## Hasil Analyze, Test, Coverage, dan Build

| Pemeriksaan | Hasil Aktual | Keterangan |
|---|---|---|
| `flutter pub get` | Berhasil (`13s`) | `Got dependencies!` (12 paket memiliki versi lebih baru di luar constraint) |
| `dart format --output=none --set-exit-if-changed .` | Berhasil (setelah format di `ci-app/`) | Awal: 13/50 file berubah (exit `1`); akhir: `Formatted 50 files (0 changed)` (exit `0`) |
| `flutter analyze --fatal-infos` | Berhasil | `No issues found!` (`85.2s` saat eksekusi otomatis; `70.8s` pada tangkapan layar pemeriksaan ulang lokal) |
| `flutter test --coverage` | Berhasil (`1m 9s`) | **`+59: All tests passed!`** (`0` gagal) |
| Coverage (`ci-app/coverage/lcov.info`) | **`67,77%`** | **`654 / 965` baris** tercakup dari **28 file** |
| `flutter build apk --release` | Berhasil (`272.9s`) | `app-release.apk` — **`58.892.831` byte (`56,16 MiB` / output Flutter: `56.2MB`)** |
| `flutter build appbundle --release` | Berhasil (`72.3s`) | `app-release.aab` — **`58.025.193` byte (`55,34 MiB` / output Flutter: `55.3MB`)** |
| Pemasangan APK release di HP (`adb install -r`) | Berhasil (`13s`) | Perangkat `24117RN76O` (`Success`, data lama tidak terhapus) |
| Validasi struktural `flutter-ci.yml` | Lolos | 98 baris, LF, 0 tab, 0 trailing space, indentasi 2 spasi, seluruh path valid, SHA-256 3 file identik |
| Validasi schema YAML (`actionlint` / `PyYAML`) | Belum dijalankan | Tool belum terpasang di mesin lokal; akan terverifikasi saat di-push ke GitHub |
| **GitHub Actions (cloud)** | **BELUM DIJALANKAN** | Belum ada push atau Pull Request ke GitHub |

---

## Bukti Kegagalan dan Pemulihan Test

Untuk membuktikan bahwa pipeline mampu mendeteksi kegagalan test sebelum merge, dilakukan perubahan sementara **hanya pada `ci-app/test/format_test.dart`** (Week 12 tidak disentuh):

- **Backup file asli:** SHA-256 `CC833C5CEB402F33A423789F0060351CF136D494512B6021F15780160BB615BB`.
- **Perubahan sementara (baris 7):**
  - Asli: `expect(formatDateTime(value), '2026-09-27 08:05:03');`
  - Sementara: `expect(formatDateTime(value), '2026-09-27 08:05:99');`
- **Hasil saat gagal** (`flutter test test/format_test.dart -r expanded`):
  - `Expected: '2026-09-27 08:05:99'`
  - `Actual: '2026-09-27 08:05:03'`
  - `Differ at offset 17`
  - `00:00 +3 -1: Some tests failed.` (`EXIT CODE: 1`)
- **Pemulihan:** file dikembalikan identik byte-for-byte dari backup (`SHA-256` kembali `CC833C5CEB402F33A423789F0060351CF136D494512B6021F15780160BB615BB`).
- **Hasil setelah pemulihan:**
  - `flutter test test/format_test.dart -r expanded`: **`00:00 +4: All tests passed!`** (`EXIT: 0`).
  - `flutter test` penuh di `ci-app/`: **`00:16 +59: All tests passed!`** (`EXIT: 0`).

Tidak ada perubahan sementara yang tersisa di `ci-app/`.

---

## Screenshot

Seluruh screenshot berikut tersimpan di `13-week-13-ci-cd-automation/screenshots/`.

### 1. Pemeriksaan Lokal (Format, Analyze, dan Test)

![Pemeriksaan lokal format, analyze, dan 59 test lulus](screenshots/pemeriksaan-lokal.png)

*Menampilkan hasil pemeriksaan di `ci-app/`: `Formatted 50 files (0 changed) in 1.72 seconds.`, `No issues found! (ran in 70.8s)`, dan `00:29 +59: All tests passed!`.*

### 2. Hasil Build APK dan AAB Release

![Ukuran file app-release.apk dan app-release.aab](screenshots/build-apk-aab.png)

*Menampilkan `app-release.apk` (`58892831` byte) dan `app-release.aab` (`58025193` byte) hasil build di `ci-app/`.*

### 3. Bukti Test Gagal

![Bukti test format_test.dart gagal di ci-app](screenshots/test-gagal.png)

*Menampilkan kegagalan assertion pada `ci-app/test/format_test.dart` (`Expected: '2026-09-27 08:05:99'`, `Actual: '2026-09-27 08:05:03'`, `00:00 +3 -1: Some tests failed.`).*

### 4. Bukti Test Berhasil Setelah Pemulihan

![Bukti test format_test.dart kembali lulus setelah pemulihan](screenshots/test-lulus.png)

*Menampilkan `ci-app/test/format_test.dart` kembali lulus (`00:00 +4: All tests passed!`) setelah file dipulihkan.*

### 5. Bukti Aplikasi Release di Perangkat Android

| Daftar Catatan | Tambah Catatan |
|---|---|
| ![Daftar catatan pada APK release](screenshots/01-daftar-catatan.png) | ![Dialog tambah catatan pada APK release](screenshots/02-tambah-catatan.png) |

| Pencarian Catatan | Pengaturan (Tanpa API Key) |
|---|---|
| ![Pencarian catatan pada APK release](screenshots/03-pencarian.png) | ![Halaman pengaturan tanpa API key](screenshots/04-pengaturan.png) |

*Seluruh screenshot HP diambil melalui `adb` setelah memasang `ci-app/build/app/outputs/flutter-apk/app-release.apk` dengan `adb install -r` pada perangkat `24117RN76O`. Halaman Pengaturan menampilkan status `API key belum diatur.` sehingga tidak ada informasi rahasia yang terekspos.*

### 6. Bukti GitHub Actions

**BELUM DIJALANKAN** — belum tersedia screenshot run GitHub Actions karena branch belum di-push dan belum ada Pull Request yang dibuat.

---

## Keamanan, Versioning, dan Risiko

### 1. Status Signing APK dan AAB Release

Pada `ci-app/android/app/build.gradle.kts`, konfigurasi `buildTypes.release` masih menggunakan:

```kotlin
signingConfig = signingConfigs.getByName("debug")
```

Artinya APK dan AAB yang berhasil dibangun saat ini **ditandatangani dengan debug keystore bawaan**, belum dengan release keystore produksi. Build ini cukup untuk pengujian lokal/CI dasar, **belum siap untuk dipublikasikan ke Google Play Store**.

### 2. Pengelolaan Secret

- Tidak ada API key, token, password, `key.properties`, `*.jks`, maupun `*.keystore` yang dimasukkan ke repository atau file workflow.
- Nilai yang dikirim melalui `--dart-define` ikut dikompilasi ke aplikasi klien sehingga **bukan secret**.
- Saat rilis bertanda tangan diterapkan nanti, keystore dan kredensial signing wajib disimpan melalui **GitHub Actions Secrets** dan hanya diinjeksikan pada workflow rilis yang dibatasi (bukan pada workflow `pull_request`, apalagi dari fork).

### 3. Versioning dan Rencana Versi Berikutnya

- Versi pada `ci-app/pubspec.yaml` saat ini: **`1.0.0+1`** (versi `1.0.0`, build number `1`).
- Mengikuti *semantic versioning* (`major.minor.patch+buildNumber`), rencana versi berikutnya untuk rilis setelah otomatisasi CI/CD dan konfigurasi signing siap adalah **`1.1.0+2`** (penambahan fitur kompatibel baru dan peningkatan alur rilis/otomatisasi, dengan build number dinaikkan dari `1` ke `2`).
- Tag Git **`v1.1.0`** sebaiknya hanya dibuat pada commit yang sudah lolos seluruh pemeriksaan workflow.

### 4. Risiko Lain yang Perlu Ditangani

- **Duplikasi source `ci-app/` vs Week 12:** perubahan di Week 12 tidak otomatis tersinkron ke `ci-app/` karena keduanya terpisah agar struktur Week 12 tetap utuh. Ke depannya perlu satu sumber kebenaran (*single source of truth*) bila repositori direstrukturisasi.
- **Belum dijalankannya GitHub Actions:** validasi penuh workflow (termasuk parsing YAML oleh GitHub Actions, instalasi `libsqlite3-dev`, build Android di Ubuntu, dan unggah artifact) baru dapat dipastikan setelah branch di-push ke remote.
- **Perbedaan versi Java lokal vs CI:** lokal menggunakan Java `22.0.2` (memunculkan peringatan non-blocking `restricted method in java.lang.System`), sedangkan workflow CI menggunakan Java Temurin `17` sesuai `compileOptions` Gradle.
- **Ketergantungan belum diperbarui:** `flutter pub get` melaporkan 12 paket memiliki versi lebih baru di luar constraint saat ini; pembaruan sebaiknya dilakukan terkontrol agar tidak memicu regresi.
- **Pengecekan manual sebelum rilis:** build sukses di CI tidak otomatis membuktikan kesiapan distribusi; izin Android, konfigurasi aplikasi, *privacy/security review*, signing produksi, dan uji perangkat fisik tetap harus ditinjau manual.

---

## Refleksi Pembelajaran

1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
   - Pemeriksaan `dart format --output=none --set-exit-if-changed .` langsung mendeteksi 13 dari 50 file yang belum sesuai format standar Dart.
   - Uji kegagalan sementara pada `ci-app/test/format_test.dart` membuktikan bahwa test runner mengembalikan exit code `1` (`Some tests failed.`) sehingga pipeline otomatis menahan build/merge ketika ada perilaku kode yang menyimpang.
2. **Informasi apa yang dibutuhkan untuk menyelidiki build yang gagal?**
   - Nama step yang gagal dan exit code, pesan error/stack trace lengkap (seperti nilai `Expected`, `Actual`, lokasi baris `test\format_test.dart 7:5`, atau output Gradle/analyzer), versi toolchain (`flutter --version` dan versi Java), hash commit/branch pemicu, serta artifact/log run pada tab Actions.
3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**
   - Penerapan *release signing* dengan keystore produksi (melalui GitHub Actions Secrets, bukan repository), peninjauan *version name* dan *build number* (`pubspec.yaml`), audit keamanan dan izin aplikasi (`AndroidManifest.xml`), pengujian manual alur utama pada perangkat Android nyata, serta keputusan publikasi ke Google Play Console atau distribusi ke pengguna.
