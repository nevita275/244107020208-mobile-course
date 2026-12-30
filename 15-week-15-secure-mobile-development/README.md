# Minggu 15 - Secure Mobile Development

# Nama: Nevita Triya Yuliana <br>
# Kelas: TI-3F <br>
# Absen: 20<br>
# NIM: 244107020208<br>

## Tujuan dan ruang lingkup

Meninjau dan memperkuat keamanan aplikasi catatan: penyimpanan data, API key,
konfigurasi Android, dan build release. Pengujian hanya pada aplikasi dan HP
sendiri dengan data dummy.

## Ringkasan hasil

- Backup aplikasi dinonaktifkan.
- Cleartext traffic ditolak secara eksplisit.
- Release dibuat dengan obfuscation.
- Tiga test baru untuk penyimpanan API key; total 67 test lulus.
- API key tidak tersimpan sebagai teks biasa, tetapi catatan belum dienkripsi.

## Dokumen

- [Threat model](docs/threat-model.md)
- [Security review](docs/security-review.md)
- [Risk register](docs/risk-register.md)

## Screenshot

| Tampilan | Gambar |
|---|---|
| Daftar catatan | ![Daftar catatan](screenshots/01-daftar-catatan.png) |
| API key tersimpan | ![API key tersimpan](screenshots/02-api-key-tersimpan.png) |
| Input kosong ditolak | ![Input ditolak](screenshots/03-input-kosong-ditolak.png) |
| Uji penyimpanan | ![Uji penyimpanan](screenshots/secure-storage.png) |

## Mini project: aplikasi catatan kampus

**Tiga aset kritis**
1. Catatan mahasiswa: bisa memuat data pribadi.
2. Token atau API key: bisa disalahgunakan.
3. Akun mahasiswa: akses ke catatan milik orang lain.

**Dua kontrol wajib**
1. Token disimpan di secure storage.
2. Otorisasi diperiksa di server untuk setiap catatan.

**Dua risiko yang diterima**
1. Belum memakai certificate pinning selama domain belum dikelola sendiri.
2. Pengguna perangkat root tetap bisa mengamati aplikasi.

**Rencana verifikasi satu sprint**
Minggu pertama: test penyimpanan token dan test akses ditolak (401/403).
Minggu kedua: uji coba mengakses catatan pengguna lain, cek manifest release,
dan uji ulang alur utama.

**Trade-off**
Enkripsi dan pinning menambah keamanan, tetapi menambah waktu pengembangan dan
risiko aplikasi gagal terhubung. Mematikan backup melindungi data, tetapi
pengguna tidak bisa memulihkan catatan saat ganti HP.

## Keterbatasan

- Release masih memakai debug signing.
- Belum dilakukan uji penetrasi dan pengamatan jaringan.
- Kode sumber tidak di-push, hanya README, docs, dan screenshots.
- GitHub Actions belum dijalankan.

## Refleksi

**Risiko paling berdampak**
API key di aplikasi, karena kalau diambil orang lain kuota dan akses layanan
bisa disalahgunakan.

**Kontrol yang belum ada dan prioritasnya**
Signing release, lalu backend untuk API key, lalu enkripsi catatan.

**Hasil AI yang saya tolak atau koreksi**
Perintah pencarian catatan yang salah karena spasi saya ganti dan uji ulang.
Certificate pinning tidak diterapkan karena domainnya bukan milik saya.

**Risiko sisa yang diterima**
Catatan tanpa enkripsi dan debug signing, karena aplikasi ini untuk praktikum
dan hanya memakai data dummy.
