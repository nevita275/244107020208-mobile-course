# Threat Model Week 15
> Dokumen ini menggambarkan kondisi awal sebelum hardening. Hasil perbaikan
> ada di [security-review.md](security-review.md).

## 1. Gambaran Aplikasi

Aplikasi Week 15 merupakan aplikasi catatan yang memiliki fitur AI Gemini, penyimpanan lokal, pengaturan aplikasi, serta Firebase Analytics dan Crashlytics.

Analisis ini berfokus pada keamanan data lokal, API key, komunikasi jaringan, dan konfigurasi Android.

## 2. Aset yang Perlu Dilindungi

| Aset | Keterangan | Risiko jika terganggu |
|---|---|---|
| API key Gemini | Key yang digunakan untuk mengakses layanan Gemini | Penyalahgunaan kuota dan akses API |
| Catatan pengguna | Data catatan yang disimpan secara lokal | Kebocoran atau kehilangan data |
| Cache percakapan AI | Jawaban AI yang disimpan untuk digunakan kembali | Kebocoran isi percakapan |
| Data preferensi | Pengaturan tema dan waktu terakhir aplikasi dibuka | Kebocoran informasi penggunaan |
| Data konfigurasi Firebase | Konfigurasi layanan Analytics dan Crashlytics | Penyalahgunaan konfigurasi jika tidak dibatasi dengan benar |
| Integritas aplikasi | Source code dan hasil build aplikasi | Modifikasi aplikasi dan penyalahgunaan fitur |

## 3. Aktor Ancaman

1. Pengguna tidak berwenang yang memperoleh akses ke perangkat.
2. Penyerang yang memiliki akses fisik ke perangkat yang tidak terlindungi.
3. Pengguna yang memodifikasi aplikasi untuk melewati pembatasan di sisi client.
4. Pihak yang mencoba mengamati atau memanipulasi komunikasi jaringan.
5. Penyerang yang memperoleh akses ke perangkat melalui root atau instrumentation.

## 4. Jalur Serangan dan Kontrol yang Sudah Ada

| Jalur serangan | Dampak | Kontrol yang sudah ditemukan |
|---|---|---|
| Mengakses penyimpanan aplikasi | Data catatan atau konfigurasi terbaca | API key menggunakan flutter_secure_storage |
| Mengambil API key dari perangkat yang dikompromikan | Key dapat disalahgunakan | Penyimpanan aman pada perangkat |
| Memodifikasi aplikasi untuk melewati kuota | Permintaan Gemini melebihi batas aplikasi | Batas 20 permintaan per hari di sisi client |
| Mengakses komunikasi jaringan | Data atau kredensial dapat diamati | Repository menggunakan HTTPS |
| Mengakses data melalui mekanisme backup | Data lokal berpotensi ikut dicadangkan | Konfigurasi backup belum dinyatakan secara eksplisit |
| Memodifikasi binary aplikasi | Perilaku aplikasi dapat diubah | Belum diverifikasi untuk build release |

## 5. Penilaian Risiko Awal

Skala kemungkinan:
- Rendah: membutuhkan kondisi khusus.
- Sedang: dapat terjadi dengan akses atau kemampuan tertentu.
- Tinggi: relatif mudah dilakukan dan berpeluang terjadi.

Skala dampak:
- Rendah: pengaruh terbatas.
- Sedang: mengganggu privasi atau penggunaan aplikasi.
- Tinggi: menyebabkan kebocoran data penting atau penyalahgunaan layanan.

| Risiko | Kemungkinan | Dampak | Tingkat awal |
|---|---|---|---|
| Backup data lokal tanpa aturan pengecualian yang jelas | Sedang | Sedang | Sedang |
| API key diambil dari perangkat yang dikompromikan | Sedang | Tinggi | Tinggi |
| Pembatasan kuota client dilewati | Sedang | Sedang | Sedang |
| Penggunaan debug signing untuk release | Sedang | Sedang | Sedang |
| Tidak adanya pengujian langsung secure storage | Sedang | Sedang | Sedang |

## 6. Pemetaan OWASP Mobile Top 10 2024

| Kategori | Relevansi |
|---|---|
| M1 Improper Credential Usage | Penggunaan API key Gemini pada aplikasi client |
| M3 Insecure Authentication/Authorization | Pembatasan kuota yang hanya diterapkan di sisi client |
| M7 Insufficient Binary Protections | Konfigurasi signing release dan perlindungan binary |
| M8 Security Misconfiguration | Pengaturan backup dan konfigurasi Android |
| M9 Insecure Data Storage | Penyimpanan catatan, cache, preferensi, dan API key |

Pemetaan ini menunjukkan area yang relevan untuk diperiksa, bukan berarti seluruh kategori tersebut sudah terbukti rentan.

## 7. Batasan Analisis

- Pengujian ini dilakukan pada source code dan konfigurasi lokal.
- Pengujian perangkat fisik dan pemeriksaan manifest release dilakukan setelah hardening.
- Belum dilakukan pengujian penetrasi.
- Belum dilakukan verifikasi konfigurasi Firebase melalui Firebase Console.
- Risiko API key bergantung pada kondisi perangkat dan pembatasan key yang digunakan.
