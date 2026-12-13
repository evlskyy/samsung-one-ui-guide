# TEST-CHECKLIST — Galaxy S9+ Experimental (star2lte)

Belum ada item yang boleh dicentang dari membaca dokumen. Centang hanya
dengan bukti di device sekunder khusus riset. Track ini dinyatakan
“bekerja pada model X” hanya setelah seluruh daftar lolos untuk model X
yang persis itu.

## 0. Gerbang identitas (wajib sebelum apa pun)

- [ ] `ro.product.model` terbaca sebagai SM-G965F, SM-G965FD, atau SM-G965N
- [ ] SoC terbaca Exynos 9810 / platform `star2lte` (bukan Snapdragon)
- [ ] CSC, build, versi Android/One UI, dan patch keamanan stok tercatat
- [ ] Bit bootloader stok tercatat (patokan larangan downgrade)
- [ ] Baterai sehat untuk pekerjaan panjang (bukan sekadar dapat dicas)

## 1. Backup yang wajib ada sebelum eksperimen

- [ ] Backup file user via terminal (`adb pull`) + checksum terverifikasi
- [ ] Backup Smart Switch / in-app kedua selesai dan diuji buka
- [ ] Backup EFS/modem dibuat dengan metode yang sesuai untuk model ini
      dan disimpan offline (tanpa backup ini jangan lanjut)
- [ ] Firmware stok resmi yang cocok (model+CSC+bit ≥ terpasang) sudah
      teridentifikasi sumber resminya untuk rencana rollback tertulis
- [ ] Kode authenticator & kunci backup chat aman terpisah dari HP

## 2. Konsekuensi yang diterima tertulis

- [ ] Knox trip permanen diterima (Samsung Pay/Pass & Secure Folder tidak dijamin kembali)
- [ ] Play Integrity tidak dijamin; aplikasi bank/e-wallet dapat menolak berjalan
- [ ] Instalasi pertama route UN1CA menghapus data & mempartisi ulang — diterima
- [ ] Tidak ada update keamanan Samsung sesudah ini; update hanya dari upstream komunitas

## 3. Build / perolehan artefak

- [ ] Hanya memakai artefak dari repo upstream yang kodenya dapat dibaca
      (bukan zip anonim dari grup chat), atau build sendiri dari source upstream
- [ ] Versi/branch upstream yang dipakai dicatat (mis. “Seventeen” vs “Android-16”)
- [ ] Hash/checksum artefak dicocokkan dengan yang diterbitkan upstream bila tersedia
- [ ] Dokumen install upstream versi terbaru dibaca ulang pada hari-H
      (jangan mengandalkan ringkasan di proyek ini)

## 4. Uji fungsional minimum setelah eksperimen

- [ ] Boot bersih sampai home screen, tanpa bootloop (termasuk restart manual)
- [ ] Layar sentuh, brightness otomatis, sensor orientasi
- [ ] Fingerprint + face/iris unlock (sesuai klaim build yang dipakai)
- [ ] Kamera belakang (utama + tele) dan kamera depan: foto & video, tanpa crash HAL
- [ ] Panggilan, SMS, data seluler, dan **VoLTE/IMS pada CSC pengguna**
- [ ] Wi-Fi, Bluetooth audio, GPS/lokasi
- [ ] Audio jack/ speaker, mikrofon panggilan & rekaman
- [ ] microSD terbaca; penyimpanan internal formatnya sesuai dokumentasi build
- [ ] Tidur/bangun layar, Always-On behaviour, pengisian daya normal
- [ ] Tidak ada panas abnormal saat idle 10 menit dan saat panggilan 5 menit

## 5. Uji aplikasi kritis (jujur apa adanya)

- [ ] Aplikasi bank/e-wallet utama pengguna: jalan / menolak — catat apa adanya,
      jangan klaim “aman” hanya karena bisa dibuka
- [ ] Aplikasi pesan & panggilan harian pengguna
- [ ] Tidak ada aplikasi yang crash berulang karena izin/batasan baru

## 6. Rencana keluar

- [ ] Prosedur rollback ke stok tertulis langkah per langkah sebelum flash pertama
- [ ] Tidak ada item di bagian 4–5 yang “temporer dibiarkan rusak” tanpa dicatat
- [ ] Log hasil uji (model persis, build upstream, tanggal, hasil per item)
      siap dipublikasikan ke repo sebelum track ini disebut selesai untuk model itu
