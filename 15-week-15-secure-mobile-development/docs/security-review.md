# Security Review Week 15

## 1. Ringkasan

Review dilakukan pada source code, AndroidManifest, konfigurasi Gradle,
merged manifest, dependency, dan build di HP 24117RN76O (Android 16).
Versi yang diuji 1.2.0+3.

- Baseline: analyze tanpa issue, 64 test lulus.
- Setelah hardening: analyze tanpa issue, 67 test lulus.
- Pencarian `print`, `debugPrint`, `developer.log`, dan `LogInterceptor` di
  `lib/` tidak menemukan hasil.
- Tidak ditemukan API key yang ditulis langsung di kode.

## 2. Temuan

| ID | Temuan | Bukti | Dampak | Kemungkinan | Severity | Mitigasi | Status |
|---|---|---|---|---|---|---|---|
| SEC-001 | Backup belum diatur eksplisit | AndroidManifest.xml | Data lokal bisa ikut ter-backup | Sedang | Sedang | allowBackup="false" | Diperbaiki |
| SEC-002 | API key Gemini dipakai di sisi client | gemini_chat_repository.dart | Key bisa diambil pada perangkat yang dikompromikan | Sedang | Tinggi | Backend perantara | Diterima |
| SEC-003 | Batas 20 request hanya di client | ai_chat_store.dart | Kuota bisa dilewati | Sedang | Sedang | Batas di server | Diterima |
| SEC-004 | Release memakai debug signing | android/app/build.gradle.kts | Tidak layak produksi | Sedang | Sedang | Keystore di luar repo | Diterima untuk praktikum |
| SEC-005 | SecureApiKeyStore belum punya test | Folder test/ | Perilaku simpan dan hapus belum terbukti | Sedang | Rendah | Unit test | Diperbaiki |
| SEC-006 | Catatan tersimpan tanpa enkripsi | databases/offline_notes.db | Isi catatan terbaca pada perangkat root atau build debug | Sedang | Sedang | Enkripsi database | Diterima |

## 3. Perbaikan: sebelum dan sesudah

### Backup (SEC-001)

- Sebelum: tidak ada atribut `allowBackup`.
- Sesudah: `android:allowBackup="false"`.
- Verifikasi: atribut muncul di merged manifest release.

### Cleartext traffic (hardening tambahan)

- Sebelum: tidak diatur. Default target SDK 36 sudah menolak cleartext.
- Sesudah: `android:usesCleartextTraffic="false"` ditulis eksplisit.
- Verifikasi: atribut muncul di merged manifest release.

![Sebelum](../screenshots/before-manifest.png)
![Sesudah](../screenshots/after-manifest.png)

### Obfuscation

- Sebelum: build release tanpa obfuscation.
- Sesudah: `--obfuscate --split-debug-info=build/symbols`.
- Verifikasi: APK dan AAB berhasil dibuat; aplikasi tetap bisa menambah catatan
  dan menyimpan API key.
- Catatan: build menampilkan peringatan bahwa library masih memuat informasi
  debug DWARF, jadi perlindungannya tidak penuh.

![Build](../screenshots/build-obfuscate.png)

| Artefak | Ukuran | SHA-256 |
|---|---|---|
| app-release.apk | 54.2 MB | 0A7AE55696D13399DC2FB8C0816579368D86726877F532FD7CD8295F8103BA08 |
| app-release.aab | 54.3 MB | BA313AF3EE70B3950E2B87EA45B1CD4A2D5AD7337D2E8C7B8EAB918A08BF085B |

### Test penyimpanan API key (SEC-005)

Tiga test baru dengan penyimpanan tiruan: simpan tanpa spasi tepi, tolak input
kosong, dan hapus key.

![Analyze dan test](../screenshots/analyze-test.png)

## 4. Uji di perangkat

| Uji | Hasil |
|---|---|
| Simpan API key dummy | Tampil pesan tersimpan aman |
| Simpan input kosong | Ditolak dengan pesan |
| Cari `DUMMY-KEY` di data aplikasi (build debug) | Tidak ditemukan |
| Cari isi catatan di database | Ditemukan sebagai teks biasa |

![Input kosong](../screenshots/03-input-kosong-ditolak.png)
![Penyimpanan](../screenshots/secure-storage.png)

Hasil pencarian teks ini tidak membuktikan key mustahil diambil; hanya
menunjukkan key tidak tersimpan sebagai teks biasa.

Respons 401, 403, 429, dan 503 sudah diuji dengan fake pada test repository
Gemini.

## 5. Penggunaan AI

- Alat: Antigravity (baseline dan analisis awal), Claude (panduan hardening,
  test, pengujian, dan draf dokumen).
- Prompt utama: review keamanan Week 15 sesuai modul, lakukan minimal tiga
  perbaikan, beri bukti sebelum dan sesudah, jangan mengarang hasil.
- Konteks yang dibagikan: manifest, secure_api_key_store.dart, main.dart,
  dokumen analisis, output terminal, dan screenshot. Key yang diuji dummy.
  Satu output terminal sempat memuat ID instalasi Firebase.
- Koreksi: perintah pencarian catatan dari AI salah karena spasi pada kata
  kunci, lalu diganti dan diuji ulang.
- Tidak diterapkan: certificate pinning, karena domain yang dipakai milik pihak
  ketiga dan pinning tanpa rencana rotasi bisa memutus akses.

| Checklist modul | Hasil |
|---|---|
| Temuan merujuk kode yang ada | Ya, ada lokasi file |
| False positive | Nama variabel api key bukan secret hardcoded |
| False negative | Mungkin ada; belum uji penetrasi dan jaringan |
| Sesuai versi paket | Lolos analyze dan test |
| Risiko baru dari perbaikan | Data tidak bisa dipulihkan dari backup |
| Ada bukti | Test, manifest release, dan uji perangkat |
