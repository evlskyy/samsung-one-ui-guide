<p align="center">
  <img src="assets/branding/icon-bold.svg" alt="Ikon terminal racoonwan5" width="128">
</p>

<h1 align="center">Samsung One UI Guide: Galaxy A55 5G (SM-A556E/DS)</h1>

<p align="center">
  Catatan perawatan Galaxy A55, jalan resmi ke One UI 9, dan dokumentasi eksperimental untuk perangkat yang sudah tidak menerima update.<br>
  <a href="#cara-menjalankan-lokal">Mulai lokal</a> ·
  <a href="samsung-one-ui-official/README.md">Panduan Official</a> ·
  <a href="samsung-one-ui-unofficial/README.md">Riset Unofficial</a> ·
  <a href="samsung-one-ui-unofficial/galaxy-s9-plus-experimental/recovery/README.md">Rescue S9+</a> ·
  <a href="site/index.html">Tutorial HTML</a>
</p>

Repo ini saya mulai dari dua pertanyaan yang sering muncul. Pertama, bagaimana cara membackup Galaxy A55 lewat terminal sebelum naik One UI versi besar. Kedua, apa yang masih bisa dilakukan saat Galaxy S9+ mati setelah salah memasang ROM. Saya kumpulkan jawaban yang saya pakai di sini, termasuk perintahnya, batasannya, dan beberapa jalan yang sebaiknya tidak ditempuh.

Versi pertama repo ini terbit pada 13 Desember 2026 sebagai v0.1.0 di [`evlskyy/samsung-one-ui-guide`](https://github.com/evlskyy/samsung-one-ui-guide). Anggap ini draf awal untuk dibaca dan dikoreksi bersama, bukan rilis final. Folder Unofficial isinya riset dan dokumentasi saja.

| Folder | Isi |
|---|---|
| [`site/`](site/index.html) | Tutorial HTML satu halaman. Bisa dibuka langsung dari file, tanpa framework. |
| [`samsung-one-ui-official/`](samsung-one-ui-official/README.md) | Backup lewat ADB, pemeriksaan device, dan update resmi lewat OTA atau firmware resmi. |
| [`samsung-one-ui-unofficial/`](samsung-one-ui-unofficial/README.md) | Catatan riset, matriks risiko, dan checklist. Tidak ada ROM, patch, atau script flashing di folder ini. Di dalamnya ada juga track Galaxy S9+ Exynos (`star2lte`) yang status upstream-nya masih WIP. |
| [`tools/`](tools/scrape_sm_a556e.py) | Script Scrapling untuk mengambil metadata build dan CSC yang tersedia ke publik. Hasil pemeriksaannya tersimpan sebagai snapshot JSON. |
| [`design/`](design/tokens.json) | Token desain dan catatan komponen. Semua tulisan dan kode dibuat baru di repo ini. |

## Hal yang perlu dicek sebelum update

Saya memeriksa data berikut pada 13 Desember 2026. Jadwal update tetap bisa berbeda menurut CSC dan operator.

- One UI 9 untuk SM-A556E mulai bergulir pada 25 Oktober 2026 dengan build `A556EXXUIEZJ1`. Build keamanan setelahnya adalah `A556EXXSJEZK2`.
- Samsung menjanjikan empat upgrade OS besar untuk A55 dan patch keamanan kira-kira sampai Februari 2029. One UI 9 adalah upgrade besar ketiga, jadi masih ada satu lompatan OS yang dijanjikan.
- Pada snapshot 11 Desember 2026, CSC Chile `CHE`, `CHL`, `CHO`, `CHT`, dan `CHX` masih berada di Android 16. Indonesia (`XID`) sudah menerima One UI 9.
- Bit bootloader ikut naik seiring build. Bagian ini tidak bisa diturunkan, jadi jangan mencoba downgrade.

## Cara menjalankan lokal

```bash
# situs tutorial (tanpa server juga bisa: buka file-nya langsung)
python3 -m http.server 8000 --directory site
# lalu buka http://localhost:8000

# backup (dry-run dulu)
./samsung-one-ui-official/scripts/backup-device.sh
./samsung-one-ui-official/scripts/backup-device.sh --execute

# perbarui snapshot firmware (memakai Scrapling, opsional)
pip install -r tools/requirements-scraper.txt
python3 tools/scrape_sm_a556e.py --output tools/firmware_snapshot.json
```

## Disclaimer

Repo ini proyek komunitas. Samsung, Galaxy, dan One UI adalah merek dagang Samsung Electronics Co., Ltd. Repo ini tidak berafiliasi dengan Samsung dan tidak mendapat dukungan dari Samsung. Di sini tidak ada firmware, logo, screenshot, atau kode Samsung yang disertakan atau di-host.

Modifikasi perangkat bisa membatalkan garansi. Unlock bootloader juga membuat Knox trip permanen dan bisa merusak perangkat. Baca panduannya sampai selesai, lalu putuskan sendiri risikonya.

## Status rilis

<p align="center">
  <img src="assets/branding/logo-bold.svg" alt="racoonwan5" width="340">
</p>
<p align="center"><sub>Logo racoonwan5 di atas memakai SVG. File PNG-nya saya simpan juga di <code>assets/branding/</code> untuk keperluan lain.</sub></p>

Upload pertama ini sudah saya periksa seperlunya. HTML-nya valid secara struktur, script JS, Bash, dan Python lulus pemeriksaan sintaks, kontras warna lulus 15 dari 15 pemeriksaan WCAG AA, secret scan bersih, dan semua tautan lokal di Markdown masih menunjuk ke file yang ada. Nama repo dan lisensinya adalah `evlskyy/samsung-one-ui-guide` dan MIT di file `LICENSE`.

Koreksi dari pembaca saya terima lewat Issue atau pull request.

<p align="center">made with 🖤 · email support: <a href="mailto:hallosky@spas1.my.id">hallosky@spas1.my.id</a> · Instagram <a href="https://instagram.com/evlskyy">@evlskyy</a></p>
