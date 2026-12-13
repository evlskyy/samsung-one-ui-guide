# Upstream tracked: Unofficial UN1CA 9810 (Eend15)

Repo upstream yang dirujuk track S9+ eksperimental di proyek ini:

<https://github.com/Eend15/Unofficial-Un1ca-9810>

Dokumen ini hanya **mencatat identitas, branch, status, dan tautan** upstream.
Kode, build, firmware, dan patch upstream tidak disalin, tidak di-host, dan
tidak didistribusikan dari repo tutorial ini. Lisensi upstream adalah
GPL-3.0 (dengan dependensi eksternal berlisensi lain) — terpisah dari
lisensi draft MIT tutorial ini. Firmware Samsung yang diekstrak sistem
build upstream juga bukan milik proyek ini.

## Branch yang relevan

| Branch | Isi menurut upstream | Relevansi untuk kasus S9+ kita |
|---|---|---|
| `Android-16` | One UI 8.0 / Android 16; donor firmware Galaxy S22 | Inilah lini yang paling mungkin pernah terpasang sebelum gejala crash/panas/restart — **tetapi itu baru kemungkinan**. Tanpa filename/build persis, asal ROM lama tidak dapat dipastikan hanya dari gejala. |
| `Seventeen` | One UI 9.0 / Android 17 QPR1; donor Galaxy S24 FE, sebagian komponen dari Galaxy S24+ | Target eksperimental One UI 9 untuk Exynos 9810. Status upstream: **work in progress**, bukan rilis stabil. |
| `Qpr2` | Dicadangkan upstream untuk pekerjaan Android 16 QPR2 masa depan (bila memungkinkan) | Abaikan untuk rescue saat ini. |

**Release di GitHub:** pada pemeriksaan API 13 Des 2026, repo ini tidak
memiliki GitHub Releases. Artefak build diperoleh mengikuti kanal upstream
(grup Telegram yang tertaut di README upstream) atau dibangun sendiri dari
source. Repository tutorial ini tidak membagikan zip ROM apa pun.

## Device yang didukung upstream (S9+ saja yang dibahas di sini)

- Galaxy S9+ Exynos, codename `star2lte`: SM-G965F, SM-G965FD, SM-G965N
- **Model Snapdragon secara eksplisit tidak didukung upstream.**

## Mengapa branch One UI 9 bukan “patch penawar panas” otomatis

Dokumen TODO upstream untuk branch One UI 9 (`docs/ONEUI9-TODO.md`,
diperiksa 13 Des 2026) masih mencantumkan pekerjaan terbuka, antara lain:

- Uji data seluler penuh menunggu SIM pada test phone pengelola
- Bluetooth audio masih bermasalah (crash loop stack saat tersambung speaker)
- RAM, performa, dan kelancaran dibanding build One UI 8 masih dikejar
- Port fingerprint/iris/face dari pohon One UI 8 belum selesai diadaptasi
- Sejumlah perbaikan crash-loop latar (termasuk layanan yang memicu beban
  CPU/baterai tinggi) tercatat *fixed in source, needs build* — artinya
  belum tentu sudah terverifikasi di build yang dapat diunduh pengguna

Artinya: berpindah dari One UI 8 port lama ke branch One UI 9 WIP adalah
**eksperimen baru**, bukan upgrade perbaikan yang terjamin. HP yang sudah
menunjukkan overheat/restart harus dibaseline-kan dulu di firmware stok
(lihat `recovery/README.md`) sebelum eksperimen apa pun dinilai.

## Issue upstream yang relevan dengan gejala kita (konteks, bukan diagnosa)

Pemeriksaan pencarian issue GitHub upstream (13 Des 2026) menemukan contoh:

- **#16 “Gets hot extreme fast”** — dilaporkan pada Note9, ditutup selesai;
  keluhan diarahkan pada kernel. Ini **bukan** bukti penyebab pada S9+ Anda.
- **#36 “Power options and heart rate scanner glitch on s9+”** — pada S9+,
  pilihan daya/restart-manual menunjukkan glitch lalu soft-restart; ditutup
  selesai. Ini menunjukkan kelas gejala power/restart memang pernah
  dilaporkan di port ini, tetapi tidak membuktikan penyebab kasus Anda.

Gunakan tautan issue sebagai konteks komunitas. Diagnosa perangkat Anda
tetap harus dari pemeriksaan perangkat itu sendiri (model persis, suhu di
stok, log/bukti), bukan dari kemiripan judul issue.

## Build sendiri (ringkasan, bukan petunjuk flashing)

Bila suatu saat eksperimen dibangun dari source, upstream mensyaratkan
lingkungan Ubuntu 24.04 (native atau WSL dengan source di filesystem Linux),
ruang disk besar (±100 GB), clone dengan submodule + Git LFS, dan sistem
build mengunduh/mengekstrak firmware donor Samsung sendiri. Perintah dan
detailnya **selalu ambil dari README branch yang dipilih di repo upstream
pada hari-H** — panduan ini tidak menduplikasi urutan build-nya.

## Memeriksa clone lokal upstream

Untuk memastikan clone lokal yang Anda punya benar-benar repo ini dan
branch yang dimaksud, gunakan pemeriksa read-only kami:

```bash
./scripts/check-upstream-repo.sh /path/ke/clone-Unofficial-Un1ca-9810
```

Script hanya membaca remote, branch, commit HEAD, dan status kotor git.
Ia tidak menarik, membangun, atau mengubah apa pun.
