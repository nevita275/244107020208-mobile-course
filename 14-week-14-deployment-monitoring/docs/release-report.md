# Release Report - Minggu 14

## Kandidat rilis

| Data | Nilai |
|---|---|
| Versi / build | 1.1.0 / 2 |
| Application ID | com.example.week14_deployment |
| Branch | feature/14-week-14-deployment-monitoring |
| Commit dasar | 48766c3de1db13079cbce8b6f60116f1fa1b84a0 |

Perubahan Minggu 14 belum di-commit saat build, sehingga commit dasar di atas
tidak memuat kode kandidat ini. Kandidat diidentifikasi dengan hash artefak.

| Artefak | Ukuran (byte) | SHA-256 |
|---|---|---|
| app-release.aab | 60133471 | CFF752042864F10FF94D78AA584D714C8394AD1A39F6ADFE2569C549B35697CF |
| app-release.apk (TELEMETRY_TEST=true) | 60047300 | 9089873BC42C0E55816F69E5AC9255F8A338F3F18B78996213932AE3582FBAC2 |

Signing: debug keystore. Tidak ada keystore produksi.

## Pemeriksaan

- dart format: 52 file, 0 perubahan (tanpa `firebase_options.dart`).
- flutter analyze --fatal-infos: tidak ada issue.
- flutter test: 63 lulus, 0 gagal (termasuk 4 test telemetry dengan fake).

## Distribusi

Firebase App Distribution, 29 Desember 2026 14.15 WIB. Invited 1, Accepted 1,
Downloaded 1.

![Distribusi](../screenshots/distribusi-app-distribution.png)

APK dipakai karena tidak ada akses Play Console. Jalur ini tidak menguji proses
Play Internal Testing, seperti unggah AAB dan pemeriksaan Play Console.

## Hasil uji perangkat

Perangkat 24117RN76O, Android 16 (API 36).

| Langkah | Harapan | Aktual |
|---|---|---|
| Pasang dari undangan tester | Terpasang versi 1.1.0 | Terpasang setelah pemindaian Play Protect |
| Tambah catatan | Event note_added tercatat | DebugView mencatat note_added 3 kali |
| Kirim error non-fatal | Laporan masuk Crashlytics | 1 non-fatal, 1 pengguna |
| Picu crash fatal lalu buka lagi | Laporan masuk Crashlytics | 1 crash, 1 pengguna |

## Arti event

| Nama | Arti | Parameter |
|---|---|---|
| note_added | Catatan berhasil ditambahkan | screen_name: nama layar (`notes`) |

Nama event sudah terlihat di DebugView. Nilai parameter berasal dari kode dan
belum diperiksa di dashboard.

## Temuan dan dampak

1. Crash fatal (buatan): `FirebaseCrashlyticsTestCrash`, versi 1.1.0. Crash-free
   users 0% dan crash-free sessions 80% karena hanya ada satu pengguna uji.
   Bukan bug pada alur utama.
2. Error non-fatal (buatan): `StateError` dari `settings_page.dart:122`.
3. Judul crash fatal tampil sebagai `q2.run` karena nama kode release
   disamarkan, sehingga stack trace native lebih sulit dibaca.
4. Release memakai debug signing: tidak boleh dirilis ke produksi.
5. APK uji menampilkan tombol crash: tidak boleh dibagikan di luar pengujian.

## Keputusan

Distribusi saya tahan dulu dan belum diperluas ke tester lain. Build ini masih
memakai debug signing, baru saya coba sendiri di satu HP, dan masih ada tombol
untuk memicu crash. Kode kandidatnya juga belum di-commit. Distribusi baru akan
saya lanjutkan setelah hal-hal tersebut diperbaiki dan diuji ulang.

## Prosedur rollback

1. Hapus rilis di App Distribution agar tidak bisa diunduh lagi.
2. Beri tahu tester untuk berhenti memakai build tersebut.
3. Perbaiki, naikkan build number (minimal 3), uji ulang, lalu distribusikan.
4. Catat alasan, bukti, dan versi perbaikan.


## Langkah berikutnya

- Siapkan signing release dengan keystore di luar repository.
- Buat APK tanpa `TELEMETRY_TEST`.
- Commit kode kandidat dan jalankan CI.
- Tambah tester dan perangkat.

## Penggunaan AI

- Antigravity (Gemini): menyiapkan project, kode telemetry, test, dan build.
- Claude: memandu Firebase, distribusi, pengujian, dan menyusun draf dokumen.
- Screenshot dashboard dan perangkat dibagikan ke Claude untuk dipandu; sebagian
  memuat alamat email.

Log yang disamarkan:

```text
FATAL     FirebaseCrashlyticsTestCrash - test crash buatan (versi 1.1.0)
NON-FATAL Bad state: Synthetic non-fatal telemetry test error
          package:week14_deployment/pages/settings_page.dart:122
```

Saran AI diverifikasi dengan `flutter analyze`, `flutter test`, pemasangan di
perangkat nyata, serta pengecekan DebugView dan Crashlytics.
