# Laporan Optimasi Performa

## Identitas

- Nama: Nevita Triya Yuliana
- Kelas: TI-3F
- Absen: 20
- NIM: 244107020208

## Lingkungan pengujian

- Perangkat: `24117RN76O`
- Android: 16 (API 36)
- Build: profile
- Jumlah data: 500 catatan aktif
- Skenario tetap:
  1. Tunggu 5 detik setelah daftar muncul.
  2. Scroll atas-bawah lalu kembali ke atas selama 10 detik.
  3. Cari `Catatan Uji`, hapus pencarian selama 10 detik.
  4. Ulangi navigasi Settings/Notes sebanyak 5 kali.

## Metrik sebelum optimasi

| Metrik | Hasil |
|---|---|
| FPS rata-rata | 119 |
| Frame jank | 78 (penanda DevTools) |
| Frame time rata-rata/p95 | Tidak ditampilkan pada chart |
| Dart Heap, snapshot tunggal `main-1` | 18,9 MB |
| Reachable, snapshot tunggal `main-1` | 15,0 MB |

Hanya sekitar 2 batang merah yang tampak pada visual chart. Nilai 2 bukan
angka penanda jank; perbandingan memakai penanda DevTools baseline 78 terhadap
108 sesudah. Durasi rekaman dan tindakan Clear all sebelum baseline tidak
terkontrol, sehingga durasi kedua rekaman dan kebersihan penghitung jank tidak
dapat dipastikan sama.

Screenshot:
![Profil sebelum](../screenshots/before-profile.png)
![Memori sebelum](../screenshots/before-memory.png)

## Temuan

Temuan lengkap tersedia di
[performance-findings.md](performance-findings.md). Ringkasannya:

1. Rekaman baseline memiliki penanda jank 78 pada skenario 500 catatan.
2. Pencarian memindai dan membentuk daftar baru untuk seluruh hasil pada setiap
   perubahan teks.
3. Build halaman dapat mengamati beberapa state yang tidak perlu untuk
   perubahan pencarian atau sinkronisasi.
4. 500 catatan dibaca sekaligus meskipun `ListView.builder` membatasi widget
   yang dirender.
5. Snapshot memori tunggal tidak membuktikan leak.

## Optimasi yang diterapkan

1. **Debounce pencarian 250 ms**
   - Mengurangi pemanggilan pencarian saat setiap ketikan.
   - Dipisahkan dari perubahan controller agar query tidak difilter sesaat
     sebelum pengguna selesai mengetik.

2. **Pagination UI 50 catatan**
   - Membatasi `itemCount` UI menjadi bertahap 50 catatan per blok.
   - `ListView.builder` sudah lazy, sehingga optimasi ini bukan pengurangan
     500 tile menjadi 50 tile. Database tetap memuat 500 catatan.

3. **Riverpod `select`**
   - Status sinkronisasi hanya mengamati `isLoading`.
   - Badge hanya mengamati record loading/error/count yang relevan.
   - Bertujuan mengurangi rebuild saat state tidak relevan berubah.

4. **Pemisahan dan konfigurasi widget const**
   - Search field, badge, indikator loading, dan dekorasi statis menggunakan
     widget const dan widget terpisah.

Tidak ada package gambar atau package baru ditambahkan. Tidak ada gambar
jaringan digunakan, karena pemeriksaan kode tidak menemukan kebutuhan package
tambahan.

## Metrik sesudah optimasi

| Metrik | Hasil |
|---|---|
| FPS rata-rata | 119 |
| Frame jank | 108 |
| Frame time rata-rata/p95 | Tidak ditampilkan pada chart |
| Frame merah pada chart | Terlihat sekitar 9 ms sebagai perkiraan visual |
| Leak snapshot 1 | `ConsumerStatefulElement` 3; Dart Heap 19,5 MB |
| Leak snapshot 2 | `ConsumerStatefulElement` 6; Dart Heap 24,8 MB |
| Leak snapshot 3 | `ConsumerStatefulElement` 6; Dart Heap 28,8 MB |
| Reachable snapshot 1/2/3 | 14,4 MB pada ketiganya |

Catatan tambahan: Flame Chart per frame tidak direkam, sehingga frame time dan
hotspot per frame tidak dapat dianalisis lebih lanjut.

Screenshot:
![Profil sesudah](../screenshots/after-profile.png)
![Memori sesudah](../screenshots/after-memory.png)

## Interpretasi

Data ini **tidak membuktikan bahwa optimasi membaik**:

- FPS tetap 119.
- Jumlah penanda jank tercatat berubah dari 78 menjadi 108. Perbedaan ini berasal dari
  dua rekaman skenario yang terpisah; tidak ada frame time rata-rata/p95 untuk
  membandingkan keduanya secara kuat.
- Heap naik dari 19,5 menjadi 24,8 MB pada snapshot kedua, lalu 28,8 MB pada
  snapshot ketiga. Reachable tetap 14,4 MB pada ketiganya.
  `ConsumerStatefulElement` naik dari 3 menjadi 6 pada snapshot kedua dan tetap
  6 pada snapshot ketiga.
- Data Reachable yang konstan tidak membuktikan leak secara formal; pertumbuhan
  Dart Heap perlu dikonfirmasi dengan proses GC dan perbandingan yang terkontrol.
- Snapshot baseline (18,9 MB) dan snapshot sesudah (19,5 MB) bukan
  perbandingan sebelum/sesudah yang sama persis karena baseline hanya memiliki
  satu snapshot dan tidak menyertakan urutan heap snapshot sebelum/sesudah
  navigasi.

## Verifikasi kode

- `flutter analyze`: tidak ada issue.
- `flutter test`: 49 test lulus.
- Test baru mencakup seeding idempotent 500 catatan aktif, pagination 50 item,
  dan debounce pencarian.
