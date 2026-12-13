# Samsung One UI Unofficial — Riset Eksperimental (SM-A556E/DS)

Folder ini adalah **rancangan riset**, bukan patch yang bisa di-flash.
Belum ada binary, script flashing, atau “bypass sekali klik” di sini —
sengaja. Tujuannya: mendokumentasikan jalur tidak-resmi secara jujur,
dengan gerbang keselamatan, untuk kasus yang **benar-benar** tidak
tercover jalur resmi.

> **Status:** R&D / BELUM TERUJI DI DEVICE. Jangan jadikan folder ini
> sumber firmware. Folder ini dipublikasikan sebagai riset/dokumentasi
> saja di v0.1.0 — tanpa ROM, patch, atau script flashing.

## Track device dalam folder ini

| Track | Device | Status |
|---|---|---|
| A55 (dokumen ini) | Galaxy A55 5G SM-A556E/DS | Sudah resmi ke One UI 9; folder ini membahas CSC yang tertinggal |
| [`galaxy-s9-plus-experimental/`](galaxy-s9-plus-experimental/README.md) | Galaxy S9+ Exynos SM-G965F/FD/N (`star2lte`) | **Experimental/WIP upstream** — Snapdragon tidak didukung |

## Koreksi premis (penting)

Data publik per 13 Des 2026 menunjukkan **SM-A556E didukung resmi ke
One UI 9 (Android 17)**:

- One UI 9 mulai 25 Okt 2026, build `A556EXXUIEZJ1`.
- Build keamanan berikut: `A556EXXSJEZK2` (25 Nov 2026).
- CSC yang pada snapshot 11 Des 2026 masih tertinggal: `CHE, CHL, CHO, CHT, CHX`
  (Chile) — masih di `A556EXXSIDZI3` (Android 16).

Jadi “tidak support One UI 9” pada praktiknya biasanya berarti salah satu:

1. **CSC/region-nya belum kebagian** (bertahap), atau
2. **HP-nya bukan SM-A556E** (varian A556B/A556S/A5560 berbeda firmware), atau
3. OTA-nya terlewat/rusak karena modifikasi sebelumnya.

Ketiganya punya obat berbeda. Mem-flash custom ROM adalah obat terakhir,
bukan yang pertama.

## Hierarki jalur (dari risiko terendah)

### Jalur U1 — Tunggu CSC resmi  *(disarankan)*
Tidak ada modifikasi. Cek CSC+build, tunggu jendela rilis CSC.
Keamanan & garansi utuh.

### Jalur U2 — Firmware resmi SM-A556E CSC lain  *(masih “resmi”, tapi manual)*
Memasang build **Samsung resmi untuk model yang sama** (SM-A556E) dari CSC
yang sudah menerima One UI 9. Ini bukan tambalan/custom ROM dan bukan
“bypass” dalam arti exploit — ini flashing firmware resmi lintas-CSC.

Risiko U2: fitur operator/VoLTE bisa berubah, `CSC` biasa me-wipe data,
jalur OTA berikutnya mengikuti CSC baru, dan bit bootloader tidak bisa
turun. Detailnya ada di folder *Official*, bagian 6. Anggap ini milik
folder Official, bukan pencapaian folder Unofficial.

### Jalur U3 — Custom ROM / port komunitas  *(eksperimental, risiko tinggi)*
Hanya masuk akal jika **tidak ada** firmware resmi SM-A556E untuk kebutuhan
pengguna (bukan sekadar CSC tertinggal beberapa minggu).

Fakta teknis yang tidak bisa dihindari:

- Bootloader A55 yang terkunci hanya menerima image **bertanda tangan
  Samsung** (dm-verity/AVB). Custom build butuh **unlock bootloader**.
- Unlock bootloader Samsung **me-trip Knox secara permanen** (e-fuse).
  Konsekuensi umumnya: Samsung Pay/Pass, Secure Folder, dan jaminan
  garansi terkait board bisa hilang **tidak bisa kembali**, walau kembali
  ke firmware stok.
- ROM port butuh device tree `a55x`, kernel Exynos 1480, vendor blob yang
  cocok, dan penyesuaian SELinux. Memalsukan `build.prop`/versi di OTA
  tidak membuat ROM port bekerja — updater resmi memeriksa model, CSC,
  tanda tangan, dan bit bootloader.
- Play Integrity/keamanan perbankan umumnya gagal di ROM custom;
  kamera, VoLTE/5G, fingerprint, dan pembayaran bisa tidak sempurna.
- Update berikutnya bersifat manual dari pengembang ROM, bukan Samsung.

Karena itu proyek ini **tidak** menyertakan file patch, port, atau script
flashing U3. Yang disediakan hanya gerbang riset (`scripts/preflight-check.sh`
bersifat read-only dan menolak mode apply) serta checklist di bawah.

## Yang TIDAK akan dilakukan proyek ini

- Tidak meng-host/move firmware Samsung (could be redistribusi tertutup).
  Arahkan pengguna unduh dari server Samsung/sumber resmi.
- Tidak menyediakan bypass FRP, pembobolan akun, atau cara mengelabui
  operator/pembayaran.
- Tidak mengklaim lolos Play Integrity, Knox, atau sertifikasi apa pun.
- Tidak menyalin source/assets One UI Samsung. “Replica” di proyek ini
  hanya berarti clean-room: perilaku UI ditiru polanya, kode dan tulisan
  dibuat baru (lihat folder `design/`).

## Kapan U3 layak dibuka sebagai pekerjaan nyata

Semua harus “ya” sebelum satu byte pun di-flash ke device utama:

- [ ] Model terbukti persis `SM-A556E` (bukan A556B/S/0) via `getprop`.
- [ ] Jalur U1 tidak tersedia **dan** U2 ditolak secara sadar dengan alasan tertulis.
- [ ] Device adalah unit sekunder/sacrificial, bukan HP utama.
- [ ] Backup ganda terverifikasi (terminal + Smart Switch/in-app).
- [ ] Pemilik menerima Knox trip permanen dan hilangnya Samsung Pay/Secure Folder.
- [ ] Ada source ROM (device tree/kernel/vendor) yang lisensinya cocok dan
      dapat di-build reproducible — bukan zip port anonim dari forum.
- [ ] Rencana rollback ke stok resmi untuk **bit yang sama** sudah ditulis.

## Riset lanjutan (belum dikerjakan)

1. Inventaris partisi & perbedaan antar-build One UI 8 → 9 untuk `a55x`
   (hanya metadata publik; bukan ekstraksi firmware tertutup untuk didistribusikan).
2. Matriks CSC: kapan tiap CSC berpindah dari One UI 8 ke 9 (data:
   `../tools/firmware_snapshot.json`, diperbarui dengan `../tools/scrape_sm_a556e.py`).
3. Penilaian kelayakan maintainer: apakah ada device tree AOSP untuk A55
   yang aktif, dan apa saja yang belum bekerja (VoLTE, kamera, dll.).
4. Jika (dan hanya jika) ketiganya selesai: prototipe di device sacrificial,
   dengan log pengujian publik sebelum kode flashing apa pun ditambahkan.
