**NAMA : NEVITA TRIYA YULIANA**

**KELAS : TI-3F**

**ABSEN : 20**

# AI-Assisted Development / Vibe Coding

---

<details>
<summary>Deskripsi dan Tujuan</summary>

## Deskripsi dan tujuan

Week 9 menyiapkan pengembangan berbantuan AI pada aplikasi Notes yang sudah
ada di [`08-week-8-mid-project-review`](../08-week-8-mid-project-review/).
Tujuannya adalah menggunakan AI secara terarah, memeriksa kebenaran saran dan
kode, mencatat keputusan, serta memverifikasi perubahan secara mandiri.

Persiapan struktur dan dokumentasi sudah dilakukan. Implementasi Search Notes
berada di project Week 8 dan diverifikasi dengan analyzer, test otomatis, serta
pengujian manual pada Redmi Note 14. Folder Week 9 berisi dokumentasi dan bukti,
bukan salinan kode aplikasi.

</details>

<details>
<summary>Praktikum: Generate Satu Fitur Kecil — Search Notes</summary>

## Fitur yang dikembangkan

- Pencarian Notes berdasarkan judul, tanpa membedakan huruf besar/kecil.
- Query kosong menampilkan semua catatan.
- Empty state awal (`Belum ada catatan`) berbeda dari empty state pencarian
  (`Tidak ada catatan yang cocok`).
- Operasi tambah, baca, ubah, dan hapus Notes tetap menggunakan alur yang ada.

</details>

<details>
<summary>Persiapan Project: Struktur, Teknologi, dan Arsitektur</summary>

## Struktur folder Week 9

Implementasi dan test tetap berada di project Week 8. Snapshot `lib/` Week 9
yang sebelumnya berisi salinan identik sudah dihapus; tidak ada kode aplikasi
atau test yang dihapus.

```text
09-week-9-ai-assisted-development/
├── README.md
├── docs/
│   └── ai-log.md
└── screenshots/
    ├── .gitkeep
    ├── week9-android-empty-after-crud.png
    ├── week9-android-empty-list.png
    ├── week9-android-search-empty-with-data.png
    ├── week9-android-search-match.png
    └── week9-android-search-no-match.png
```

## Teknologi dan dependency

Project yang digunakan adalah project Flutter Week 8; tidak dibuat project baru
dan tidak ada dependency yang ditambahkan. Implementasi Search Notes tetap di
`08-week-8-mid-project-review/lib/features/notes/`, dan test tetap di
`08-week-8-mid-project-review/test/`. Snapshot `lib/` Week 9 yang sebelumnya
berisi salinan identik sudah dihapus; penghapusan itu tidak mengubah kode atau
test Week 8. Struktur deliverable Week 9 berisi README, `docs/`, dan
`screenshots/`.
Dependency yang tercantum di
`08-week-8-mid-project-review/pubspec.yaml`:

- Flutter SDK
- `cupertino_icons: ^1.0.8`
- `flutter_riverpod: ^3.4.3`
- `shared_preferences: ^2.5.6`
- `sqflite: ^2.4.4+2`
- `path: ^1.9.1`
- `dio: ^5.11.1`
- `sqflite_common_ffi: ^2.4.4`
- Dev dependencies: `flutter_test` (Flutter SDK), `flutter_lints: ^6.0.0`

## Arsitektur project

Project Week 8 memiliki `lib/features/notes/` dengan lapisan `presentation`,
`domain`, dan `data`. `Note` adalah entity domain, `NoteModel` memetakan baris
SQLite, kontrak `NoteRepository` berada di domain, dan
`NoteRepositoryImpl` berada di data. Riverpod menyediakan state dan dependency
wiring. Use case `GetNotes` dan `SyncNotes` tersedia. Ini adalah penerapan
feature-first/Clean Architecture sebagian, bukan pemisahan menyeluruh: misalnya
`NotesNotifier` memanggil repository secara langsung untuk operasi CRUD dan
jumlah catatan dirty.

Ringkasan alur Notes:

```text
NotesPage
  -> notesProvider / NotesNotifier (Riverpod)
  -> GetNotes untuk memuat daftar; repository untuk mutasi
  -> NoteRepository (kontrak domain)
  -> NoteRepositoryImpl
  -> openNotesDb / SQLite

NotesPage -> SearchNotes (filter judul lokal pada daftar yang sudah dimuat)
```

Temuan bersumber dari pemeriksaan kode project Week 8. Rincian kelas, file,
test, serta batas arsitektur dicatat di
[`docs/ai-log.md`](docs/ai-log.md).
Widget tidak mengakses database langsung. SearchNotes berada di domain dan
memfilter daftar di memori; repository dan database tidak diubah.

</details>

<details>
<summary>Praktikum: Verifikasi 6 Langkah</summary>

## Cara menjalankan aplikasi

Jalankan dari root repository. Pastikan perangkat Android sudah mengaktifkan
USB debugging dan muncul pada `flutter devices`, lalu gunakan ID yang
ditampilkan:

```powershell
Set-Location .\08-week-8-mid-project-review
flutter pub get
flutter devices
flutter run -d jrfm89j7dqcqww5p
```

Pada pengujian 2 Desember 2026, Flutter berhasil membangun, memasang, dan
menjalankan aplikasi pada Redmi Note 14. ID perangkat dapat berubah; ganti
dengan ID aktual dari `flutter devices`.

## Cara menguji fitur

Jalankan perintah berikut dari folder project Week 8:

```powershell
flutter analyze
flutter test
flutter test test/search_notes_test.dart test/notes_page_test.dart test/sync_test.dart
```

Hasil test otomatis mencakup unit test filter, widget test empty state dan
pencarian cocok, serta test Notes/sinkronisasi yang sudah ada.

## Hasil `flutter analyze` dan `flutter test`

- Hasil terbaru pada audit 5 Desember 2026, dijalankan dari project Week 8:
  `flutter analyze` exit 0, **No issues found!** (13.0 detik), dan
  `flutter test` exit 0, **35 lulus, 0 gagal**
  (`00:23 +35: All tests passed!`).
- Test terarah `flutter test test/search_notes_test.dart
  test/notes_page_test.dart` juga lulus: exit 0, **13 lulus, 0 gagal**
  (`00:20 +13: All tests passed!`).
- Run 5 Desember yang lebih awal, dilaporkan pemilik tugas, juga lulus:
  analyzer 76.2 detik dan full test 35/35 (`00:13 +35`). Run tersebut
  dipertahankan sebagai hasil historis pada tanggal yang sama.
- Resolusi dependency menampilkan 24 package dengan versi lebih baru yang
  tidak sesuai batasan saat ini. Tidak ada dependency yang diperbarui; ini
  bukan kegagalan analyzer atau test.
- Hasil historis 3 Desember 2026 juga lulus: analyzer exit 0,
  **No issues found!** (66.8 detik), dan full test **35 lulus, 0 gagal**.
- Test terarah Search Notes, Notes, dan sync yang terdahulu mencatat
  **18 lulus, 0 gagal**; hasil terarah audit ini mencakup file Search Notes
  dan Notes page.
- Pemeriksaan formatter read-only
  (`dart format --output=none --set-exit-if-changed .`) gagal menelusuri path
  transform Android yang tidak tersedia di bawah `build/`. Pemeriksaan
  formatter terarah (`dart format --set-exit-if-changed lib test`) exit 0:
  **32 file, 0 berubah**. Error root dan hasil lengkap ada di AI Log.
- Pengujian Android manual sebelumnya mencakup daftar kosong, query kosong,
  query cocok case-insensitive, no-match, tambah, ubah, dan hapus. Pengujian
  tersebut tidak dijalankan ulang pada 5 Desember; catatan sementara dihapus
  setelah sesi perangkat terdahulu.

### Audit kesesuaian modul Week 9

| Persyaratan | Status | Alasan dan bukti |
|---|---|---|
| Persiapan project dan struktur Week 9 | **SUDAH TERPENUHI** | Project Week 8 digunakan sebagai sumber implementasi; deliverable Week 9 berisi README, `docs/`, dan `screenshots/`, tanpa snapshot kode duplikat. Struktur tercantum di atas. |
| Generate satu fitur kecil dan prompt 5 slot | **SUDAH TERPENUHI** | Search Notes, prompt, dan konteks aktual project terdokumentasi di [AI log](docs/ai-log.md). |
| Verifikasi kode, API, arsitektur, dan test | **SUDAH TERPENUHI** | Hasil terbaru 5 Desember dari project Week 8: analyzer bersih dan seluruh test 35/35 lulus; detail dan hasil historis ada di AI log. |
| AI Prompt Challenge | **SUDAH TERPENUHI** | Saran widget test diterima dan test ditambahkan; dua saran lainnya ditolak dengan alasan teknis dan bukti di AI log. |
| Bukti bug produk atau halusinasi AI | **BELUM TERBUKTI** | Pemeriksaan tidak menemukan bug/API fiktif yang dapat direproduksi. Celah widget-test coverage bukan bug perilaku. |
| Debugging bug dengan test merah dan hijau | **BELUM DIKERJAKAN** | Tidak ada bug valid untuk direproduksi; red-green tidak dibuat-buat. |
| Refactoring Challenge | **SUDAH TERPENUHI** | `NotesPage` dipecah menjadi helper dan filter berada di use case domain; rinciannya ada di bagian Debugging dan Refactor. |
| Prompt dan respons awal AI mentah | **BELUM LENGKAP** | Prompt dan ringkasan respons tersedia, tetapi kode awal verbatim tidak ada di transkrip tersimpan. |
| Refleksi empat pertanyaan | **SUDAH DIJAWAB** | README memuat jawaban untuk keempat pertanyaan. Status ini hanya menyatakan jawaban tersedia, bukan menilai atau mengesahkan pengalaman pribadi. |
| Manual test navigasi dan sinkronisasi | **BELUM DIKERJAKAN** | Tidak termasuk skenario manual yang terdokumentasi. |
| Formatter root | **BELUM LENGKAP** | Perintah root gagal menelusuri output transform Android di `build/`; format terarah `lib test` lulus. |

Rincian bukti, batasan transkrip, dan audit per materi ada di
[`docs/ai-log.md`](docs/ai-log.md). Status di atas tidak menyatakan Week 9
selesai 100%.

</details>

<details>
<summary>Praktikum: Formula 5 Slot dan AI Prompt Challenge</summary>

## Dokumentasi prompt dan keputusan AI

Prompt utama menggunakan lima slot:

> **Peran:** Senior Flutter Developer.<br>
> **Konteks:** Project Week 8 memakai feature-first pada Notes, Riverpod,
> repository pattern, SQLite, dan use case `GetNotes`; pencarian memfilter
> daftar Notes yang sudah dimuat.<br>
> **Tugas:** Tambahkan pencarian judul case-insensitive, query kosong yang
> menampilkan semua catatan, dan empty state pencarian yang berbeda dari empty
> state daftar kosong.<br>
> **Batasan:** Pertahankan CRUD dan sinkronisasi; widget tidak mengakses
> database; ikuti arsitektur yang ada; jangan menambah dependency atau
> mengubah schema.<br>
> **Format keluaran:** Daftar file, implementasi, unit/widget tests, dan cara
> verifikasi; tandai API/asumsi yang perlu diperiksa.

Prompt dan konteks project tersedia di [`docs/ai-log.md`](docs/ai-log.md).
Respons awal AI terdokumentasi sebagai ringkasan implementasi, bukan kode
mentah verbatim; transkrip yang tersedia tidak memuat salinan lengkap kode
awal. Keputusan saran AI diringkas di bawah. Belum ditemukan bug
produk/halusinasi AI yang terbukti. Kesenjangan widget test pencarian sukses
diterima dan ditutup dengan test tambahan; itu bukan bug perilaku aplikasi.

### Keputusan saran AI

| Saran | Keputusan | Alasan teknis | Bukti kode/test |
|---|---|---|---|
| Tambahkan widget test untuk pencarian sukses | **Accept** | Sebelum tambahan, pencocokan case-insensitive hanya diuji pada use case; widget test belum memastikan query dari field menampilkan hasil cocok. | `test/notes_page_test.dart:38` menguji query `CATATAN`; `test/search_notes_test.dart:17` menguji case-insensitive. Full suite terbaru (5 Desember): **35/35 lulus**. |
| Pindahkan query dari `NotesPage` ke `NotesNotifier` | **Reject** | Query hanya mengatur tampilan dan merupakan state sementara presentasi; filtering tetap di use case, sedangkan notifier memegang daftar dan mutasi Notes. | `notes_page.dart:22,253` menyimpan/memperbarui query lokal. Pencarian `_searchQuery` pada `notes_providers.dart` tidak menemukan match; provider mengelola daftar dan mutasi Notes. |
| Hindari mengembalikan list sumber untuk query kosong | **Reject** | Alur saat ini hanya meneruskan hasil untuk dibaca UI dan tidak memutasi list. Tidak ada bukti bahwa alias menyebabkan perubahan data; copy list tidak diperlukan untuk perilaku saat ini. | `search_notes.dart:8` mengembalikan input untuk query kosong; `notes_page.dart:145` meneruskan hasil ke rendering. `search_notes_test.dart:12` menguji query kosong/spasi mengembalikan semua Notes. Test khusus immutability tidak ada. |

</details>

<details>
<summary>Testing dan Screenshot Bukti</summary>

## Screenshot bukti

### Daftar Notes kosong

![Redmi Note 14 — daftar Notes kosong](screenshots/week9-android-empty-list.png)

### Pencarian cocok (case-insensitive)

![Redmi Note 14 — query WEEK9 menemukan catatan](screenshots/week9-android-search-match.png)

### Pencarian tanpa hasil

![Redmi Note 14 — query tidak cocok menampilkan empty state pencarian](screenshots/week9-android-search-no-match.png)

### Setelah catatan uji dihapus

![Redmi Note 14 — daftar kembali kosong setelah CRUD](screenshots/week9-android-empty-after-crud.png)

### Query kosong dengan catatan tersedia

![Redmi Note 14 — query kosong dengan catatan tersedia](screenshots/week9-android-search-empty-with-data.png)

README ini mencatat hasil otomatis dan manual yang telah dilakukan. Sinkronisasi,
navigasi ke Posts/Pengaturan, dan verifikasi bug/halusinasi yang valid belum
menjadi bagian dari pengujian manual kali ini. Bukti bug/halusinasi yang valid
belum ditemukan, dan formatter pada root project masih gagal menelusuri output
transform di `build/`.

</details>

<details>
<summary>Praktikum: Debug dengan Test Merah dan Refactor ke Layer yang Benar</summary>

## Debugging dan Refactor

- Pemeriksaan query kosong/spasi, pencarian case-insensitive, dan no-match
  melalui test tidak menemukan bug fungsional yang dapat direproduksi. Red test
  palsu tidak dibuat; celah widget test pencarian sukses ditutup sebagai
  perbaikan cakupan test, bukan diklaim sebagai bug.
- Saat edit manual, `dart format` pernah mendeteksi delimiter penutup yang
  hilang pada susunan `Column`/`Expanded`; delimiter diperbaiki dan formatter
  kemudian selesai. Ini kesalahan edit manual sementara, bukan bukti bug
  keluaran AI.
- Filtering tetap berada di use case domain `SearchNotes`; query dan hasil
  tampilan tetap dikelola `NotesPage`. Repository, database, schema,
  sinkronisasi, dan konflik tidak diubah.

</details>

<details>
<summary>Refactoring Challenge</summary>

### Refactoring Challenge

`NotesPage.build` diringkas dengan mendelegasikan penyusunan UI dan callback
ke helper `_buildAppBar`, `_buildSyncAction`, `_syncNotes`,
`_buildNotesBody`, `_buildNotesData`, `_buildNotesList`, `_buildNoteTile`,
`_editNote`, `_deleteNote`, `_buildAddNoteButton`, dan `_addNote`. Helper
tersebut berada di bawah 40 baris dan mempertahankan provider serta callback
CRUD yang ada. Filtering tetap berada di use case; repository/data tidak
direfactor karena tidak diperlukan.

</details>

<details>
<summary>Refleksi</summary>

## Refleksi Praktikum
1. **Halusinasi AI apa yang ditemukan dan bagaimana membuktikannya?**<br>
    Belum ditemukan bug atau halusinasi AI yang terbukti. Persyaratan bukti ini belum terpenuhi; tidak ada temuan yang dibuat-buat.<br>
2. **Prompt mana yang paling membantu dan apa yang diubah?**<br>
    Prompt yang paling membantu adalah prompt dengan formula lima slot karena prompt tersebut memberikan instruksi yang lebih terstruktur kepada AI. Saya memberikan peran, konteks project, tugas yang harus dikerjakan, batasan implementasi, serta format keluaran yang diharapkan. Dengan demikian, hasil yang diberikan AI lebih terarah dan sesuai dengan struktur project yang sudah ada.<br>
3. **Refactor apa yang dilakukan terhadap kode AI?** <br>
    `NotesPage` dipecah menjadi helper presentasi/callback, sedangkan filter judul ditempatkan pada use case domain `SearchNotes`; rincian ada pada bagian Refactoring Challenge.<br>
4. **Keputusan Accept/Reject mana yang paling sulit dan mengapa?** <br>
    Keputusan yang paling sulit adalah menolak saran untuk memindahkan query pencarian ke NotesNotifier. Saya perlu mempertimbangkan kembali tanggung jawab masing-masing bagian aplikasi. Setelah memeriksa implementasi, query hanya digunakan untuk mengatur tampilan pencarian sehingga lebih sesuai dikelola oleh NotesPage, sedangkan NotesNotifier tetap bertanggung jawab terhadap data dan operasi Notes.
</details>
