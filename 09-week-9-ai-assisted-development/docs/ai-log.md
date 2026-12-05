# AI Log — Week 9

> Status: Hasil terbaru pada audit 5 Desember 2026 untuk project Week 8 adalah
> `flutter analyze` exit 0 (`No issues found!`) dan `flutter test` exit 0
> (35 lulus, 0 gagal). Pengujian manual Search Notes/CRUD pada Redmi
> Note 14 dilakukan pada sesi terdahulu, bukan pada 5 Desember. Screenshot asli
> tersedia di `screenshots/`. Belum ditemukan bug produk/halusinasi AI yang
> terbukti; pemeriksaan navigasi/sinkronisasi bukan bagian pengujian manual ini.

## 1. Identitas dan tujuan praktikum

- Nama / NIM / kelas: **BELUM DIKERJAKAN**
- Mata kuliah / modul: Week 9 — AI-Assisted Development / Vibe Coding,
  Politeknik Negeri Malang.
- Praktikum: 1 — Prompt dan Context Engineering.
- Tujuan: memahami project yang benar-benar digunakan, memilih konteks kode
  yang relevan tanpa membagikan secret atau seluruh repository, dan menyusun
  prompt spesifik yang dapat diverifikasi.
- Modul resmi: [Week 9 — AI-Assisted Development / Vibe Coding](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html).

## 2. Hasil pemeriksaan konteks project

- Project sumber: [`08-week-8-mid-project-review`](../../08-week-8-mid-project-review/).
- Project baru atau salinan Week 8: tidak dibuat.
- Saat pemeriksaan sebelum implementasi, fitur Search Notes belum ada pada
  kode Notes. Pada tahap ini fitur awal ditambahkan; test belum dijalankan.
- Halaman: `NotesPage` pada
  `lib/features/notes/presentation/pages/notes_page.dart`. Halaman membaca
  `notesProvider`, menangani loading/error/data, dan merender empty list
  dengan teks `Belum ada catatan`. Form dialog memiliki `TextFormField` dan
  `TextField`; keduanya untuk input/edit catatan, bukan pencarian.
- Entity: `Note` pada `lib/features/notes/domain/entities/note.dart`,
  memiliki `id`, `title`, `body`, `updatedAt`, dan `dirty`.
- Model data: `NoteModel extends Note` pada
  `lib/features/notes/data/models/note_model.dart`; pemetaan dilakukan dengan
  `toMap`, `fromMap`, dan `toEntity`.
- Kontrak repository: `NoteRepository` pada
  `lib/features/notes/domain/repositories/note_repository.dart`. Kontrak
  mencakup `fetchNotes`, `addNote`, `updateNote`, `deleteNote`, `countDirty`,
  dan `markAllSynced`; belum ada method pencarian.
- Implementasi: `NoteRepositoryImpl` pada
  `lib/features/notes/data/repositories/note_repository_impl.dart`. `fetchNotes`
  mengambil semua baris tabel `notes` dan mengurutkannya berdasarkan
  `updated_at DESC`; implementasi ini yang mengakses SQLite.
- State/wiring: `notesProvider` dan `NotesNotifier` pada
  `lib/features/notes/presentation/providers/notes_providers.dart`.
  `NotesNotifier.build` memanggil `GetNotes`; operasi CRUD dan dirty count
  menggunakan kontrak repository secara langsung dari notifier.
- Use case Notes yang ditemukan:
  - `GetNotes` (`domain/usecases/get_notes.dart`) — relevan sebagai jalur
    pemuatan daftar.
  - `SyncNotes` (`domain/usecases/sync_notes.dart`) — sinkronisasi dirty
    Notes, bukan pencarian.
  - `resolveConflict` (`domain/usecases/resolve_conflict.dart`) — fungsi
    pemilihan berdasarkan `updatedAt`, bukan pencarian judul.
- Alur data yang relevan: `NotesPage` → `notesProvider` / `NotesNotifier` →
  `GetNotes` → `NoteRepository` → `NoteRepositoryImpl` → SQLite melalui
  `openNotesDb`. Untuk pencarian lokal dari daftar yang telah dimuat, widget
  tidak perlu mengakses database.
- Struktur feature Notes:

  ```text
  lib/features/notes/
  ├── data/
  │   ├── models/note_model.dart
  │   └── repositories/note_repository_impl.dart
  ├── domain/
  │   ├── entities/note.dart
  │   ├── repositories/note_repository.dart
  │   └── usecases/
  │       ├── get_notes.dart
  │       ├── resolve_conflict.dart
  │       └── sync_notes.dart
  └── presentation/
      ├── pages/notes_page.dart
      └── providers/notes_providers.dart
  ```

### Test yang tersedia

- `test/note_test.dart`: menguji `NoteModel`, `GetNotes`, pemuatan melalui
  provider, mutasi notifier, dan kegagalan repository.
- `test/notes_page_test.dart`: widget test validasi judul serta kegagalan
  tambah, ubah, dan hapus catatan.
- `test/sync_test.dart`: menguji `SyncNotes` dan `resolveConflict`; tidak
  langsung menguji pencarian.
- `test/support/fake_note_repository.dart`: fake repository yang dipakai
  test Notes.
- Belum ada test pencarian. Test baru yang diusulkan belum dibuat dan belum
  dijalankan.

### Dependency yang relevan

Versi constraint berasal dari `pubspec.yaml`; versi terkunci berasal dari
`pubspec.lock`. `environment.sdk: ^3.13.2` adalah constraint Dart SDK, bukan
versi Flutter SDK. Lockfile mencatat batas SDK Dart `>=3.13.2 <4.0.0` dan
Flutter `>=3.44.0`.

| Dependency | Constraint di `pubspec.yaml` | Versi di `pubspec.lock` | Relevansi |
|---|---:|---:|---|
| Flutter SDK / `flutter_test` | SDK | SDK (`0.0.0` dalam lockfile) | UI dan test |
| `flutter_riverpod` | `^3.4.3` | `3.4.3` | State dan dependency wiring |
| `sqflite` | `^2.4.4+2` | `2.4.5` | Penyimpanan lokal yang dipakai repository |
| `sqflite_common_ffi` | `^2.4.4` | `2.4.4` | Dukungan SQLite FFI |
| `path` | `^1.9.1` | `1.9.1` | Path database pada pembuka DB |

`dio` (constraint `^5.11.1`, lock `5.11.1`) dipakai pada project untuk Posts,
bukan jalur pencarian Notes; sengaja tidak dimasukkan sebagai kebutuhan fitur.
Tidak ada dependency yang ditambahkan.

### Penerapan arsitektur yang benar-benar teramati

Notes memakai pengelompokan feature-first dengan `presentation`, `domain`, dan
`data`. Entity dan kontrak repository berada di domain; model serta
implementasi SQLite berada di data. Ada use case untuk memuat daftar dan
sinkronisasi. Pemisahan ini tidak sepenuhnya ketat: notifier memanggil
repository langsung untuk CRUD dan dirty count, dan provider presentasi
melakukan wiring ke implementasi data. Prompt perlu menyebut kondisi ini
secara akurat dan tidak mengklaim bahwa seluruh operasi sudah memakai use case.

## 3. Formula prompt 5 slot

| Slot | Isi |
|---|---|
| **Role / Peran** | Bertindak sebagai Senior Flutter Developer yang memahami Flutter, Riverpod, repository pattern, dan Clean Architecture. |
| **Context / Konteks** | Project Week 8 memakai feature-first pada Notes, `Note`/`NoteModel`, Riverpod `AsyncNotifierProvider<NotesNotifier, List<Note>>`, `NoteRepository`, `NoteRepositoryImpl` berbasis SQLite, dan use case `GetNotes`. Saat ini belum ada search; pemuatan daftar melalui `GetNotes`, sedangkan notifier menggunakan repository langsung untuk CRUD. |
| **Task / Tugas** | Rancang dan tambahkan pencarian lokal berdasarkan judul Notes serta empty state untuk hasil pencarian yang kosong. Pencarian tidak mengganti atau menghapus daftar sumber dan perilaku CRUD. |
| **Constraints / Batasan** | Jangan mengakses SQLite/database dari widget; ikuti struktur dan pola yang benar-benar ada; pertahankan tambah/ubah/hapus/sinkronisasi dan loading/error; jangan tambah dependency atau mengubah skema/database tanpa alasan teknis yang kuat; uji pencarian judul cocok/tidak cocok dan query kosong. |
| **Output format / Format keluaran** | Sebutkan file yang akan diubah beserta alasan, tampilkan implementasi yang diusulkan, test case, dan perintah/verifikasi yang diperlukan. Tandai asumsi dan API yang harus diperiksa; jangan mengklaim test telah dijalankan. |

## 4. Perbandingan prompt buruk dan prompt baik

**Prompt buruk**

> Buatkan fitur search Notes.

Alasannya buruk: tidak menerangkan project/layer yang tersedia, perilaku
pencarian dan empty state, batasan database/CRUD, test yang diperlukan, maupun
format jawaban. AI bisa mengarang method atau meletakkan logika di widget.

**Prompt baik**

> **Peran:** Senior Flutter Developer.<br>
> **Konteks:** Pada project Week 8, Notes memakai `NotesPage`,
> `NotesNotifier` (`AsyncNotifierProvider<NotesNotifier, List<Note>>`),
> entity `Note`, kontrak `NoteRepository`, `NoteRepositoryImpl` berbasis SQLite, dan use case
> `GetNotes`. `GetNotes` memuat seluruh daftar; belum ada search atau method
> search di repository.<br>
> **Tugas:** Tambahkan pencarian lokal Notes berdasarkan judul dan empty state
> ketika query tidak menemukan catatan. Perlakukan pencarian tanpa membedakan
> huruf besar/kecil; query kosong atau spasi menampilkan semua catatan.
> Tampilkan empty state daftar awal yang sudah ada jika database kosong, dan
> empty state pencarian yang berbeda jika daftar ada tetapi tidak ada hasil.<br>
> **Batasan:** Jangan mengakses SQLite dari widget, jangan merusak CRUD/error/
> loading/sinkronisasi, ikuti arsitektur yang ada, jangan menambah dependency,
> dan jangan mengubah skema database. Tempatkan filtering di fungsi/use case
> domain yang murni dan biarkan UI hanya mengelola query serta menampilkan
> state.<br>
> **Format keluaran:** Mulai dengan daftar file yang akan diubah dan alasan.
> Lalu berikan kode, test unit untuk query kosong/cocok/tidak cocok (termasuk
> pencocokan case-insensitive), widget test untuk empty state pencarian, serta
> perintah verifikasi. Jangan mengklaim test sudah dijalankan; tandai API atau
> asumsi yang perlu diverifikasi.

## 5. Konteks kode yang dipilih untuk diberikan kepada AI

Konteks ini dipilih untuk menjelaskan kontrak dan jalur data tanpa menempel
seluruh project.

### Struktur Notes

```text
lib/features/notes/
├── data/models/note_model.dart
├── data/repositories/note_repository_impl.dart
├── domain/entities/note.dart
├── domain/repositories/note_repository.dart
├── domain/usecases/get_notes.dart
├── domain/usecases/sync_notes.dart
├── domain/usecases/resolve_conflict.dart
└── presentation/
    ├── pages/notes_page.dart
    └── providers/notes_providers.dart
```

### Kontrak repository

```dart
abstract interface class NoteRepository {
  Future<({List<Note> notes, Failure? failure})> fetchNotes();
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  });
  Future<({Note? note, Failure? failure})> updateNote(Note note);
  Future<Failure?> deleteNote(int id);
  Future<({int count, Failure? failure})> countDirty();
  Future<Failure?> markAllSynced();
}
```

Tidak ada method pencarian pada kontrak saat ini.

### Use case yang relevan

```dart
class GetNotes {
  const GetNotes(this._repository);
  final NoteRepository _repository;

  Future<({List<Note> notes, Failure? failure})> call() {
    return _repository.fetchNotes();
  }
}
```

`SyncNotes` dan `resolveConflict` juga ada, tetapi tidak relevan untuk filter
judul. Search yang diminta adalah pencarian lokal atas daftar yang sudah
dimuat, bukan pencarian server.

### Provider dan state

```dart
final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepositoryImpl(openDb: openNotesDb),
);
final getNotesProvider = Provider<GetNotes>(
  (ref) => GetNotes(ref.watch(noteRepositoryProvider)),
);
final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final result = await ref.watch(getNotesProvider).call();
    if (result.failure case final failure?) throw failure;
    return result.notes;
  }
  // Notifier juga memiliki add, updateNote, dan remove.
}
```

Kutipan dipersingkat; definisi provider lengkap berada di
`lib/features/notes/presentation/providers/notes_providers.dart`.

### Entity dan model

```dart
class Note {
  const Note({
    this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
    this.dirty = false,
  });

  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;
}
```

`NoteModel extends Note` dan menerjemahkan row SQLite melalui `fromMap`,
`toMap`, serta `toEntity`. Tidak ada API search pada entity atau model.

### Implementasi fetch yang terkait dengan alur

`NoteRepositoryImpl.fetchNotes()` membuka database melalui `_openDb()`,
menjalankan `db.query('notes', orderBy: 'updated_at DESC')`, memetakan baris
menjadi `NoteModel`, lalu mengembalikan entity `Note`. Database tetap menjadi
tanggung jawab repository/data, bukan widget.

### Versi dependency

- Dart SDK constraint project: `^3.13.2`; batas SDK yang tercatat dalam
  lockfile adalah Dart `>=3.13.2 <4.0.0` dan Flutter `>=3.44.0`.
- `flutter_riverpod`: constraint `^3.4.3`, lock `3.4.3`.
- `sqflite`: constraint `^2.4.4+2`, lock `2.4.5`.
- `sqflite_common_ffi`: constraint `^2.4.4`, lock `2.4.4`.
- `path`: constraint `^1.9.1`, lock `1.9.1`.
- `flutter_test`: Flutter SDK dependency.

Rujukan versi: `08-week-8-mid-project-review/pubspec.yaml` dan
`08-week-8-mid-project-review/pubspec.lock`. Tidak menyertakan token, API key,
password, atau secret.

### Test yang dipilih sebagai konteks

- `test/note_test.dart`: pola unit/provider test dan fake repository; saat ini
  mencakup `GetNotes`, pemuatan provider, CRUD notifier, serta failure.
- `test/notes_page_test.dart`: pola widget test Notes dan pengujian validasi/
  failure CRUD.
- `test/support/fake_note_repository.dart`: fake untuk mengisolasi database
  pada test.

Belum ada test search di file-file tersebut. Kasus yang diminta untuk fitur
baru adalah query kosong/spasi, judul yang cocok (case-insensitive), query yang
tidak cocok, dan empty state pencarian pada widget. Test tersebut **BELUM
DIBUAT**.

## 6. Alasan pemilihan konteks

- Kontrak repository, `GetNotes`, dan provider menjelaskan cara daftar Notes
  saat ini dimuat serta batas tanggung jawab antara UI, domain, dan data.
- Entity/model menunjukkan bahwa judul pencarian adalah `Note.title`; tidak
  perlu menebak field atau membuat model baru.
- Potongan repository menerangkan bahwa Notes tersimpan lokal di SQLite,
  tetapi pencarian yang direncanakan cukup menyaring daftar yang sudah dimuat.
- Test existing memberi pola untuk fake repository dan widget test CRUD,
  sehingga saran AI dapat diuji dengan pola project yang tersedia.
- Versi dependency mencegah AI mengarang API Riverpod atau SQLite yang tidak
  cocok dengan versi project.
- File lain (Posts, settings, seluruh platform folders, generated/build
  output, dan seluruh repository) tidak diperlukan untuk prompt fitur ini.

## 7. Prompt final yang siap digunakan pada tahap generate

```text
Peran:
Bertindak sebagai Senior Flutter Developer yang berpengalaman dengan Flutter,
Riverpod, repository pattern, dan Clean Architecture.

Konteks:
Project yang digunakan adalah 08-week-8-mid-project-review; jangan membuat
project baru. Struktur Notes saat ini:

lib/features/notes/
  data/models/note_model.dart
  data/repositories/note_repository_impl.dart
  domain/entities/note.dart
  domain/repositories/note_repository.dart
  domain/usecases/get_notes.dart
  domain/usecases/sync_notes.dart
  domain/usecases/resolve_conflict.dart
  presentation/pages/notes_page.dart
  presentation/providers/notes_providers.dart

Entity Note memiliki id, title, body, updatedAt, dan dirty. NoteModel
extends Note dan menangani toMap/fromMap/toEntity. NoteRepository saat ini
menyediakan fetchNotes, addNote, updateNote, deleteNote, countDirty, dan
markAllSynced; belum ada API search. NoteRepositoryImpl.fetchNotes membaca
semua row notes dan mengurutkan berdasarkan updated_at DESC.

State dikelola notesProvider dengan AsyncNotifierProvider<NotesNotifier,
List<Note>>. NotesNotifier.build memanggil use case GetNotes, yang memanggil
NoteRepository.fetchNotes. Notifier juga memanggil repository langsung untuk
CRUD. NotesPage merender loading, error, daftar, dan teks "Belum ada catatan"
jika daftar kosong. Widget tidak boleh mengakses database. SQLite hanya
diakses melalui layer data/repository. SearchNotes belum ada.

Dependency yang relevan: flutter_riverpod constraint ^3.4.3 (lock 3.4.3);
sqflite constraint ^2.4.4+2 (lock 2.4.5); sqflite_common_ffi constraint
^2.4.4 (lock 2.4.4); flutter_test berasal dari Flutter SDK. Jangan
mengasumsikan method atau API lain tanpa memeriksa source/package version.

Test yang tersedia:
- test/note_test.dart menguji NoteModel, GetNotes, provider, CRUD notifier,
  dan failure menggunakan FakeNoteRepository.
- test/notes_page_test.dart menguji validasi form dan error CRUD di NotesPage.
- Fake berada di test/support/fake_note_repository.dart.
Belum ada test pencarian.

Tugas:
Rancang dan implementasikan pencarian lokal berdasarkan Note.title dan
empty state hasil pencarian. Pencarian tidak case-sensitive. Query kosong
atau hanya spasi menampilkan semua Notes. Jika daftar benar-benar kosong,
pertahankan empty state awal "Belum ada catatan". Jika daftar memiliki data
tetapi query tidak cocok, tampilkan empty state pencarian yang berbeda.
Letakkan logika filtering di fungsi/use case domain yang murni; UI mengelola
query dan merender state. Filter daftar yang sudah dimuat; jangan menambah
query SQL atau mengubah database kecuali dapat menunjukkan kebutuhan teknis
yang jelas.

Batasan:
- Jangan merusak tambah, ubah, hapus, loading, error, dan sinkronisasi Notes.
- Jangan mengakses SQLite/database langsung dari widget.
- Ikuti struktur dan pola yang benar-benar ada di project; jangan mengklaim
  bahwa semua operasi saat ini sudah melewati use case.
- Jangan menambah dependency atau mengubah skema database.
- Jangan mengubah file di luar project Week 8 dan jangan mengubah project
  Week 8 selain file yang memang diperlukan untuk fitur ini.
- Jangan mengarang API, hasil flutter analyze, hasil test, atau hasil runtime.

Format output:
1. Sebutkan file yang akan diubah/dibuat dan alasan sebelum memberikan kode.
2. Berikan perubahan kode yang lengkap, type-safe, dan sesuai pola project.
3. Sertakan unit test untuk query kosong/spasi, pencocokan judul
   case-insensitive, dan query tanpa hasil.
4. Sertakan widget test untuk empty state hasil pencarian serta regresi CRUD
   yang relevan.
5. Berikan perintah verifikasi terarah (flutter analyze dan test yang relevan)
   tanpa mengklaim perintah sudah dijalankan.
6. Tandai asumsi dan API yang perlu diverifikasi sebelum kode diterima.
```

Prompt di atas digunakan sebagai instruksi utama untuk tahap generate tanpa
mengubah isi blok prompt. Implementasi mengikuti prompt tersebut dan instruksi
tahap generate; output awal sebelum penyesuaian manual dicatat pada bagian 9.

## 8. Hal yang masih perlu diverifikasi

- Analyzer dan unit/widget tests telah dijalankan; hasil aktual dicatat pada
  bagian 19.
- Pengujian manual pada Android serta tampilan/navigation manual masih
  menunggu perangkat atau emulator Android.
- Uji input pada judul berbahasa/karakter yang lebih beragam dan tinjau UX
  melalui perangkat sebelum menyimpulkan kesiapan rilis.

## 9. Ringkasan output awal Copilot (bukan verbatim)

### Draf awal sebelum penyesuaian manual

Poin berikut merangkum respons awal yang tercatat. Kode awal atau respons
lengkap verbatim tidak tersedia pada transkrip yang diperiksa; poin-poin ini
bukan kutipan utuh Copilot:

- Tambahkan `SearchNotes` sebagai logika domain murni yang menerima daftar
  `Note` dan query, memangkas spasi query, lalu mencocokkan `title` tanpa
  membedakan huruf besar/kecil.
- Ubah `NotesPage` menjadi stateful consumer agar query pencarian dapat
  disimpan di UI, lalu filter daftar hasil `notesProvider`; jangan mengubah
  repository maupun mengakses SQLite dari widget.
- Pertahankan teks `Belum ada catatan` untuk database kosong dan tampilkan
  pesan pencarian berbeda jika daftar berisi data namun tidak ada judul cocok.
- Tambahkan unit test untuk query kosong, kecocokan tanpa membedakan kapital,
  kecocokan pada judul (bukan isi), dan tidak ada hasil; tambahkan widget test
  untuk perbedaan empty state.

### Penyesuaian setelah membaca ulang kode

- Implementasi menggunakan `ConsumerStatefulWidget` dan query lokal pada page;
  tidak menambahkan state/provider global karena query hanya dipakai UI.
- Search field tetap berada di atas area hasil saat data berhasil dimuat,
  termasuk saat daftar kosong. Ini menjaga query/input tetap konsisten jika
  daftar berubah melalui CRUD; empty state dibedakan berdasarkan daftar sumber
  versus hasil filter.
- `TextEditingController` dimiliki state halaman dan di-dispose, agar teks
  query tetap sesuai dengan hasil filter ketika UI sementara masuk loading
  (misalnya saat sinkronisasi memuat ulang Notes).
- CRUD, sinkronisasi, repository, database, dan schema tidak diubah.
- Dua test widget baru ditambahkan ke file widget test yang sudah ada, test
  lama tetap dipertahankan. Test use case ditempatkan pada file test baru.
- Test terarah dan seluruh suite kemudian dijalankan; hasilnya dicatat pada
  bagian 19.

## 10. File yang dibuat atau diubah

- `09-week-9-ai-assisted-development/docs/ai-log.md` — diperbarui untuk
  mencatat prompt yang digunakan, draf awal AI, implementasi, dan pekerjaan
  verifikasi yang belum dilakukan.
- `08-week-8-mid-project-review/lib/features/notes/domain/usecases/search_notes.dart`
  — dibuat untuk filter judul murni.
- `08-week-8-mid-project-review/lib/features/notes/presentation/pages/notes_page.dart`
  — diubah untuk search field, filtering, serta empty states.
- `08-week-8-mid-project-review/test/search_notes_test.dart` — dibuat untuk
  query kosong/spasi, case-insensitive, pencarian judul saja, dan tanpa hasil.
- `08-week-8-mid-project-review/test/notes_page_test.dart` — ditambah test
  empty state awal dan empty state pencarian; test lama tidak dihapus atau
  diganti.
- Manifest, lockfile, database, schema, dan konfigurasi aplikasi tidak diubah.
- README Week 9 tidak diperbarui karena kerangka yang ada sudah mencakup
  gambaran project; detail implementasi dicatat di AI log.

## 11. Temuan bug atau halusinasi AI

Belum ditemukan bug atau halusinasi AI pada implementasi Search Notes yang
dibuktikan dengan test/grep; kriteria bukti bug dari modul **BELUM TERPENUHI**.
Test dan analyzer yang berjalan lulus, tetapi bukan bukti bahwa semua input
atau perilaku runtime bebas bug. Pengujian manual dan input yang lebih beragam
masih diperlukan.

## 12. Bukti debugging dan perbaikan

Saat merapikan widget `Column`/`Expanded` pada tahap implementasi, `dart format`
mendeteksi delimiter penutup yang hilang pada perubahan sementara. Delimiter
diperbaiki dan formatter kemudian selesai tanpa perubahan format tersisa.
Kesalahan sementara itu berasal dari edit manual saat penyusunan, bukan bug
yang dibuktikan pada output Prompt 3; karena itu tidak diklaim sebagai bukti
halusinasi AI. Sesi debugging berbasis reproduksi/test merah **BELUM
DIKERJAKAN**.

## 13. Keputusan menerima/menolak saran AI

| Saran AI | Keputusan | Alasan / bukti |
|---|---|---|
| Filter judul di use case domain murni | Terima | `SearchNotes` hanya bergantung pada entity `Note`; test unit lulus. |
| Menyimpan query di state lokal halaman | Terima + sesuaikan | Query hanya memengaruhi tampilan. `TextEditingController` pada state halaman menjaga teks ketika provider memuat ulang. |
| Empty state pencarian berbeda dari daftar kosong | Terima | Dua widget test memeriksa kedua kondisi dan lulus. |
| Tambah dependency atau query SQL baru | Tolak/tidak diperlukan | Filtering atas daftar yang sudah dimuat sudah memenuhi kebutuhan; manifest, repository, dan schema tidak diubah. |

## 14. Proses refactoring

Tidak ada refactoring terpisah pada tahap ini; implementasi baru mengikuti
pemisahan domain/UI yang direncanakan. Refactoring lanjutan **BELUM DIKERJAKAN**.

## 15. Hasil `flutter analyze`

Perintah: `Set-Location 08-week-8-mid-project-review; flutter analyze`

Hasil aktual: `No issues found! (ran in 58.7s)`.

## 16. Hasil `flutter test`

Test yang dijalankan:

- Terarah: `flutter test test/search_notes_test.dart test/notes_page_test.dart`
  — **12 lulus, 0 gagal**.
- Seluruh suite: `flutter test` — **34 lulus, 0 gagal** (`All tests passed!`).
- Test case baru mencakup query kosong/spasi, pencocokan case-insensitive,
  pencarian judul (bukan isi), query tanpa hasil, empty state daftar benar-benar
  kosong, dan empty state hasil pencarian.
- Test lama tetap ada dan ikut dijalankan pada test terarah/seluruh suite.

Tidak ada test yang sengaja dibiarkan gagal. Test no-match lulus dengan
memastikan hasil filter kosong dan UI menampilkan empty state pencarian.

## 17. Screenshot bukti

**BELUM DIKERJAKAN** — belum ada screenshot praktikum.

## 18. Refleksi akhir

**BELUM DIKERJAKAN** — isi setelah tahap generate, verifikasi, testing,
refactoring, dan explain selesai.

## 19. Hasil enam langkah verifikasi

### Langkah 1 — Read every line: selesai

- `search_notes.dart`: import entity `Note`; constructor const tanpa
  dependency; `call` membersihkan query dengan `trim().toLowerCase()`;
  query kosong mengembalikan seluruh daftar; selain itu `.where` mencocokkan
  `note.title` menggunakan `contains`, lalu membuat list hasil. Kode singkat
  dan tidak memodifikasi daftar. Catatan: query kosong mengembalikan referensi
  list input, yang aman pada pemakaian saat ini karena UI tidak mengubahnya.
- `notes_page.dart`: import Flutter Material dan Riverpod untuk widget; import
  lokal memasok failure, provider aplikasi, halaman navigasi, entity, use
  case, dan Notes providers. `ConsumerStatefulWidget` diperlukan untuk query
  lokal. `_searchController` dibuat di `initState` dan dibuang di `dispose`.
  `build` tetap mengawasi provider Notes, dirty count, offline, dan sync.
  Loading/error tetap dirender; pada state data, daftar difilter dan UI
  menampilkan empty state yang sesuai atau list hasil. Callback edit/hapus
  tetap memakai notifier yang lama. `TextField.onChanged` memperbarui query.
  Tidak ditemukan akses database atau bagian tak terpakai yang terkait fitur.
- `search_notes_test.dart`: membangun dua entity; empat test memeriksa query
  kosong/spasi, case-insensitive + trim, bahwa isi/body tidak ikut dicari, dan
  query tanpa kecocokan.
- `notes_page_test.dart`: dua test baru memeriksa empty state daftar kosong
  dan no-match; seluruh test lama tetap dipertahankan untuk validasi dan
  kegagalan CRUD.
- `dart format` dipakai untuk memeriksa sintaks/format; tidak menggantikan
  analyzer atau test.

### Langkah 2 — Imports dan arsitektur: selesai

- Domain Notes tidak mengimpor package Flutter, Dio, atau SQLite: pencarian
  hanya bergantung pada `domain/entities/note.dart`.
- `NotesPage` mengimpor Flutter/Riverpod untuk UI/state, tetapi tidak mengimpor
  atau memanggil database, `sqflite`, `openNotesDb`, query SQL, atau repository
  implementasi.
- Logika filter ditempatkan di use case domain murni; UI hanya menyimpan query,
  memanggil use case, dan menampilkan list/empty state.
- Pola konsisten dengan folder `features/notes/{domain,presentation}` dan
  `GetNotes` sebagai class use case yang sudah ada.
- Hasil pemeriksaan `rg` untuk import Flutter/Dio/SQLite di domain dan akses
  database di halaman Notes: tidak ada temuan.

### Langkah 3 — API dan dependency: selesai

- `ConsumerStatefulWidget` dan `ConsumerState` tersedia dan diekspor oleh
  `flutter_riverpod` versi terkunci `3.4.3`; definisinya diperiksa pada source
  package cache lokal (`lib/src/core/consumer.dart` dan
  `lib/flutter_riverpod.dart`). `ConsumerState` memang menyediakan `ref`.
- `ref.watch` sudah digunakan di providers Notes; `TextField`,
  `TextEditingController`, `initState`, `dispose`, serta API string `trim`,
  `toLowerCase`, `contains`, `where`, dan `toList` adalah API Flutter/Dart
  yang dipakai dalam implementasi.
- Versi terkunci yang relevan: Riverpod `3.4.3`, Flutter SDK constraint dari
  lockfile `>=3.44.0`, Dart `>=3.13.2 <4.0.0`, dan `flutter_test` dari SDK.
  Tidak ada API SQLite/Dio baru.
- Perintah Flutter menampilkan pemberitahuan bahwa beberapa package punya
  versi lebih baru yang tidak sesuai constraint; tidak dilakukan upgrade.
  `pubspec.yaml` dan `pubspec.lock` tidak berubah.

### Langkah 4 — `flutter analyze`: selesai

Dijalankan dari folder project Week 8. Hasil aktual: **tidak ada issue**
(`No issues found!`).

### Langkah 5 — Search tests dan seluruh suite: selesai

- Test terarah Search + Notes widgets: **12 lulus, 0 gagal**.
- Seluruh `flutter test`: **34 lulus, 0 gagal**.
- Bukti no-match adalah test yang lulus saat expect daftar hasil kosong;
  widget test memastikan teks empty state pencarian muncul. Empty state awal
  juga diuji terpisah.

### Langkah 6 — Manual testing Android: belum dapat dilakukan

`flutter devices` hanya mendeteksi Windows desktop, Chrome, dan Edge; tidak ada
Android device. `flutter emulators` melaporkan **No emulators available**.
Aplikasi tidak dijalankan dan tidak ada pengujian manual yang diklaim.

Setelah device/emulator Android siap:

1. Pastikan tampil di `flutter devices`.
2. Dari folder `08-week-8-mid-project-review`, jalankan
   `flutter run -d <device-id>`.
3. Uji query kosong, judul yang cocok dengan variasi kapital, dan query yang
   tidak cocok; pastikan empty state berbeda.
4. Periksa tampilan, navigasi, tambah/edit/hapus, serta sinkronisasi; catat
   hasil aktual dan screenshot sendiri.

### Bukti bug/halusinasi

Bug atau halusinasi AI dari implementasi Prompt 3 yang terbukti dengan test/grep:
**belum ditemukan**. Kriteria bukti minimal modul Week 9 masih belum terpenuhi;
test/analyzer lulus tidak boleh ditafsirkan sebagai bukti bahwa bug pasti ada
atau tidak ada. Kesalahan delimiter sementara saat edit manual tercatat di
bagian 12, namun bukan bukti bug pada output Prompt 3.

### Cakupan perubahan dan kesiapan

Perubahan terbatas pada use case, Notes page, dua file test Notes, dan AI log.
Database, schema, repository, dependency, README final, dan fitur lain tidak
diubah. Search Notes lolos analyzer serta unit/widget/full tests, tetapi belum
menjalani manual Android testing. Tunggu review pengguna dan device manual
testing sebelum menyatakan kesiapan penuh untuk tahap berikutnya.

## 20. Lanjutan setelah Prompt 4 — Debug, Refactor, dan AI Challenges

Pekerjaan ini melanjutkan hasil Prompt 1–4; implementasi Search Notes tidak
dibuat ulang. Branch aktif saat pemeriksaan adalah
`feature/09-week-9-ai-assisted-development`. README dibaca sebelum perubahan
dan masih berisi status lama bahwa implementasi/analyze/test belum dikerjakan,
berbeda dari AI log dan hasil Prompt 4. Atas pilihan pengguna, README tidak
diubah pada tahap ini; koreksi ditunda sampai finalisasi.

Catatan historis: pada tahap tersebut, `09-week-9-ai-assisted-development/lib/`
dibuat sebagai snapshot kode aplikasi, bukan project Flutter baru. Sebanyak 24
file disalin dari Week 8 `lib/`. Setelah refactor, file Notes page pada snapshot
diselaraskan; jumlah file, path relatif, dan SHA256 seluruh file dibandingkan
lagi: **24 cocok, 0 missing, 0 extra, 0 mismatch**. Snapshot tersebut kemudian
dihapus setelah persetujuan pemilik tugas; kondisi saat ini dicatat pada
bagian 27. Folder `test/` tidak dibuat di Week 9; semua test tetap di project
Week 8.

### Lab 3 — Debug and Refactor

- Skenario pemeriksaan: query kosong/spasi, judul yang cocok dengan kapital
  berbeda, dan query yang tidak cocok; test unit/widget yang tersedia
  dijalankan untuk mereproduksi perilaku.
- Hasil pemeriksaan: skenario tersebut bekerja pada test. Tidak ditemukan bug
  fungsional yang dapat direproduksi pada kode Prompt 3.
- Karena tidak ada bug valid, **red test untuk bug tidak dibuat** dan kode
  pencarian tidak diubah untuk berpura-pura memperbaiki bug. Test tambahan
  untuk pencocokan sukses yang ditemukan dalam AI Prompt Challenge adalah
  perbaikan cakupan test, bukan klaim bug produk.
- Isolasi: filtering tetap di `SearchNotes` pada domain; input/hasil UI di
  `NotesPage`; sumber Notes tetap melalui provider/repository yang sudah ada.
- Repository, database, schema, sinkronisasi, dan konflik tidak diubah.

### AI Prompt Challenge

Prompt yang digunakan:

```text
Review this Flutter search code as a senior dev. Context: feature-first (presentation -> domain <- data), Riverpod, SQLite + Dio. Focus: correctness, architecture, tests. Ignore style. Give 3 findings + blocker/suggestion level + reasons.
```

Output awal review:

Tiga temuan berikut dicatat sebagai ringkasan isi review. Transkrip reviewer
lengkap verbatim tidak tersedia pada dokumentasi yang diperiksa.

1. **Suggestion — positive widget coverage:** test memeriksa no-match dan
   empty-state, sedangkan pencocokan sukses/case-insensitive hanya dibuktikan
   pada use case. Tambahkan widget test untuk memastikan query dari field
   benar-benar menampilkan hasil yang cocok.
2. **Suggestion — query state location:** `_searchQuery` berada pada state
   `NotesPage`, bukan `NotesNotifier`; pertimbangkan memindahkannya ke
   notifier agar state terpusat.
3. **Suggestion — mutable-list alias:** query kosong mengembalikan objek list
   input secara langsung; caller yang memutasi hasil dapat ikut memutasi list
   sumber.

Keputusan dan bukti:

| Temuan review | Bukti/pemeriksaan | Keputusan |
|---|---|---|
| Belum ada widget test untuk hasil cocok/case-insensitive | Sebelum tambahan test, widget test punya empty state dan CRUD, sedangkan pencocokan case-insensitive hanya diuji di `search_notes_test.dart`. | **Terima dan perbaiki**: tambah widget test `CATATAN`, pastikan `Catatan tersimpan` terlihat dan `Belanja bulanan` tidak. `flutter test test/notes_page_test.dart` lulus **9/9**. |
| Query disimpan di `NotesPage` | `_searchQuery` hanya merepresentasikan isi field dan mengatur tampilan; aturan filtering ada di use case. | **Tolak sebagai pelanggaran arsitektur**: ini state presentasi sementara, sesuai instruksi prompt awal bahwa UI mengelola query. `NotesNotifier` tetap memegang state daftar dan mutasi Notes. |
| Hasil query kosong berpotensi alias dengan list sumber | `SearchNotes.call` mengembalikan `notes` untuk query kosong. Pemanggil saat ini hanya meneruskannya untuk dibaca oleh UI; tidak ada mutasi list di alur Notes. | **Tolak sebagai bug saat ini**; catat sebagai hardening opsional jika kelak ada caller yang memutasi hasil. Tidak ada bukti perilaku produk yang salah, sehingga tidak menambah copy atau perubahan yang tidak diperlukan. |

Review tidak mengidentifikasi blocker. Temuan positif yang diterima adalah
kesenjangan cakupan widget test, bukan bug pada perilaku filter.

### Keputusan per file

| File implementasi/test | Keputusan rubrik | Alasan teknis dan tindakan aktual |
|---|---|---|
| `lib/features/notes/domain/usecases/search_notes.dart` | **Terima** | Use case murni domain memfilter `Note.title`, memangkas query, dan menangani pencocokan tanpa membedakan kapital; unit test menutup query kosong, title-only, case-insensitive, dan no-match. |
| `lib/features/notes/presentation/pages/notes_page.dart` | **Terima + refactor** | Filtering tetap dipanggil dari `SearchNotes`; query/controller lokal mengelola interaksi UI. Komposisi halaman dan callback dipecah menjadi helper tanpa akses database langsung dari widget. |
| `test/search_notes_test.dart` | **Terima** | Unit test menerima perilaku pencarian yang diusulkan dan memverifikasi query kosong/spasi, case-insensitive, title-only, dan no-match. |
| `test/notes_page_test.dart` | **Terima** | Test AI untuk membedakan empty state dipertahankan. Temuan reviewer tentang belum adanya widget test hasil cocok diterima; test `CATATAN` ditulis manual sebagai tindak lanjut, bukan diklaim berasal dari output kode reviewer. Penambahan test bukan refactor kode dan bukan penolakan saran. |

Kategori mengikuti rubrik modul: `Terima`, `Terima + refactor`, atau
`Tolak + tulis manual`. Tidak ada file implementasi AI yang diputuskan
`Tolak + tulis manual`; dua penolakan pada tabel temuan adalah penolakan saran
reviewer, bukan penggantian seluruh file dengan implementasi manual.

README dan AI Log adalah artefak dokumentasi, bukan file implementasi AI,
sehingga tindakan `Defer` (README, lalu diperbarui pada tahap finalisasi) dan
`Append` (AI Log) tidak dimasukkan sebagai keputusan kode. Snapshot Week 9
`lib/` juga bukan keluaran implementasi AI; snapshot identik tersebut pernah
dicatat sebagai diterima, lalu dihapus setelah persetujuan pengguna (bagian 27).
Tabel saran AI di README tetap memakai `Accept`/`Reject` untuk keputusan atas
tiga temuan reviewer.

### Refactoring Challenge

`NotesPage.build` sebelumnya merakit AppBar, sync, AsyncValue, list, dan CRUD
dalam satu fungsi panjang. Ia kini mendelegasikan pekerjaan ke
`_buildAppBar`, `_buildSyncAction`, `_syncNotes`, `_buildNotesBody`,
`_buildNotesData`, `_buildNotesList`, `_buildNoteTile`, `_editNote`,
`_deleteNote`, `_buildAddNoteButton`, dan `_addNote`. Helper tersebut berada di
bawah 40 baris dan menjaga callback/provider yang sama. Filtering tetap berada
di use case; halaman tidak memiliki import atau akses SQLite. Tidak ada
refactor repository/data karena tidak diperlukan.

### Final verification setelah refactor

Perintah dan hasil aktual, dijalankan dari `08-week-8-mid-project-review/`:

- `flutter analyze` — **No issues found!** (49.3 detik setelah refactor;
  final run 15.5 detik).
- `flutter test test/search_notes_test.dart test/notes_page_test.dart
  test/sync_test.dart` — **18 lulus, 0 gagal**.
- `flutter test` — **35 lulus, 0 gagal** (`All tests passed!`).
- `dart format --set-exit-if-changed lib test` — setelah formatter merapikan
  satu baris pada `test/notes_page_test.dart`, dijalankan ulang dan
  **32 file tidak berubah**.
- `dart format --set-exit-if-changed .` — **tidak berhasil** pada dua
  percobaan karena `PathNotFoundException` saat menelusuri path transform yang
  tidak ada di `build/shared_preferences_android/.transforms/...`. Build
  output tidak dihapus/diubah untuk mengatasi masalah ini. Pemeriksaan
  `lib/` dan `test/` berhasil.
- `git diff --check` — tidak menemukan whitespace error.
- Flutter melaporkan package baru tersedia tetapi tidak cocok dengan
  constraint; tidak ada upgrade. `pubspec.yaml` dan `pubspec.lock` tetap
  tidak berubah.

### Android, screenshot, dan README

Pengujian Android **ditunda sampai pengguna mengabarkan Redmi Note 14 sudah
terhubung kembali**. Sesuai instruksi, pada lanjutan ini tidak dilakukan
pemeriksaan berkala terhadap `adb devices`/`flutter devices`, tidak menjalankan
aplikasi, dan tidak mengambil screenshot. Folder screenshot tetap tanpa bukti
praktikum asli. README final juga ditunda; status README yang lama sudah
ditandai di atas dan tidak ditimpa.

### Status bug dan penyelesaian

Bug/halusinasi pada kode Prompt 3 yang terbukti dengan red test atau grep:
**belum ditemukan**; persyaratan modul untuk bukti bug nyata masih belum
terpenuhi. Tidak ada red test palsu. Satu temuan AI yang valid dan ditindak
adalah kekurangan widget test untuk hasil pencarian sukses; test baru membuktikan
integrasi tersebut lulus.

Tahap Debug/Refactor dan challenge kode dapat ditinjau berdasarkan hasil
otomatis ini, tetapi Week 9 **belum dinyatakan selesai**. Manual Android,
screenshot asli, bukti bug/halusinasi yang valid (jika ditemukan), dan README
final masih menunggu.

## 21. Pengujian manual Android — Redmi Note 14

Pada 2 Desember 2026, pengguna mengonfirmasi Redmi Note 14 tersambung melalui
USB dan USB debugging aktif. Pengujian dilakukan dari project
`08-week-8-mid-project-review/`.

### Deteksi dan peluncuran

1. `flutter devices` menampilkan perangkat Android `24117RN76O` dengan device
   ID `jrfm89j7dqcqww5p`, selain Windows, Chrome, dan Edge.
2. Perintah awal `adb devices` gagal karena executable `adb` tidak ada di
   `PATH` (`CommandNotFoundException`). Tidak ada konfigurasi yang diubah.
   `android/local.properties` menunjukkan Android SDK di
   `C:\Users\HP\AppData\Local\Android\sdk`; menjalankan
   `platform-tools\adb.exe devices` melalui path tersebut menghasilkan:

   ```text
   List of devices attached
   jrfm89j7dqcqww5p    device
   ```

3. `flutter run -d jrfm89j7dqcqww5p` berhasil membangun APK debug,
   memasangnya, dan meluncurkan `lib/main.dart` di perangkat. Gradle
   menampilkan peringatan Java tentang restricted method; Flutter juga
   mencatat frame terlewati pada cold start (`Skipped 272 frames` dan
   `Skipped 90 frames`). Build/install tetap sukses dan tidak terlihat
   exception Dart yang menghentikan aplikasi. Performa cold start dapat
   diperiksa terpisah jika gejala tersebut berulang.
4. Flutter melakukan dependency resolution selama run; 24 package memiliki
   versi lebih baru yang tidak sesuai constraint. Tidak ada dependency yang
   ditambahkan atau di-upgrade.

### Hasil skenario manual

Semua pemeriksaan UI dilakukan pada app yang berjalan di Redmi; hierarki UI
Android digunakan untuk memastikan teks dan item benar-benar tampil.
Penelusuran dokumentasi Week 9 lokal tidak menemukan judul “Prompt Final
bagian H”; pengujian mengikuti permintaan eksplisit saat ini: query kosong,
hasil cocok/tidak cocok, serta CRUD Notes.

| Skenario | Hasil yang terlihat |
|---|---|
| Daftar awal tanpa data | `Belum ada catatan`; dirty count `0`. |
| Query kosong | Menampilkan semua catatan yang tersimpan; setelah data uji dihapus, daftar kembali ke empty state awal. |
| Query cocok dengan kapital berbeda | Judul `Week9 catatan test` tampil untuk query `WEEK9`. |
| Query tanpa kecocokan | `Tidak ada catatan yang cocok` tampil, bukan empty state daftar awal. |
| Create/read | Catatan uji ditambahkan melalui form dan tampil pada daftar. |
| Update | Catatan dibuka, judul diubah, lalu judul baru tampil setelah simpan. |
| Delete | Catatan uji dihapus; dirty count kembali `0` dan `Belum ada catatan` tampil. |

Catatan uji bersifat sementara dan sudah dihapus; database aplikasi kembali
ke daftar kosong yang sama seperti sebelum pengujian. Karena interaksi dikirim
melalui `adb shell input`, satu percobaan edit menyisakan karakter awal pada
judul akibat urutan key event hapus. Perubahan judul tetap tersimpan; catatan
tersebut kemudian dihapus. Ini merupakan keterbatasan input otomatis ADB,
bukan bug aplikasi. Tidak ada pengujian manual untuk navigasi Posts/Pengaturan
atau sinkronisasi pada sesi ini.

### Screenshot asli

Screenshot diambil dari frame perangkat menggunakan `adb shell screencap -p`
dan disalin menggunakan `adb pull`; bukan hasil rekayasa/mockup.

- [`week9-android-empty-list.png`](../screenshots/week9-android-empty-list.png) —
  empty state awal.
- [`week9-android-search-match.png`](../screenshots/week9-android-search-match.png) —
  query `WEEK9` menampilkan catatan yang cocok.
- [`week9-android-search-no-match.png`](../screenshots/week9-android-search-no-match.png) —
  query `tidakcocok` menampilkan empty state pencarian.
- [`week9-android-empty-after-crud.png`](../screenshots/week9-android-empty-after-crud.png) —
  daftar kembali kosong setelah catatan uji dihapus.

README diperbarui dengan status implementasi, hasil test otomatis, hasil
perangkat, dan tautan screenshot. Belum ditemukan bukti valid untuk bug produk
atau halusinasi AI; karena itu syarat bukti bug pada modul tetap belum
terpenuhi. Week 9 belum dinyatakan selesai sampai pekerjaan lanjutan yang
tersisa (termasuk pemeriksaan isu tersebut dan review pengguna) diselesaikan.

## 22. Pemeriksaan final terhadap modul resmi

Bagian ini melengkapi kronologi; status “belum dikerjakan” pada bagian 17–20
adalah catatan pada waktu tersebut dan diperbarui oleh bagian 21–22.

### Bukti bug/halusinasi dan review ulang

- Prompt 5-slot dan konteks aktual project tercatat pada bagian 3–7.
- Output awal generator dicatat di bagian 9 sebagai ringkasan usulan sebelum
  penyesuaian manual (bukan salinan lengkap kode mentah yang dihasilkan).
  Output reviewer dan keputusan tiga temuannya dicatat pada bagian 20.
- Diff Notes page menunjukkan `SearchNotes` dipindah ke domain; helper UI
  mempertahankan provider dan callback CRUD yang sebelumnya ada. Pemeriksaan
  kode sebelum/sesudah tidak menemukan API fiktif atau perubahan akses database.
- Pemeriksaan ulang:

  ```text
  rg -n "toLowerCase|contains\\(" lib/features/notes/domain/usecases/search_notes.dart
  7: final normalizedQuery = query.trim().toLowerCase();
  11: .where((note) => note.title.toLowerCase().contains(normalizedQuery))
  ```

  Pencarian `openNotesDb|openDatabase|sqflite|rawQuery|\\.query\\(` pada
  `search_notes.dart` dan `notes_page.dart` tidak menemukan match.
- Test use case yang tersedia memeriksa query kosong/spasi, case-insensitive,
  isi catatan bukan target, dan no-match. Widget test memeriksa empty state
  kedua jenis serta hasil pencarian sukses. Final `flutter test` pada bagian
  berikutnya lulus **35/35**.
- Hasil review: **tidak ditemukan bug fungsional atau halusinasi AI yang
  terbukti**. Temuan AI yang sudah dibuktikan ialah kekurangan widget test
  untuk pencarian sukses; test tersebut ditambahkan dan lulus. Ini memenuhi
  satu temuan review benar, tetapi **bukan** bukti bug implementasi Prompt 3.
  Persyaratan modul yang meminta bukti bug/halusinasi dari kode masih belum
  terpenuhi; tidak dibuat red test palsu.

### Audit screenshot dan README

Pemeriksaan folder `screenshots/` menemukan satu placeholder kosong dan empat
PNG. Ukuran byte serta konten yang benar-benar terlihat:

| File | Ukuran | Konten |
|---|---:|---|
| `.gitkeep` | 0 byte | Placeholder folder, bukan screenshot. |
| `week9-android-empty-list.png` | 75,444 byte | Redmi Note 14, query kosong, daftar Notes kosong. |
| `week9-android-search-match.png` | 87,165 byte | Redmi Note 14, query `WEEK9`, catatan `Week9 catatan test` tampil. |
| `week9-android-search-no-match.png` | 83,542 byte | Redmi Note 14, query `tidakcocok`, empty state pencarian. |
| `week9-android-empty-after-crud.png` | 72,264 byte | Redmi Note 14 setelah data uji dihapus, query kosong dan daftar kosong. |

Semua PNG adalah hasil `adb shell screencap -p` dari sesi perangkat yang
tercatat pada bagian 21; gambar diperiksa langsung. Tidak ada screenshot
query kosong **dengan catatan tersedia**. Skenario UI tersebut sempat terlihat
saat manual test, tetapi screenshot-nya tidak diambil. Karena instruksi
finalisasi melarang mengulang pengujian Android, bukti yang hilang tidak dibuat
atau disimulasikan; persyaratan screenshot skenario itu masih belum terpenuhi.

README kini mencantumkan stack/dependency, arsitektur, cara menjalankan,
prompt lima slot, hasil test, serta empat screenshot yang tersedia sebagai
Markdown image. README juga secara eksplisit menandai screenshot query kosong
dengan catatan sebagai **BELUM TERSEDIA** dan tidak menyatakan seluruh tugas
selesai.

### Final verification yang diminta

Semua perintah dijalankan berurutan dari
`08-week-8-mid-project-review/` pada 2 Desember 2026:

| Perintah | Hasil aktual |
|---|---|
| `flutter analyze` | Exit 0 — `No issues found!` (8.2 detik). Resolusi dependency melaporkan 24 package punya versi lebih baru yang tidak sesuai constraint; tidak ada upgrade yang diminta atau dilakukan. |
| `dart format --set-exit-if-changed .` | Exit 1 — gagal menelusuri direktori transform Android yang tidak tersedia di `build/shared_preferences_android/.transforms/.../bundleLibRuntimeToDirDebug_dex/...` (`PathNotFoundException`, OS error 3). Perintah ini **tidak dinyatakan lulus**; build output tidak dihapus. |
| `flutter test` | Exit 0 — **35 test lulus, 0 gagal** (`All tests passed!`). |

Pada finalisasi ini hanya README dan AI log yang diubah. Screenshot yang
dilaporkan di atas hanya diperiksa, bukan diambil ulang. `pubspec.yaml`,
`pubspec.lock`, dan `android/local.properties` tidak berubah. Perintah Flutter
melakukan dependency resolution tetapi tidak meng-upgrade package.

### Git dan status penyelesaian

Branch aktif: `feature/09-week-9-ai-assisted-development`.
`git diff --check` selesai tanpa temuan. `git status --short` akhir:

```text
 M 08-week-8-mid-project-review/lib/features/notes/presentation/pages/notes_page.dart
 M 08-week-8-mid-project-review/test/notes_page_test.dart
?? 08-week-8-mid-project-review/android/app/.gradle/
?? 08-week-8-mid-project-review/android/app/build/
?? 08-week-8-mid-project-review/android/build/
?? 08-week-8-mid-project-review/lib/features/notes/domain/usecases/search_notes.dart
?? 08-week-8-mid-project-review/test/search_notes_test.dart
?? 09-week-9-ai-assisted-development/
```

Tidak dilakukan `git add`, commit, push, merge, penghapusan, atau perubahan
branch. Semua file tak terlacak, termasuk output build Android, dipertahankan.

Persyaratan yang masih tertunda: bukti bug/halusinasi AI yang valid, screenshot
query kosong dengan catatan tersedia, keberhasilan formatter root, refleksi
akhir personal, serta pengujian navigasi/sinkronisasi yang tidak termasuk
manual test saat ini. Dengan demikian Week 9 **belum dinyatakan selesai**.

## 23. Melengkapi kekurangan finalisasi

Bagian ini memperbarui status audit pada bagian 22; entri lama dipertahankan
sebagai catatan kondisi saat audit tersebut dilakukan.

### Screenshot query kosong dengan catatan tersedia

- Redmi Note 14 terhubung sebagai device `jrfm89j7dqcqww5p`; sesi aplikasi
  Week 8 yang sudah berjalan digunakan, tanpa mengulang seluruh uji Android.
- Kondisi awal pada layar adalah daftar kosong. Catatan sementara dengan judul
  `Week9 screenshot demo` dan isi `manual` dibuat melalui UI aplikasi. Hierarki
  Android mengonfirmasi field dengan hint `Cari judul catatan` kosong dan kartu
  catatan tampil.
- Frame asli diambil dengan `adb shell screencap -p`, lalu disalin memakai
  `adb pull` ke
  `09-week-9-ai-assisted-development/screenshots/week9-android-search-empty-with-data.png`.
  Ukuran file yang tercatat: **90,406 byte**. Gambar diperiksa langsung dan
  menampilkan query kosong, catatan, serta UI aplikasi di perangkat.
- Setelah screenshot, hanya catatan sementara tersebut dihapus melalui UI.
  Hierarki Android mengonfirmasi dirty count `0` dan teks `Belum ada catatan`.
  Tidak ada file screenshot yang direkayasa; file screenshot asli dipertahankan.
- Audit sebelumnya menyatakan screenshot ini belum ada; kekurangan tersebut
  sekarang tertutup. Empat screenshot sebelumnya tidak diambil ulang.

### Pemeriksaan transkrip prompt dan output awal

Transkrip sesi lokal 2 Desember memuat instruksi untuk memakai prompt pada
bagian 7 dan respons awal assistant berupa ringkasan implementasi, file, serta
test. Prompt inti 5 slot dan konteks lengkap tetap terdokumentasi di bagian
3–7; riwayat yang diperiksa tidak memberi salinan kode awal lengkap secara
verbatim. Karena itu bagian 9 tetap ringkasan, bukan transkrip atau kode asli.
Tidak ada kode yang direkonstruksi. Jika diperlukan bukti keluaran awal
verbatim, pemilik tugas perlu mengambilnya manual dari riwayat Copilot.

### Draf refleksi README

README kini memiliki draf refleksi berdasarkan fakta yang tercatat: SearchNotes
memfilter di domain, query berada di UI, celah widget-test ditemukan saat review,
dan belum ada bug perilaku/halusinasi yang terbukti. Pendapat tentang prompt
paling membantu, kesulitan pribadi, dan pembelajaran personal diberi penanda
konfirmasi. Draf tersebut bukan kesaksian pengalaman personal final; pemilik
tugas perlu memeriksa dan mengubahnya.

### Penyebab `dart format --set-exit-if-changed .` gagal

Kegagalan root terjadi saat formatter menelusuri output Gradle di
`build/shared_preferences_android/.transforms/.../bundleLibRuntimeToDirDebug_dex/io/flutter/plugins/sharedpreferences/*`.
Lokasi itu berada di bawah `build/`, bukan source Dart; direktori transform
terkait berisi artefak `.dex`, sedangkan path literal berakhiran `\*` yang
dilaporkan tidak ada. Ini konsisten dengan formatter tersandung saat berjalan
melewati output generated/build, bukan masalah format pada source aplikasi.
Pemeriksaan terarah `dart format --set-exit-if-changed lib test` selesai dengan
exit 0: **32 file, 0 berubah**. Hasil itu tidak mengubah status perintah root:
root formatter tetap **gagal**. Tidak dijalankan `flutter clean`, dan tidak ada
folder build yang dihapus.

### Status bukti dan verifikasi setelah finalisasi

- Belum ada bug produk atau halusinasi AI yang dapat dibuktikan; tidak dibuat
  bug atau red test palsu. Syarat modul untuk bukti tersebut tetap belum
  terpenuhi.
- Sesi Android pada bagian ini hanya digunakan untuk membuat screenshot yang
  hilang dan menghapus catatan sementara. Skenario ini berhasil; analyzer dan
  test tidak dijalankan ulang pada tahap finalisasi ini. Hasil aktual terakhir
  yang tersedia saat finalisasi tersebut tercatat pada bagian 22: analyze
  bersih, seluruh test **35/35** lulus, dan formatter root gagal.
- README dan AI log dipertahankan beserta histori. Screenshot baru menjadi
  file tambahan di folder `screenshots/`. Tidak ada perubahan kode aplikasi
  Week 8 dalam langkah finalisasi ini.
- Hal yang masih perlu dilakukan: pemilik tugas mengonfirmasi refleksi personal;
  memenuhi bukti bug/halusinasi hanya bila temuan nyata ditemukan; dan
  menyelesaikan pendekatan formatter root tanpa menghapus output build jika
  diwajibkan oleh modul. Week 9 belum dinyatakan selesai.

## 24. Audit kesesuaian modul Week 9 — 3 Desember 2026

Audit membandingkan [modul resmi Week 9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html),
kode Notes, test, README, dan riwayat yang tersimpan di AI log. Modul dapat
diakses saat audit. Status hasil audit:

| Persyaratan modul | Status | Alasan dan bukti |
|---|---|---|
| Persiapan: gunakan project Minggu 5–8 yang ada, satu fitur kecil, dan struktur dokumentasi Week 9 | **SUDAH TERPENUHI** | Project Week 8 dipertahankan. Folder Week 9 mempunyai README, `docs/ai-log.md`, screenshots, dan snapshot 24 file `lib/`; tidak dibuat project Flutter baru atau folder test duplikat. Lihat README dan bagian 20. |
| Generate satu fitur kecil dengan AI | **SUDAH TERPENUHI** | Search Notes ada pada `08-week-8-mid-project-review/lib/features/notes/domain/usecases/search_notes.dart` dan diintegrasikan pada `presentation/pages/notes_page.dart`. Perubahan serta file terkait dicatat pada bagian 10 dan 20. |
| Prompt 5 slot dan konteks relevan | **SUDAH TERPENUHI** | Prompt, konteks feature-first/Riverpod/repository/SQLite, constraint, dan format output tersedia pada bagian 3–7. |
| Verifikasi kode, API, layer, dan test | **SUDAH TERPENUHI** | Hasil baca kode, pemeriksaan import/API, dan analyzer tercatat pada bagian 19–22. Pemeriksaan langsung saat audit mendapati filter hanya membaca `Note.title`; widget memakai `SearchNotes` atas daftar dari provider dan tidak mengakses database. |
| Bukti test yang relevan | **SUDAH TERPENUHI** | `search_notes_test.dart` mencakup query kosong/spasi, case-insensitive, pencarian title-only, dan no-match. `notes_page_test.dart` mencakup empty list, no-match, hasil cocok case-insensitive, serta test CRUD lama. Saat audit 3 Desember, hasil tercatat terakhir adalah test terarah 18/18 dan suite 35/35; tidak dijalankan ulang pada audit dokumentasi tersebut. |
| AI Prompt Challenge dan keputusan tiga saran | **SUDAH TERPENUHI** | Prompt reviewer, tiga sarannya, bukti pemeriksaan, serta Accept/Reject dicatat di bagian 20 dan diringkas di README. Widget-test coverage yang kurang memang terkonfirmasi sebelum test baru; query adalah state tampilan; dan pemanggil query kosong hanya membaca hasil. |
| Temukan bug produk atau halusinasi AI yang valid | **BELUM TERBUKTI** | Pembacaan ulang `SearchNotes`, `NotesPage`, provider, dan test tidak menunjukkan bug yang dapat direproduksi atau API fiktif. Temuan widget-test coverage adalah kekurangan verifikasi, bukan bug perilaku. Tidak dibuat bug atau red test palsu. Lihat bagian 11, 20, dan 22. |
| Debugging dengan test merah lalu hijau untuk memperbaiki bug | **BELUM DIKERJAKAN** | Tidak ada bug valid untuk direproduksi; karena itu tidak ada red test untuk perbaikan bug dan tidak ada siklus red-green yang boleh diklaim. Kesalahan delimiter sementara saat edit manual tercatat pada bagian 12, bukan bug AI. |
| Refactoring Challenge | **SUDAH TERPENUHI** | `NotesPage` dipecah menjadi helper presentasi/callback, filter ditempatkan pada use case domain, dan repository/data tidak direfactor tanpa kebutuhan. Detail dan verifikasi pasca-refactor ada pada bagian 20. |
| Prompt serta output awal AI | **BELUM LENGKAP** | Prompt final, konteks, dan ringkasan respons awal tersedia di bagian 3–9. Transkrip yang tersedia tidak berisi kode hasil awal lengkap secara verbatim; tidak ada rekonstruksi kode yang diklaim sebagai output asli. |
| Refleksi menjawab empat pertanyaan modul | **SUDAH DIJAWAB setelah audit 3 Desember** | README saat ini memuat jawaban untuk keempat pertanyaan. Status ini hanya menyatakan jawaban tersedia; tidak menilai atau mengesahkan pengalaman pribadi. |
| Manual test terkait Notes | **SUDAH TERPENUHI** | Query kosong/cocok/no-match serta CRUD diuji pada Redmi Note 14; screenshot asli tercatat pada bagian 21–23. |
| Manual test navigasi Posts/Pengaturan dan sinkronisasi | **BELUM DIKERJAKAN** | Belum termasuk skenario manual yang tercatat; tidak diklaim telah diuji. |
| Verifikasi akhir seluruh project termasuk formatter root | **BELUM LENGKAP** | Pada audit 3 Desember, hasil terakhir yang tercatat saat itu adalah `flutter analyze` bersih dan `flutter test` 35/35, tetapi `dart format --set-exit-if-changed .` gagal saat menelusuri output transform Android di `build/`. Format terarah `lib test` lulus untuk 32 file. Tidak ada perintah Flutter yang dijalankan ulang pada audit dokumentasi tersebut. |

### Pemeriksaan kode dan AI Prompt Challenge

Pemeriksaan sumber mengonfirmasi:

- `SearchNotes.call` melakukan `trim().toLowerCase()`, mengembalikan seluruh
  daftar untuk query kosong, dan mencocokkan `note.title` dengan
  `contains`; body tidak digunakan sebagai target.
- `NotesPage` menyimpan query dan controller pada state halaman, membuang
  controller saat dispose, serta membedakan daftar sumber kosong dari hasil
  filter kosong. Alur pemuatan, mutasi, navigasi, dan sinkronisasi tetap
  melalui provider/notifier yang telah ada.
- `notes_providers.dart` tidak diubah untuk search; repository, schema, dan
  database tidak disentuh. Tidak ditemukan import SQLite atau akses database
  langsung di widget search.
- Test use case menutup query kosong/spasi, pencocokan kapital berbeda,
  pencarian judul bukan body, dan no-match. Widget test memeriksa kedua empty
  state dan hasil cocok case-insensitive.

Keputusan reviewer AI sesuai bukti yang tercatat: (1) **Accept** penambahan
widget test karena sebelumnya hasil cocok/case-insensitive hanya diuji pada
use case, kemudian widget test 9/9 lulus; (2) **Reject** memindahkan query ke
notifier karena query adalah state presentasi sementara dan filtering tetap
berada pada use case; (3) **Reject** meng-copy list query kosong sebagai
perbaikan bug saat ini karena caller UI hanya membacanya, bukan memutasinya.
Poin ketiga tetap dapat menjadi hardening jika pola pemanggil berubah, tetapi
bukan bukti kesalahan perilaku sekarang.

### Status refleksi empat pertanyaan

Refleksi asli di README tidak dihapus atau ditulis ulang. Audit menambahkan
penanda untuk membuat hubungan dengan pertanyaan resmi dapat dikenali:

1. **Halusinasi AI dan bukti:** jawaban README menyatakan belum ada bug atau
   halusinasi AI yang terbukti; syarat bukti tersebut tetap belum terpenuhi.
2. **Prompt paling membantu dan perubahan:** README menyebut prompt lima slot
   sebagai yang paling membantu dan menjelaskan slot yang diberikan. Ini
   dicatat sebagai jawaban mahasiswa, bukan hasil validasi independen.
3. **Refactor terhadap kode AI:** README menyebut pemecahan `NotesPage` menjadi
   helper dan pemindahan filter ke use case domain.
4. **Keputusan Accept/Reject paling sulit:** README menyebut keputusan menolak
   pemindahan query ke `NotesNotifier` dan alasan teknisnya. Ini dicatat sebagai
   jawaban mahasiswa, bukan hasil validasi independen.

Audit ini hanya memeriksa dan memperbarui dokumentasi. Kode, test, dependency,
hasil analyzer/test, dan screenshot tidak diubah. Tidak dilakukan `flutter
run`, analyzer, test suite, pengujian Android, atau operasi Git yang mengubah
riwayat.

## 25. Mini Project audit dan verifikasi aktual — 3 Desember 2026

Bagian ini mencatat eksekusi baru pada 3 Desember 2026 dari folder
`08-week-8-mid-project-review/`; hasil tersebut bersifat historis. Hasil
terbaru yang dilaporkan untuk 5 Desember dicatat pada bagian 28. Prompt,
respons awal, konteks, dan riwayat AI tidak direkonstruksi.

### Prompt, konteks, dan output AI

- Prompt lima slot pada bagian 7 adalah prompt final yang dicatat sebagai
  instruksi generate; konteks aktual project dan potongan yang dipilih ada
  pada bagian 2 dan 5.
- Riwayat yang tersedia mencatat ringkasan respons awal Copilot di bagian 9,
  bukan kode mentah lengkap secara verbatim. Tidak ada salinan lengkap lain
  yang tersedia dalam dokumentasi yang diperiksa. Kekurangan ini tetap
  dinyatakan; isi kode tidak direka ulang.
- Saran reviewer yang benar-benar tercatat serta keputusan dan alasan teknis
  tetap tersedia pada bagian 20. Audit terbaru berikut menggunakan bukti kode
  dan test, bukan percakapan atau saran AI baru.

### Bukti kode dan test untuk keputusan AI

Pencarian kode saat audit:

```text
rg -n "normalizedQuery|return notes|where\\(\\(note\\)|contains\\(" lib/features/notes/domain/usecases/search_notes.dart
7: final normalizedQuery = query.trim().toLowerCase();
8: if (normalizedQuery.isEmpty) return notes;
10: return notes
11: .where((note) => note.title.toLowerCase().contains(normalizedQuery))
```

```text
rg -n "_searchQuery|_searchController|SearchNotes|items\\.isEmpty|filteredItems\\.isEmpty|onChanged" lib/features/notes/presentation/pages/notes_page.dart
22: String _searchQuery = '';
145: final filteredItems = const SearchNotes().call(items, _searchQuery);
150: child: items.isEmpty
152: : filteredItems.isEmpty
253: onChanged: (value) => setState(() => _searchQuery = value),
```

```text
rg -n "_searchQuery|SearchNotes|notesProvider|fetchNotes|add\\(|updateNote|remove\\(" lib/features/notes/presentation/providers/notes_providers.dart
24: final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
37: Future<void> add(String title, String body) async {
51: Future<void> updateNote(Note note) async {
70: Future<void> remove(int id) async {
```

Pencarian pada file provider tidak menemukan `_searchQuery`; provider mengelola
daftar dan mutasi. Pencarian `sqflite|openNotesDb|openDatabase|rawQuery|\\.query\\(`
pada `notes_page.dart` dan `search_notes.dart` menghasilkan **No matches found**.
Dengan demikian bukti mendukung query lokal di `NotesPage`, filter judul murni
di domain, serta tidak ada akses SQLite di widget/use case.

Test yang ditemukan:

- `test/search_notes_test.dart:12` — query kosong/spasi mengembalikan semua.
- `test/search_notes_test.dart:17` — judul case-insensitive.
- `test/search_notes_test.dart:21` — body bukan target pencarian.
- `test/search_notes_test.dart:31` — no-match mengembalikan list kosong.
- `test/notes_page_test.dart:12` — empty state daftar awal.
- `test/notes_page_test.dart:21` — empty state no-match.
- `test/notes_page_test.dart:38` — hasil widget search case-insensitive.

Keputusan reviewer yang tercatat:

1. **Accept widget test pencarian sukses.** Sebelum test tersebut, pencocokan
   sukses hanya diuji pada use case; test widget baru memastikan query dari
   field menampilkan catatan yang cocok. Ini perbaikan cakupan verifikasi,
   bukan bukti bug perilaku.
2. **Reject memindahkan query ke `NotesNotifier`.** `NotesPage` memiliki
   `_searchQuery` dan mengubahnya dari `TextField.onChanged`; provider tidak
   memiliki state query. Aturan filter tetap di `SearchNotes`.
3. **Reject copy list sumber untuk query kosong sebagai perbaikan wajib.**
   `SearchNotes` mengembalikan input untuk query kosong; call-site saat ini
   hanya menggunakannya untuk menentukan konten yang dirender, dan tidak ada
   bukti bahwa hasil tersebut dimutasi. Unit test memeriksa perilaku semua
   Notes tampil; test khusus immutability tidak tersedia. Kesimpulan ini
   terbatas pada call-site yang sekarang.

Tidak ditemukan bug produk, method/API fiktif, atau halusinasi AI yang dapat
direproduksi. Karena tidak ada bug valid, tidak ada siklus test merah–hijau
untuk perbaikan bug; tidak dibuat test gagal palsu. Test lama tetap
dipertahankan.

### Hasil `flutter analyze` — historis, 3 Desember 2026

Direktori kerja: `08-week-8-mid-project-review/`.
Perintah: `flutter analyze`.

Hasil aktual 3 Desember 2026: exit code **0**, `No issues found!` (66.8 detik).
Flutter melakukan resolusi dependency dan melaporkan 24 package memiliki versi
lebih baru yang tidak sesuai constraint. Tidak ada upgrade dependency dan
manifest/lockfile tidak diubah.

### Hasil `flutter test` — historis, 3 Desember 2026

Direktori kerja: `08-week-8-mid-project-review/`.
Perintah: `flutter test`.

Hasil aktual 3 Desember 2026: exit code **0**, **35 lulus, 0 gagal**; keluaran
berakhir dengan `All tests passed!` dan progres `+35`. Test terarah 18/18 yang
tercatat di bagian 20 merupakan run terdahulu dan tidak dijalankan pada audit
ini.

### Screenshot dan struktur untuk Mini Project

Semua lima PNG yang diwajibkan ada dan masing-masing memiliki Markdown image
reference relatif yang valid dari `README.md`:

| File | Ukuran aktual | Bukti |
|---|---:|---|
| `week9-android-empty-list.png` | 75,444 byte | Daftar kosong. |
| `week9-android-search-match.png` | 87,165 byte | Query cocok. |
| `week9-android-search-no-match.png` | 83,542 byte | Query tanpa hasil. |
| `week9-android-empty-after-crud.png` | 72,264 byte | Daftar setelah catatan uji dihapus. |
| `week9-android-search-empty-with-data.png` | 90,406 byte | Query kosong dengan catatan terlihat. |

Folder Week 9 berisi `README.md`, `docs/ai-log.md`, `screenshots/`, serta
snapshot `lib/` yang sebelumnya diverifikasi; test tetap di project Week 8.
Tidak ada screenshot yang dibuat atau diganti pada audit ini.

### Batas verifikasi audit ini

Pada audit 3 Desember, README diperbarui dengan hasil analyzer/test terbaru
saat itu, bukti kode untuk tabel Accept/Reject, dan audit folder/screenshot.
Pada audit tersebut, bagian
Refleksi README tidak diubah dan sidik SHA-256 konten accordion refleksi
sebelum/sesudah audit tersebut sama:
`14B95C8A5F465EC85DA1ED3E99EA1BC0BAA4C3E83C3797F40C0BCD18FF221074`.
Tidak dilakukan `flutter run`, pengujian Android, staging, commit, push,
merge, atau perubahan branch. Pemeriksaan `git diff --check` dilakukan setelah
edit dokumentasi.

## 26. Klarifikasi audit dan snapshot Week 9 — 5 Desember 2026

- Refleksi README yang sekarang berisi jawaban untuk keempat pertanyaan.
  Jawaban mahasiswa dipertahankan; status audit hanya mencatat kelengkapan
  jawaban dan tidak menilai keaslian/pengalaman pribadi.
- Output awal generator tersedia sebagai ringkasan, bukan transkrip atau kode
  verbatim. Tiga temuan AI Prompt Challenge juga dicatat sebagai ringkasan
  review; salinan respons reviewer lengkap tidak ditemukan dalam dokumentasi
  yang diperiksa.
- Keputusan per-file `Defer` (README) dan `Append` (AI log) menjelaskan
  perlakuan dokumentasi, bukan `Accept`/`Accept + refactor`/`Reject` atas kode.
  Maknanya dipertahankan. Tiga keputusan atas saran AI tetap sebagaimana
  tercatat di tabel reviewer.
- Tidak ada bug produk yang terbukti dan tidak ada siklus red-green yang dapat
  dibuktikan. Kesalahan delimiter sementara berasal dari edit manual; temuan
  widget test adalah kesenjangan cakupan, bukan bug perilaku.
- Modul resmi untuk Mini Project menyebut `docs/`, `README.md`, dan
  `screenshots/` sebagai isi yang dipush; `lib/` tidak disebut sebagai syarat.
  Pemeriksaan struktur menemukan snapshot Week 9 berisi 24 file Dart, semua
  SHA-256 identik dengan pasangan Week 8, tanpa file hilang atau berbeda.
  Snapshot itu bukan project mandiri dan tidak menambahkan bukti praktikum
  selain salinan kode. Rekomendasi audit: struktur minimum tanpa snapshot
  `lib/` sudah sesuai dengan daftar deliverable modul dan menghindari duplikasi.
  Pada audit sebelum persetujuan penghapusan, snapshot **belum dihapus atau
  dipindahkan**; perubahan struktur menunggu keputusan pemilik tugas.
- Catatan hasil `flutter analyze` dan `flutter test` bertanggal 3 Desember
  merupakan hasil yang tersedia pada saat audit tersebut. Hasil run terbaru
  yang dilaporkan pemilik tugas pada 5 Desember dicatat pada bagian 28;
  verifikasi yang dijalankan pada audit ini dicatat pada bagian 29.

## 27. Penghapusan snapshot `lib/` Week 9 — 5 Desember 2026

- Setelah persetujuan pemilik tugas, isi `09-week-9-ai-assisted-development/lib/`
  diperiksa kembali. Seluruh 24 file cocok dengan file Week 8 berdasarkan
  relative path dan SHA-256; tidak ditemukan file tambahan, file hilang,
  direktori khusus, atau perbedaan hash.
- Folder snapshot Week 9 dihapus. Penghapusan mencakup 24 file salinan saja;
  implementasi Search Notes di `08-week-8-mid-project-review/lib/` dan test di
  `08-week-8-mid-project-review/test/` tetap tersedia dan tidak diubah.
- Struktur deliverable Week 9 sekarang terdiri dari `README.md`, `docs/`,
  dan `screenshots/`, sesuai daftar modul. Screenshot tidak dihapus atau
  diganti.
- Pada langkah penghapusan snapshot ini, analyzer dan test tidak dijalankan.
  Hasil run yang sebelumnya dilaporkan pemilik tugas pada 5 Desember dicatat
  terpisah pada bagian 28; verifikasi audit ini ada pada bagian 29.

## 28. Hasil run yang dilaporkan pemilik tugas — 5 Desember 2026

Implementasi Search Notes dan test berada di project
`08-week-8-mid-project-review/`; karena itu kedua perintah dijalankan dari
direktori project tersebut. Hasil aktual berikut dilaporkan oleh pemilik tugas
sebelum verifikasi audit di bagian 29:

| Perintah | Exit code | Hasil |
|---|---:|---|
| `flutter analyze` | 0 | `No issues found!` (76.2 detik) |
| `flutter test` | 0 | **35 lulus, 0 gagal**; `00:13 +35: All tests passed!` |

Flutter menampilkan pemberitahuan bahwa 24 package memiliki versi lebih baru
yang tidak sesuai dengan batasan dependency saat ini. Tidak ada package yang
diperbarui; pemberitahuan tersebut bukan kegagalan analyzer atau test.

Hasil ini tidak mencakup pengujian Android manual baru. Hasil 3 Desember tetap
tercatat pada bagian 25 sebagai peristiwa historis.

## 29. Verifikasi akhir pada audit — 5 Desember 2026

Perintah dijalankan dari `08-week-8-mid-project-review/`, karena kode
Search Notes dan test terkait berada di project Week 8.

| Perintah | Exit code | Hasil |
|---|---:|---|
| `flutter analyze` | 0 | `No issues found!` (13.0 detik). |
| `flutter test` | 0 | **35 lulus, 0 gagal**; `00:23 +35: All tests passed!`. |
| `flutter test test/search_notes_test.dart test/notes_page_test.dart` | 0 | **13 lulus, 0 gagal**; `00:20 +13: All tests passed!`. |
| `dart format --output=none --set-exit-if-changed .` | 1 | Gagal saat enumerasi generated path `build/shared_preferences_android/.transforms/ce555f20fbb220529b91b287597d6687/transformed/bundleLibRuntimeToDirDebug/bundleLibRuntimeToDirDebug_dex/io/flutter/plugins/sharedpreferences/*`; `PathNotFoundException`, OS error 3. |
| `dart format --set-exit-if-changed lib test` | 0 | `Formatted 32 files (0 changed) in 0.46 seconds.` |

Pemeriksaan root memakai `--output=none` agar enumerasi semua file tidak
menulis ulang source jika formatter menemukan perubahan. Folder `lib` dan
`test` kemudian diformat langsung; 32 file diperiksa dan tidak ada yang berubah.
Flutter menyebut 24 package memiliki versi lebih baru yang tidak sesuai dengan
constraint; tidak ada dependency yang diperbarui dan catatan ini bukan
kegagalan analyzer atau test. Tidak dilakukan pengujian Android manual baru.

## 30. Audit Red-Green dan kategori keputusan per file — 5 Desember 2026

### Keputusan per file menurut rubrik

Tabel keputusan bagian 20 kini memakai kategori modul hanya untuk file
implementasi/test yang dikaitkan dengan saran AI. Artefak dokumentasi dan
snapshot historis dijelaskan terpisah karena `Defer`/`Append`/penghapusan
snapshot bukan keputusan menerima atau menolak kode. Tidak ada file yang
diputuskan `Tolak + tulis manual`; dua saran reviewer ditolak, tetapi tidak
ada file implementasi pengganti yang ditulis manual sebagai hasil penolakan.

### Audit perilaku Search Notes

| Area | Bukti yang diperiksa | Hasil audit |
|---|---|---|
| Query kosong/spasi | `SearchNotes.call` memangkas query; `search_notes_test.dart` menguji `''` dan spasi. | Semua Notes ditampilkan; tidak ditemukan perilaku salah. |
| Case-insensitive dan hanya judul | Use case memakai `toLowerCase()` pada query dan title; unit test mencakup variasi kapital dan body bukan target. | Perilaku sesuai spesifikasi yang tercatat. |
| Daftar sumber kosong vs no-match | `NotesPage._buildNotesData` memeriksa `items.isEmpty` sebelum `filteredItems.isEmpty`; `notes_page_test.dart` menguji dua empty state. | Empty state awal dan pencarian dibedakan. |
| Query berubah setelah hasil tampil | `_buildSearchField.onChanged` memperbarui `_searchQuery` dengan `setState`; `_buildNotesData` menghitung ulang hasil pada build. | Alur kode memperbarui hasil; tidak ada test khusus yang mengganti query kedua kali. |
| Data berubah melalui CRUD | `NotesPage` mengamati `notesProvider`; notifier memperbarui `AsyncData` setelah add/update/remove, sehingga page membangun ulang filter. | Tidak ditemukan bug pada alur yang diperiksa. Test yang ada tidak menggabungkan query aktif dengan setiap operasi CRUD. |
| Query kosong dan alias list | Use case mengembalikan list sumber untuk query kosong; call-site UI hanya membaca hasil untuk rendering. | Tidak ada bukti mutasi list atau dampak produk yang salah; test immutability khusus tidak tersedia. |

### Kesimpulan Red-Green

Audit kode dan test di atas tidak menemukan bug Search Notes yang dapat
direproduksi. Tidak ada test merah pra-perbaikan, root cause bug produk, atau
perbaikan yang dapat dicatat; kegagalan formatter/environment dan kesalahan
delimiter edit manual bukan bug produk. Karena itu Red-Green Debugging tetap
**BELUM TERPENUHI**. Tidak ada bug atau test gagal yang dibuat-buat, dan tidak
dilakukan eksperimen terkontrol; sesuai arahan pengguna sebelumnya, tantangan
ini dibiarkan belum terpenuhi sampai ada reproduksi nyata atau arahan baru.

## 31. Tambahan widget test pencarian aktif — 5 Desember 2026

Audit lanjutan menemukan bahwa perubahan query berulang dan operasi CRUD saat
filter aktif belum diuji secara langsung. Empat widget test ditambahkan ke
`08-week-8-mid-project-review/test/notes_page_test.dart`, mengikuti helper
`_pumpNotesPage` dan `FakeNoteRepository` yang sudah digunakan:

- Mengubah query dari `CATATAN` ke `belanja`, lalu mengosongkannya, memperbarui
  daftar hasil sesuai query terbaru.
- Menambahkan judul yang cocok dengan query aktif, lalu memeriksa catatan baru
  tampil.
- Mengubah judul satu-satunya hasil sehingga tidak lagi cocok, lalu memeriksa
  empty state pencarian.
- Menghapus hasil terakhir dan memeriksa empty state daftar kosong.

Verifikasi dijalankan dari `08-week-8-mid-project-review/`:

| Perintah | Exit code | Hasil |
|---|---:|---|
| `flutter test test/notes_page_test.dart test/search_notes_test.dart` | 0 | **17 lulus, 0 gagal** (`00:08 +17: All tests passed!`). |

Run pertama sebelum penyempurnaan ekspektasi menghasilkan dua test failure:
test tambah dan hapus mengharapkan empty state pencarian ketika dataset kosong.
Kode yang ada sengaja menampilkan `Belum ada catatan` jika daftar sumber kosong
dan `Tidak ada catatan yang cocok` jika masih ada catatan tetapi filter tidak
menemukan kecocokan. Ekspektasi test dikoreksi untuk mencerminkan pembedaan itu;
tidak ditemukan bug produk dan kode produksi tidak diubah. Versi test final
lulus seluruhnya. Ini penambahan cakupan, bukan bukti Red-Green Debugging;
tantangan Red-Green tetap **BELUM TERPENUHI**.
