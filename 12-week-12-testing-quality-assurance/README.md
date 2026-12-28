# Minggu 12 - Pengujian dan Jaminan Kualitas

Nama: Nevita Triya Yuliana

Kelas: TI-3F

Absen: 20

NIM: 244107020208

## Ringkasan

Week 12 melanjutkan aplikasi Week 11 tanpa membuat aplikasi baru. Fitur yang
dipertahankan meliputi CRUD catatan, pencarian, sinkronisasi, posts, pengaturan,
dan chat AI. Pengujian menggunakan unit test, widget test, integration test,
fake repository, dan dependency override agar tidak bergantung pada internet,
API Gemini asli, API key, database nyata, atau data pribadi.

## Skenario Pengujian

| ID | Jenis | Fitur | Langkah | Hasil yang Diharapkan |
|---|---|---|---|---|
| W12-U01 | Unit/sukses | Validasi judul | Panggil pencarian dan validasi dengan judul normal | Judul diterima dan cocok |
| W12-U02 | Unit/edge | Validasi judul | Uji teks kosong, hanya spasi, dan spasi kiri-kanan | Judul ditolak atau di-normalisasi |
| W12-U03 | Unit/error | Repository catatan | Jalankan GetNotes atau sinkronisasi dengan fake failure | Failure diteruskan secara eksplisit |
| W12-W01 | Widget/sukses | Tambah catatan | Buka form, isi judul, dan simpan | Catatan muncul di daftar |
| W12-W02 | Widget/invalid | Tambah catatan | Kosongkan judul atau isi hanya spasi | Pesan Judul wajib diisi tampil |
| W12-W03 | Widget/empty | Data kosong | Render repository tanpa catatan | Empty state Belum ada catatan tampil |
| W12-W04 | Widget/error | Loading/error | Berikan fake loading atau failure | State loading/error tampil dan data lama tidak diam-diam hilang |
| W12-W05 | Widget/edge | Pencarian | Gunakan query case-insensitive, spasi, atau tanpa hasil | Hasil cocok atau empty state pencarian tampil |
| W12-I01 | Integrasi/sukses | Tambah/cari | Buka aplikasi, tambah catatan, cari judulnya, lalu hapus | Catatan tampil, hasil pencarian cocok, dan data uji dibersihkan |
| W12-I02 | Integrasi/error | Offline/sinkronisasi | Belum diuji melalui `integration_test/app_test.dart`; hanya diuji pada widget/unit test | Status: belum diuji |
| W12-A01 | Unit/error | Posts | Gunakan cache fake dan remote fake gagal | Cache dipertahankan serta refreshFailure ditampilkan |
| W12-A02 | Widget/error | Chat AI | Kirim pesan dengan fake repository gagal | Pesan error tampil tanpa API Gemini atau internet |

## Cara Menjalankan

```powershell
cd 12-week-12-testing-quality-assurance
flutter pub get
flutter analyze
flutter test
flutter test --coverage
flutter devices
flutter test integration_test/app_test.dart -d <device_id>
```

Untuk menjalankan aplikasi pada Android:

```powershell
flutter run -d <device_id>
```

## Hasil Asli

| Pemeriksaan | Awal | Akhir |
|---|---:|---:|
| flutter analyze | Tidak ada issue setelah setup diperbaiki | 0 issue |
| flutter test | 49 lulus, 0 gagal | 59 lulus, 0 gagal |
| Integration test | Belum tersedia | 1 lulus, 0 gagal pada jrfm89j7dqcqww5p |
| Coverage LH/LF | 525/965 | 654/965 |
| Coverage persen | 54.40% | 67.77% |

Baseline awal sempat gagal saat setup penyalinan karena folder lib/test
tersarang dan import package lama. Setelah struktur diperbaiki, baseline final
dinyatakan 49 test lulus. Percobaan integration pertama gagal karena assertion
menemukan judul pada dialog dan tile sekaligus; assertion kemudian dibatasi ke
ListView dan rerun berhasil.

## Bukti Gagal dan Lulus

### Pencarian case-insensitive

- Rusak: menghapus normalisasi lower-case.
- Gagal: test pencarian case-insensitive menghasilkan daftar kosong.
- Pulih: normalisasi query di `SearchNotes` dikembalikan.
- Lulus: 4 test pencarian lulus.

#### Bukti Gagal

![Bukti gagal pencarian](screenshots/terminal-proof-fail.png)

#### Bukti Lulus

![Bukti lulus pencarian](screenshots/terminal-proof-pass.png)

### Judul hanya spasi

- Rusak: validator tidak lagi memeriksa `trim().isEmpty`.
- Gagal: pesan "Judul wajib diisi" tidak ditemukan.
- Pulih: validator trim dikembalikan.
- Lulus: widget test judul spasi lulus.

### Propagasi kegagalan sinkronisasi

- Rusak: kegagalan `markAllSynced` sengaja dikembalikan sebagai count sukses.
- Gagal: test mengharapkan count 0 dan failure, tetapi menerima count 2 tanpa
  failure.
- Pulih: failure dikembalikan dan count dibuat 0.
- Lulus: test sinkronisasi kegagalan lulus.

### Screenshot Terminal

#### Analyze

![Analyze](screenshots/terminal-analyze.png)

#### Unit dan Widget Test

![Unit dan widget test](screenshots/terminal-unit-widget.png)

#### Integration Test

![Integration test](screenshots/terminal-integration.png)

#### Coverage

![Coverage](screenshots/terminal-coverage.png)

Seluruh enam bukti terminal telah tersedia dan ditautkan di README.

## Temuan Belum Selesai

- Implementasi database SQLite sungguhan dan API/network sungguhan belum menjadi
  target utama test agar pengujian tetap offline dan deterministik.
- Fitur chat AI memiliki dependency Gemini/API key nyata, tetapi test tidak
  menggunakannya; fake repository dan HTTP adapter digunakan untuk menguji
  kemungkinan sukses maupun gagal.
- Belum semua state pengaturan, sinkronisasi, posts, dan chat ter-cover sebagai
  widget test.
- 311 dari 965 baris LH belum tercakup pada pengukuran akhir. Angka ini bukan
  bukti semua kasus teruji; test ditambahkan berdasarkan perilaku, bukan untuk
  mengejar persentase.

## Refleksi

### Bug yang paling mungkin terlewat

Bug yang paling mungkin terlewat adalah regresi pada validasi judul atau
perubahan pencarian case-insensitive. Kesalahan sinkronisasi yang diam-diam
menjadi sukses juga berisiko karena pengguna dapat mengira catatan sudah
tersinkron.

### Mengapa fake diperlukan

Fake diperlukan untuk database, cache, API, dan secure storage karena test dapat
dikendalikan tanpa data pribadi, API key, jaringan, atau server. Fake membuat
hasil sukses/error terulang, cepat, dan konsisten. Dependency injection melalui
provider memisahkan UI/notifier dari implementasi sumber data.

### Nilai widget test dan integration test

Widget test memeriksa tampilan dan interaksi terbatas secara cepat, misalnya
pesan validasi, empty state, loading, error, dan pencarian. Integration test
memeriksa beberapa lapisan aplikasi bersama-sama pada perangkat nyata. Widget
test membantu menemukan regresi UI lokal; integration test membuktikan alur
pengguna utama dapat berjalan end-to-end.

## Screenshot Aplikasi

### 01 - Daftar Catatan

![Daftar catatan](screenshots/01-daftar-catatan.png)

### 02 - Form Tambah

![Form tambah](screenshots/02-form-tambah.png)

### 03 - Input Tidak Valid

![Input tidak valid](screenshots/03-input-tidak-valid.png)

### 04 - Catatan Ditambahkan

![Catatan ditambahkan](screenshots/04-catatan-ditambah.png)

### 05 - Pencarian

![Pencarian](screenshots/05-pencarian.png)

### 06 - Pencarian Kosong

![Pencarian kosong](screenshots/06-pencarian-kosong.png)

### 07 - Error Offline

![Error offline](screenshots/07-error-offline.png)

## Pemenuhan Tugas

- Tugas: unit test, widget test, integration test, coverage, dan README telah
  dicakup.
- Refleksi: bug yang mungkin terlewat, manfaat fake, dan perbedaan widget versus
  integration test telah ditulis.
- Bukti terminal: analyze, unit/widget, integration, coverage, gagal, dan lulus
  telah dipotret dan ditautkan.
