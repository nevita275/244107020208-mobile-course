
| Nama | Nevita Triya Yuliana |
| Kelas | TI-3F |
| Absen | 20 |
| NIM | 244107020208 |

# Minggu 10 — Integrasi Fitur AI

## Ringkasan

Aplikasi catatan lokal ini memiliki chat asisten catatan menggunakan Gemini
Streaming API. Chat dibuka melalui ikon asisten pada AppBar halaman Catatan.
Permintaan memakai model `gemini-3.5-flash-lite` dan streaming SSE. API key
dimasukkan sendiri melalui Pengaturan dan disimpan menggunakan
`flutter_secure_storage`.

Catatan lokal tidak dikirim secara default. Jika pengguna mengaktifkan
**Sertakan judul catatan**, hanya judul yang dibagikan, dan aplikasi
menampilkan peringatan sebelum permintaan. Isi catatan tidak dikirim.

## Arsitektur

Fitur chat mengikuti pemisahan domain, data, dan presentation:

- `lib/features/ai_chat/domain/`: entitas pesan dan kontrak repository.
- `lib/features/ai_chat/data/`: request Gemini dengan Dio, parser SSE,
  secure storage API key, serta cache dan kuota SQLite.
- `lib/features/ai_chat/presentation/`: halaman chat dan state Riverpod.
- `lib/features/notes/`: fitur catatan lokal yang sudah ada; hanya judul
  dibaca untuk konteks saat pengguna secara eksplisit mengaktifkan opt-in.
- `lib/data/local/db.dart`: database SQLite dan migrasi tabel cache/kuota.

Alur jawaban: halaman chat mengirim pesan ke state Riverpod, repository
memeriksa cache lokal dan kuota, lalu menghubungi Gemini jika perlu. Potongan
SSE diterjemahkan menjadi teks dan ditampilkan bertahap. Jawaban yang selesai
disimpan di SQLite; cache hit tidak menggunakan kuota request harian.

## Menjalankan aplikasi

Di PowerShell dari root repository:

```powershell
Set-Location "10-week-10-ai-feature-integration"
flutter pub get
flutter run
```

Masukkan API key Gemini sendiri di **Pengaturan**. Kolom key disamarkan dan
nilai yang tersimpan tidak ditampilkan kembali. Jangan menaruh key di source
code, README, log, test, screenshot, atau commit. Untuk keamanan akun dan
biaya, batasi key di Google AI Studio/Google Cloud dan pantau kuota akun.

Perintah pemeriksaan:

```powershell
flutter analyze
flutter test
```

## Risiko, privasi, dan biaya

| Risiko | Penanganan dan batasan |
|---|---|
| API key bocor dari perangkat | Key disimpan dengan `flutter_secure_storage`, field disamarkan, dan aplikasi tidak mencatat key ke log. Key tetap dapat digunakan oleh aplikasi di perangkat; batasi dan rotasi key jika diperlukan. |
| Data catatan ikut terkirim | Tidak ada catatan yang dikirim secara default. Opt-in hanya menyertakan judul, menampilkan peringatan, dan tidak menyertakan isi. Pesan yang diketik pengguna tetap dikirim ke Gemini. |
| Jawaban cache memuat informasi sensitif | Jawaban disimpan lokal di SQLite. Cache key merupakan SHA-256 dari request, tetapi jawaban cache bukan terenkripsi aplikasi; jangan meminta asisten menyimpan informasi sensitif. |
| Penggunaan/billing berlebih | Input dibatasi 1.000 karakter dan request jaringan dibatasi 20 per tanggal lokal perangkat. Cache hit tidak dihitung. Batas lokal dapat terpengaruh pengubahan tanggal atau penghapusan data aplikasi dan bukan pengganti kuota/billing di Google Cloud. |
| API tidak tersedia atau perangkat offline | Aplikasi menampilkan pesan untuk key kosong, simulasi/offline, timeout, penolakan key, rate limit, server error, atau jawaban kosong, serta menyediakan aksi coba lagi. |

Endpoint streaming dan model dicocokkan dengan dokumentasi resmi:
[Gemini streamGenerateContent](https://ai.google.dev/api/generate-content#method:-models.streamgeneratecontent),
[model Gemini 3.5 Flash-Lite](https://ai.google.dev/gemini-api/docs/models/gemini-3.5-flash-lite),
[thinking levels](https://ai.google.dev/gemini-api/docs/thinking#thinking-levels),
[daftar model](https://ai.google.dev/gemini-api/docs/models), dan
[autentikasi API key](https://ai.google.dev/gemini-api/docs/api-key).
Model `gemini-3.5-flash-lite` stabil dan mendukung thinking. Request memakai
tingkat thinking `MINIMAL` (default model untuk latensi rendah) dan
`maxOutputTokens: 512`, di bawah batas output model 65.536 token.
Timeout Dio: koneksi 15 detik dan penerimaan 60 detik; untuk stream, timeout
penerimaan berlaku sebelum byte pertama dan di antara chunk, bukan batas total
durasi stream. Parser memproses event SSE per baris dan mendukung pemotongan
chunk UTF-8, CRLF, metadata/comment event, serta sentinel `[DONE]`.
Semantik timeout dirujuk dari [dokumentasi Dio](https://pub.dev/documentation/dio/latest/dio/Options/receiveTimeout.html).

## Hasil pemeriksaan

Hasil pemeriksaan setelah perubahan model dan test:

| Perintah | Hasil |
|---|---|
| `flutter analyze` | Lulus — `No issues found! (ran in 76.9s)` |
| `flutter test` | Lulus — `All tests passed!` (46 test) |

Test fitur AI memakai parser/fake repository, SQLite in-memory, dan HTTP
adapter palsu. Tidak ada API Gemini asli atau API key sungguhan yang digunakan
dalam test.

## Screenshot

Screenshot aplikasi diambil di perangkat Android dalam mode debug. API key
tidak ditampilkan.

| Tampilan | Bukti |
|---|---|
| Halaman Catatan | ![Halaman Catatan](screenshots/01-notes.png) |
| Pengaturan API key (field kosong, key tersimpan tidak ditampilkan) | ![Pengaturan API key](screenshots/02-settings-api-key.png) |
| Chat kosong | ![Chat kosong](screenshots/03-chat-empty.png) |
| Indikator loading | ![Loading](screenshots/04-chat-loading.png) |
| Jawaban asli Gemini | ![Jawaban Gemini](screenshots/05-chat-answer.png) |
| Opt-in judul dan peringatan privasi | ![Opt-in judul catatan](screenshots/06-include-note-titles.png) |
| Error simulasi offline | ![Simulasi offline](screenshots/07-chat-offline.png) |


| Pemeriksaan | Bukti |
|---|---|
| `flutter analyze` | ![Hasil flutter analyze](screenshots/flutteranalyze.png) |
| `flutter test` | ![Hasil flutter test](screenshots/fluttertest.png) |

## Refleksi

**Fitur AI yang diintegrasikan dan alasannya**
Saya memilih chat asisten karena cocok dengan aplikasi catatan, misalnya
untuk meminta tips menyusun catatan kuliah.

**Melindungi privasi**
API key disimpan di secure storage. Isi catatan tidak dikirim, dan judul
hanya dikirim jika opsinya saya nyalakan.

**Fallback saat AI error**
Aplikasi menampilkan pesan yang jelas dan tombol coba lagi. Pertanyaan yang
sama bisa dijawab dari cache, dan fitur catatan tetap bisa dipakai.

**Pelajaran tentang UX**
Respons AI bisa lama atau gagal, seperti timeout yang saya alami, sehingga
indikator loading dan pesan error yang jelas sangat penting.
