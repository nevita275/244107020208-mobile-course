# Minggu 11 - Optimasi Performa

Nama: Nevita Triya Yuliana 
Kelas: TI-3F 
Absen: 20 
NIM: 244107020208 

Aplikasi ini melanjutkan integrasi fitur catatan, posting, pengaturan, dan chat
dari Minggu 10. Minggu 11 menambahkan pengujian performa dengan 500 catatan,
optimasi pencarian dan daftar, serta dokumentasi hasil profil.

## Hasil Verifikasi

- `flutter pub get`: berhasil.
- `flutter analyze`: tidak ada issue.
- `flutter test`: 49 test lulus.

## Data Uji dan Profiling

Data 500 catatan aktif dapat disemai tanpa duplikat menggunakan:

```powershell
flutter run --profile --dart-define=SEED_NOTES=true -d <device-id>
```

Pengujian dilakukan pada perangkat `24117RN76O`, Android 16 (API 36), dengan
skenario scroll, pencarian `Catatan Uji`, dan lima navigasi Settings/Notes.

## Screenshot

### Profil sebelum

![Profil sebelum](screenshots/before-profile.png)

### Memori sebelum

![Memori sebelum](screenshots/before-memory.png)

### Profil sesudah

![Profil sesudah](screenshots/after-profile.png)

### Memori sesudah

![Memori sesudah](screenshots/after-memory.png)

## Hasil Utama

- Sebelum: FPS rata-rata 119 dan penanda jank 78. Hanya sekitar 2 batang merah
  yang tampak, tetapi penanda DevTools adalah 78 dan itulah nilai jank yang
  digunakan untuk perbandingan.
- Sesudah: FPS rata-rata 119 dan 108 jank pada rekaman sesudah.
- Jank tidak turun: 78 sebelum dan 108 sesudah.
- Durasi rekaman dan tindakan Clear all sebelum pengambilan baseline tidak
  terkontrol, sehingga perbandingan jank bersifat terbatas.
- Chart tidak menampilkan frame time rata-rata/p95 secara langsung.
- Flame Chart per frame tidak direkam.
- Leak check tiga snapshot:
  - Snapshot 1: `ConsumerStatefulElement` 3, Dart Heap 19,5 MB.
  - Snapshot 2: `ConsumerStatefulElement` 6, Dart Heap 24,8 MB.
  - Snapshot 3: `ConsumerStatefulElement` 6, Dart Heap 28,8 MB.
  - Reachable tetap 14,4 MB pada ketiga snapshot.
- Hasil ini tidak membuktikan optimasi membaik atau tidak membaik secara mutlak.
  Reachable tidak tumbuh, tetapi `ConsumerStatefulElement` bertambah pada
  snapshot kedua dan bertahan pada snapshot ketiga.

Detail teknik dan bukti ada di:

- [Temuan performa](docs/performance-findings.md)
- [Laporan performa](docs/performance-report.md)

## Optimasi

- Debounce pencarian 250 ms.
- Pagination UI bertahap 50 catatan.
- Riverpod `select` pada sinkronisasi dan badge.
- Pemisahan widget serta penggunaan `const` pada state statis.

## Refleksi

### Dampak terbesar

Dampak terbesar tidak dapat dipastikan. Setiap teknik tidak diukur secara
terpisah dan hasil total tidak membaik: jank meningkat dari 78 menjadi 108.
ListView tetap lazy, sementara pagination hanya membatasi `itemCount`; database
tetap memuat 500 catatan, sehingga manfaat dari teknik tersebut tidak dapat
dipisahkan dari perubahan lain.

### Cara verifikasi

Verifikasi dilakukan pada HP yang sama dengan mode profile dan skenario manual
yang diupayakan sama, tetapi durasi rekaman tidak terkontrol. Pemeriksaan leak
menggunakan tiga snapshot heap: ConsumerStatefulElement 3/6/6 dan Dart Heap
19,5/24,8/28,8 MB.

### Trade-off

- Pagination menambah tombol muat 50 catatan sehingga pengguna mengendalikan
  berapa banyak catatan yang dirender.
- Debounce menunda pembaruan pencarian selama 250 ms.
- Widget dan provider yang dipisahkan menambah struktur kode tetapi menyederhanakan
  rebuild.

### Kapan optimasi prematur dihindari

Optimasi prematur dihindari dengan mengukur baseline terlebih dahulu, mengaitkan
setiap perubahan dengan temuan terukur atau dugaan kode yang jelas, dan tetap
menguji fitur lama. Kode seperti pencarian, provider, dan pagination tidak
diubah hanya karena dianggap lambat tanpa bukti atau skenario pengukuran yang
tetap.
