# Temuan Performa Baseline

## Lingkungan dan skenario

- Perangkat: `24117RN76O`
- Android: 16 (API 36)
- Mode: profile
- Jumlah data uji: 500 catatan aktif
- Skenario: tunggu 5 detik, scroll dari atas ke bawah lalu kembali ke atas,
  cari `Catatan Uji`, hapus pencarian, dan ulangi navigasi Settings/Notes
  sebanyak 5 kali.
- Screenshot:
  - ![Profil baseline](../screenshots/before-profile.png)
  - ![Memori baseline](../screenshots/before-memory.png)

## Temuan

### 1. Penanda jank baseline adalah 78

- Status: **Terukur**
- Bukti: screenshot Performance menunjukkan **119 FPS rata-rata** dan penanda
  jank **78**. Hanya sekitar 2 batang merah yang tampak, tetapi itu bukan
  penanda jank yang digunakan untuk perbandingan.
- Perbandingan: jank sebelum 78; sesudah 108; dengan demikian jank tidak turun.
- Limitasi: durasi rekaman dan tindakan Clear all sebelum baseline tidak
  terkontrol.
- Keterbatasan tambahan: Flame Chart per frame tidak direkam.
- Dampak: skenario scroll/pencarian/navigasi masih memiliki kejadian frame
  yang melampaui target performa. Chart tidak menampilkan frame time rata-rata
  atau p95 secara langsung, sehingga nilai tersebut tidak dibuat-buat.

### 2. Pencarian memindai 500 catatan pada setiap perubahan teks

- Status: **Dugaan didukung bukti kode**
- Bukti kode:
  - `_searchQuery` berubah lewat `setState` pada setiap `onChanged`
    (`notes_page.dart`).
  - `_buildNotesData` memanggil
    `const SearchNotes().call(items, _searchQuery)` dan mengembalikan hasil baru
    (`search_notes.dart`).
  - Implementasi pencarian menormalisasi query lalu menjalankan `where` pada
    seluruh `items` dan menghasilkan `List` baru.
- Dugaan: saat mengetik, kerja lintas 500 catatan dan rebuild daftar terjadi
  berulang; perlu dibandingkan dengan hasil Profiling CPU/Timeline setelah
  optimasi untuk memastikan dampaknya.

### 3. Seluruh daftar dibangun ulang saat provider atau state halaman berubah

- Status: **Dugaan didukung bukti kode**
- Bukti kode:
  - `NotesPage.build` mengamati `dirtyCountProvider`,
    `forceOfflineProvider`, dan `syncControllerProvider`.
  - `_buildNotesBody` mengamati `notesProvider`.
  - Perubahan pencarian memanggil `setState` pada `_searchQuery`, sehingga
    `NotesPage.build` dapat membangun ulang AppBar, body, dan FloatingActionButton
    meskipun hanya query yang berubah.
- Dugaan: penggunaan provider yang lebih selektif dan pemisahan widget statis
  dapat mengurangi rebuild. Buktinya belum terisolasi sebagai hotspot CPU.

### 4. Model seeding memuat 500 catatan sekaligus tanpa pagination

- Status: **Dugaan didukung bukti kode**
- Bukti kode:
  - `fetchNotes` menjalankan `db.query('notes', orderBy: 'updated_at DESC')`
    tanpa `limit` atau `offset`.
  - `_buildNotesList` menggunakan `ListView.builder`, tetapi `itemCount`
    berisi seluruh hasil yang sudah difilter.
- Dugaan: pagination yang diterapkan hanya membatasi `itemCount` UI menjadi
  blok bertahap. Karena `ListView.builder` sudah lazy, teknik ini tidak mengurangi
  jumlah catatan yang dibaca atau disimpan oleh database; pengaruhnya terhadap
  memori dan rendering perlu diukur terpisah.

### 5. Tiga snapshot belum membuktikan atau menyimpulkan leak secara formal

- Status: **Terukur untuk satu titik, dugaan untuk leak**
- Bukti baseline awal: snapshot `main-1` mencatat Dart Heap **18,9 MB** dan
  Reachable **15,0 MB**.
- Bukti leak check:
  - Snapshot 1: `ConsumerStatefulElement` 3 dan Dart Heap 19,5 MB.
  - Snapshot 2: `ConsumerStatefulElement` 6 dan Dart Heap 24,8 MB.
  - Snapshot 3: `ConsumerStatefulElement` 6 dan Dart Heap 28,8 MB.
  - Reachable tetap 14,4 MB pada ketiganya.
- Batas bukti: penambahan dan pertumbuhan heap memerlukan GC serta rekaman
  perbandingan yang lebih terkontrol sebelum dikaitkan dengan leak. Reachable
  yang konstan tidak membuktikan leak atau membuktikan tidak ada leak.
