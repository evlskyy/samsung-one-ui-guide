<p align="center">
  <img src="assets/branding/icon-bold.svg" alt="Ikon terminal racoonwan5" width="128">
</p>

<h1 align="center">Samsung One UI Guide — Galaxy A55 5G (SM-A556E/DS)</h1>

<p align="center">
  <strong>Panduan Bahasa Indonesia: backup terminal, upgrade resmi One UI 7 → 8 → 9, dan riset Unofficial yang aman.</strong><br>
  <a href="#cara-menjalankan-lokal">Mulai lokal</a> ·
  <a href="samsung-one-ui-official/README.md">Panduan Official</a> ·
  <a href="samsung-one-ui-unofficial/README.md">Riset Unofficial</a> ·
  <a href="samsung-one-ui-unofficial/galaxy-s9-plus-experimental/recovery/README.md">Rescue S9+</a> ·
  <a href="site/index.html">Tutorial HTML</a>
</p>

Panduan berbahasa Indonesia, open-source: backup via terminal,
upgrade resmi One UI 7 → 8 → 9 yang aman, dan dokumentasi riset jalur
tidak-resmi untuk kasus yang tidak tercover resmi.

**Status: rilis publik awal v0.1.0 (13 Des 2026) di
[`evlskyy/samsung-one-ui-guide`](https://github.com/evlskyy/samsung-one-ui-guide).**
Ini adalah draf publik awal untuk ditinjau komunitas — bukan rilis stabil.
Bagian Unofficial tetap riset/dokumentasi saja (lihat disclaimer di bawah).

| Folder | Isi |
|---|---|
| [`site/`](site/index.html) | Tutorial HTML satu halaman (dark UI, aksesibel, tanpa framework) |
| [`samsung-one-ui-official/`](samsung-one-ui-official/README.md) | Backup terminal + update resmi OTA/manual resmi |
| [`samsung-one-ui-unofficial/`](samsung-one-ui-unofficial/README.md) | Riset eksperimental: fakta, risiko, checklist. **Tanpa patch/flashing script**. Termasuk [`galaxy-s9-plus-experimental/`](samsung-one-ui-unofficial/galaxy-s9-plus-experimental/README.md) untuk S9+ Exynos (`star2lte`, WIP upstream) |
| [`tools/`](tools/scrape_sm_a556e.py) | Scraper Scrapling → `firmware_snapshot.json` (metadata build/CSC publik) |
| [`design/`](design/tokens.json) | Design tokens + spesifikasi komponen (clean-room, tanpa aset Samsung) |

## Fakta kunci (snapshot 13 Des 2026)

- SM-A556E **resmi** menerima One UI 9 (Android 17) mulai 25 Okt 2026,
  build `A556EXXUIEZJ1`; build keamanan berikutnya `A556EXXSJEZK2`.
- A55 dijanjikan 4× upgrade OS besar + patch keamanan ± sampai Feb 2029,
  jadi masih ada satu lompatan OS setelah One UI 9.
- CSC Chile `CHE/CHL/CHO/CHT/CHX` masih tertinggal di Android 16 pada
  snapshot 11 Des 2026. Indonesia `XID` sudah di One UI 9.
- Bit bootloader naik antar-build dan **tidak bisa turun** — jangan downgrade.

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

Proyek komunitas independen. Samsung, Galaxy, dan One UI adalah merek dagang
Samsung Electronics Co., Ltd. Proyek ini tidak berafiliasi dengan dan tidak
didukung oleh Samsung. Tidak ada firmware, logo, screenshot, atau kode Samsung
yang disertakan/di-host di repo ini. Modifikasi perangkat (terutama unlock
bootloader) dapat membatalkan garansi, me-trip Knox permanen, dan merusak
perangkat — lakukan atas risiko Anda sendiri setelah membaca panduan lengkap.

## Status rilis

<p align="center">
  <img src="assets/branding/logo-bold.svg" alt="racoonwan5" width="340">
</p>
<p align="center"><sub>Branding <strong>racoonwan5</strong> — SVG adalah format utama di README ini; versi PNG tersedia di <code>assets/branding/</code> untuk kebutuhan lain.</sub></p>

- [x] Nama repo & judul proyek: `evlskyy/samsung-one-ui-guide`
- [x] Lisensi: `LICENSE` (MIT)
- [x] Pemeriksaan otomatis awal: HTML terstruktur valid, JS/Bash/Python lulus
      syntax check, kontras 15/15 lulus WCAG AA, secret scan bersih,
      tautan Markdown lokal tidak putus
- [x] Folder Unofficial dipublikasikan sebagai riset/dokumentasi saja —
      tanpa ROM, patch, firmware, atau script flashing
- [ ] Koreksi lanjutan dari pembaca dipersilakan melalui Issue/PR berikutnya
