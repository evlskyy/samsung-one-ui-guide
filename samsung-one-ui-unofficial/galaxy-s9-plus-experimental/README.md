# Samsung Galaxy S9+ Experimental — Unofficial Track

Track eksperimental untuk **Galaxy S9+** yang sudah lama berhenti menerima
update resmi. Folder ini **bukan ROM, bukan patch, dan bukan firmware** —
isinya dokumentasi, matriks device, checklist pengujian, dan script
*preflight* read-only. Tidak ada yang bisa di-flash dari folder ini.

> **Status:** EXPERIMENTAL / WORK IN PROGRESS di upstream. Belum diuji oleh
> proyek ini di device fisik mana pun. Jangan pakai HP utama.

## Fakta dasar (per snapshot 13 Des 2026)

Sumber fakta: `../../tools/s9plus_snapshot.json` (Scrapling), wiki LineageOS
`star2lte`, dan README upstream Unofficial UN1CA 9810.

- Galaxy S9+ rilis Maret 2018. Software resmi terakhir:
  **Android 10 / One UI 2.5**, patch keamanan sekitar Mei 2022. Setelah itu EOL —
  tidak ada jalur OTA resmi lagi, ke versi berapa pun.
- Varian **Exynos 9810** berkodename `star2lte`. Varian Snapdragon berbeda
  codename dan — untuk track UN1CA — **secara eksplisit tidak didukung**.
- LineageOS untuk `star2lte` resmi tercatat **tidak lagi maintained**.
  Wiki masih menyediakan build guide bagi pengembang yang mau membangun
  sendiri atau menghidupkan kembali dukungan. Versi yang pernah didukung
  tercatat sampai LineageOS 20 (Android 13).
- Ada proyek komunitas **Unofficial UN1CA 9810** yang mem-port basis One UI
  dari firmware Samsung yang jauh lebih baru ke Exynos 9810 (S9, S9+, Note9).
  Branch yang ditulis untuk One UI 9/Android 17 berlabel **work in progress**
  oleh pengelolanya sendiri. Artinya: targetnya ada, kematangannya belum.

## Matriks dukungan varian (S9+ saja)

| Model | SoC | Codename | Status track ini |
|---|---|---|---|
| SM-G965F | Exynos 9810 | `star2lte` | Kandidat eksperimental (dual-SIM: tulisannya SM-G965F/DS di sebagian region) |
| SM-G965FD | Exynos 9810 | `star2lte` | Kandidat eksperimental menurut upstream UN1CA |
| SM-G965N | Exynos 9810 | `star2lte` | Kandidat eksperimental (varian Korea; perhatikan band/CSC Korea) |
| SM-G965U / SM-G965U1 | Snapdragon 845 | (bukan star2lte) | **STOP — tidak didukung track Exynos ini** |
| SM-G965W | Snapdragon 845 | (bukan star2lte) | **STOP** |
| SM-G9650 | Snapdragon 845 | (bukan star2lte) | **STOP** |

Aturan kerasnya sederhana: **nama “S9+” tidak cukup**. Model persis + SoC +
codename harus cocok. Script `scripts/preflight-s9plus.sh` menerapkan aturan
ini dan berhenti dengan pesan jelas untuk Snapdragon/model lain.

## Dua jalur eksperimental yang terdokumentasi

### Jalur E1 — UN1CA Exynos 9810 (port berbasis firmware Samsung baru)

**Bukan transplantasi A55.** Firmware resmi One UI 9 untuk Galaxy A55
(`SM-A556E`, `a55x`, Exynos 1480) tidak dapat di-patch begitu saja menjadi
paket S9+ (`star2lte`, Exynos 9810 / Snapdragon 845): SoC, vendor tree,
kernel, partisi, modem, dan penandatanganan bootloader-nya berbeda.
Pola gejala “port terasa jalan sebentar, lalu crash/panas/restart sendiri”
justru ciri port yang tidak diuji termal secara utuh di hardware ini —
bukan tanda firmware model lain tinggal di-patch sedikit.

- Upstream: <https://github.com/Eend15/Unofficial-Un1ca-9810>
  (branch `Seventeen` diklaim sebagai One UI 9.0/Android 17;
  branch `Android-16` untuk One UI 8.0/Android 16).
  Identitas repo, peta branch, status release, konteks issue termal/restart
  upstream, dan batas lisensinya dirangkum di [`UPSTREAM.md`](UPSTREAM.md) —
  termasuk pemeriksa clone lokal `scripts/check-upstream-repo.sh`.
  Ringkasnya: branch `Android-16` memakai donor Galaxy S22; branch
  `Seventeen` memakai donor Galaxy S24 FE dan masih WIP upstream
  (item terbuka masih tercatat di `docs/ONEUI9-TODO.md` milik upstream),
  jadi ia bukan “patch perbaikan panas” yang sudah jadi.
- Sistem build-nya upstream mengunduh/mengekstrak firmware Samsung sebagai
  basis, menerapkan patch komunitas, dan menghasilkan zip recovery.
  Ini **bukan** One UI 9 resmi untuk S9+ dan bukan produk Samsung.
- Persyaratan build menurut upstream (verifikasi ulang di repo upstream
  sebelum mulai): Ubuntu 24.04/WSL, ruang disk sangat besar (±100 GB),
  source di-clone dengan submodule, firmware basis diambil otomatis oleh
  sistem build.
- Klaim fitur upstream (belum diverifikasi proyek ini): kamera One UI yang
  diadaptasi ke sensor S9/S9+, fingerprint gesture, pemindai iris/face unlock,
  Smart View/DeX nirkabel, VoLTE/IMS per CSC, SELinux enforcing sebagai
  default, kernel DS-ACK dengan KernelSU Next.
  **Perlakukan semua klaim ini sebagai “klaim upstream”, bukan hasil uji kami.**
- Peringatan upstream yang wajib dibaca: instalasi pertama melakukan
  repartition dan **menghapus semua data & penyimpanan internal**; ROM zip
  ditaruh di microSD/USB OTG; baterai minimal 15% atau sedang mengisi;
  EFS dan modem wajib dibackup. Ikuti instruksi upstream terkini, bukan
  ingatan panduan mana pun.

### Jalur E2 — AOSP/LineageOS build sendiri (tanpa tampilan One UI)

- Wiki: <https://wiki.lineageos.org/devices/star2lte/>
- Status upstream: tidak maintained; build guide tersedia untuk build privat.
- Jalur ini lebih “bersih” secara lisensi (AOSP/LineageOS), tetapi personal:
  siapa pun yang memakainya menanggung build, bug, dan update-nya sendiri.
- Kelemahan khas yang dicatat wiki: IMS/VoLTE dan penilaian integritas device
  (quirk halaman device harus dibaca sebelum memutuskan).

## Yang benar-benar dilakukan proyek ini untuk S9+

1. Dokumentasi & matriks di atas (fakta ditulis ulang dengan kata-kata sendiri).
2. `scripts/preflight-s9plus.sh` — read-only: membaca model/build/bootloader
   state/baterai lewat ADB, lalu memutuskan `LANJUT-Riset` vs `STOP`.
   Script ini **menolak** argumen apply/flash/unlock apa pun.
3. `TEST-CHECKLIST.md` — rencana uji yang harus lolos sebelum siapa pun
   menyebut track ini “bekerja” di model tertentu.
4. Snapshot data (`tools/s9plus_snapshot.json`) yang dapat diperbarui dengan
   `tools/scrape_s9plus.py`.
5. **Toolkit rescue** di [`recovery/`](recovery/README.md): detektor USB/ADB
   read-only (`detect-dead-device.sh`, kelas `ADB_ONLINE` /
   `USB_ENUMERATED` / `NO_USB_DETECTED`), pemeriksa nama paket firmware stok
   (`check-stock-package.sh`, menolak model beda & downgrade bit), panduan
   pemulihan bertahap + `RESCUE-LOG.md`. Toolkit ini **tidak** me-flash apa pun;
   HP tanpa enumerasi USB dan tanpa layar adalah kasus board-level.

Tidak ada: ROM zip, TWRP, patch, script flashing, mirror firmware,
atau klaim kompatibilitas Play Integrity/Knox.

## Risiko khusus S9+ (selain risiko umum custom ROM)

- **Umur hardware:** baterai 2018 hampir pasti sudah menurun; backlight,
  storage UFS, dan tombol fisik berisiko gagal di tengah flashing panjang.
- **Repartition:** installer UN1CA mempartisi ulang pada instalasi pertama.
  Salah langkah = data hilang dan recovery bisa rumit tanpa firmware stok
  yang cocok dan **bit bootloader yang tidak lebih rendah** dari yang terpasang.
- **EFS/IMEI & modem:** backup keduanya wajib sebelum repartition; tanpanya
  sinyal/VoLTE bisa hilang permanen.
- **Knox:** unlock bootloader Exynos tetap me-trip e-fuse Knox. Samsung Pay/
  Secure Folder tidak kembali hanya dengan kembali ke stok.
- **Snapdragon terkunci:** banyak varian Snapdragon AS tidak bisa unlock
  bootloader secara resmi. Jangan mengikuti tutorial unlock varian lain —
  dan jangan membayar “jasa unlock” tanpa bukti metode yang sah untuk
  model persis Anda.
- **Sideloading kepercayaan:** zip ROM dari Telegram/forum bukan source.
  Proyek ini hanya menunjuk ke repo upstream yang kodenya dapat dibaca —
  keputusan menjalankan build pihak ketiga tetap risiko pengguna.

## Cara memakai folder ini dengan aman

```bash
# 1) Sambungkan S9+ (USB debugging aktif), lalu preflight read-only:
./scripts/preflight-s9plus.sh

# 2) Jika STOP untuk varian Anda — berhenti. Jangan memaksa.
# 3) Jika LANJUT-Riset — lanjutkan membaca TEST-CHECKLIST.md dan,
#    untuk build apa pun, ikuti dokumentasi upstream terkini.
```

Arti hasil preflight:

- `LANJUT-Riset`: model terdeteksi sebagai kandidat Exynos `star2lte`.
  Ini **bukan** izin flashing — hanya izin membaca checklist.
- `STOP`: model/SoC tidak cocok, bootloader masih terkunci, baterai rendah,
  atau ADB tidak terbaca. Perbaiki penyebabnya di sumber resmi, bukan dengan
  mem-flash apa pun.
