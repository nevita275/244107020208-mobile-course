# Catatan Penggunaan AI

Dokumentasi ini berisi prompt yang digunakan dalam aplikasi, hasil jawaban AI saat dicoba langsung melalui HP, serta catatan pengujian selama proses pengembangan.

## System Prompt

> Anda adalah asisten catatan. Bantu pengguna memahami dan menyusun catatan. Jawab dalam Bahasa Indonesia secara singkat dan jelas.

## User Prompt

Berikut prompt yang saya kirim melalui chat pada aplikasi:

```text
Beri 3 tips singkat mencatat kuliah
```

## Output Awal AI

Berikut jawaban yang dihasilkan AI saat dicoba langsung melalui aplikasi. Jawaban ini disalin sesuai hasil yang ditampilkan, tanpa diubah atau diparafrasekan.

```text
Tentu! Berikut 3 tips singkat mencatat saat kuliah:

1. *Gunakan Metode Cornell:* Bagi halaman menjadi tiga bagian: catatan utama, kata kunci/pertanyaan di samping, dan ringkasan di bawah.

2. *Catat Kata Kunci, Bukan Kalimat Utuh:* Tulis istilah penting, definisi, dan rumus saja agar Anda bisa fokus mendengarkan dosen.

3. *Review Segera:* Baca ulang dan rapikan catatan Anda dalam waktu 24 jam setelah kuliah agar materi lebih menempel di memori.

Ada catatan kuliah yang ingin Anda susun sekarang?
```

## Perbaikan Saya

Saya belum melakukan perubahan manual terhadap jawaban AI tersebut. Jawaban yang ditampilkan pada aplikasi masih sama dengan hasil awal dari AI.

```text
Tidak ada perubahan manual.
```

## Catatan Pengujian

Selama pengujian, saya mencoba dua model Gemini. Model `gemini-3.8-flash` beberapa kali mengalami timeout dan aplikasi menampilkan pesan:

> Koneksi ke Gemini terlalu lama. Periksa jaringan, lalu coba lagi.

Berdasarkan hasil pengujian melalui PowerShell yang saya lakukan, model `gemini-3.5-flash-lite` berhasil memberikan jawaban, sedangkan `gemini-3.8-flash` mengalami timeout. Oleh karena itu, model pada aplikasi diganti menjadi `gemini-3.5-flash-lite`.

Model tersebut digunakan dengan pengaturan thinking `MINIMAL` dan batas output 512 token agar sesuai untuk percakapan singkat. Setelah pergantian model, saya mencoba kembali fitur chat melalui HP dan berhasil mendapatkan jawaban AI seperti yang ditampilkan pada bagian Output Awal AI.

Pengujian otomatis dilakukan menggunakan fake HTTP adapter sehingga tidak memerlukan API key asli dan tidak mengirim permintaan ke Gemini.

Selama pengembangan, API key asli tidak dicantumkan dalam dokumentasi ini.

**Catatan tambahan:** Pada tampilan chat, format Markdown dari jawaban AI masih terlihat sebagai teks biasa. Saya belum melakukan perubahan manual untuk memperbaiki tampilan tersebut.