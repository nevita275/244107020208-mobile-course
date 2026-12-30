# Risk Register Week 15

Pemilik semua risiko: Nevita Triya Yuliana. Keputusan per 30 Desember 2026.

| ID | Risiko sisa | Severity | Keputusan | Alasan | Tinjau kembali |
|---|---|---|---|---|---|
| R-01 | API key Gemini di client | Tinggi | Diterima sementara | Praktikum tidak punya backend; key milik pengguna sendiri dan disimpan di secure storage | Sebelum dipakai pengguna lain |
| R-02 | Kuota hanya di client | Sedang | Diterima | Kuota hanya untuk membatasi pemakaian pribadi | Jika ada backend |
| R-03 | Debug signing | Sedang | Diterima untuk praktikum | Tidak dirilis ke produksi | Sebelum distribusi nyata |
| R-04 | Catatan tidak dienkripsi | Sedang | Diterima | Hanya data dummy; enkripsi perlu perubahan database | Sebelum menyimpan data pribadi |
| R-05 | Tanpa certificate pinning | Rendah | Diterima | Domain milik pihak ketiga; tetap memakai HTTPS | Jika punya backend sendiri |
| R-06 | Tanpa FLAG_SECURE | Rendah | Diterima | Key sudah disamarkan di layar | Jika menampilkan data sensitif |
| R-07 | Data dikirim ke Crashlytics belum diaudit penuh | Rendah | Dipantau | Belum ada bukti data pribadi terkirim | Saat menambah penanganan error |
