# Rescue Guide — Galaxy S9+ mati total setelah salah update ROM

Panduan pemulihan bertahap untuk S9+ yang tidak menyala setelah flashing ROM
yang salah. Ini **bukan** script flashing otomatis. Urutannya sengaja dari
yang paling tidak merusak ke yang paling berat, dan setiap tahap berhenti
hanya berdasarkan bukti yang terlihat (`detect-dead-device.sh` +
layar HP), bukan tebakan.

> Ingat batas kerasnya: **HP yang sama sekali tidak muncul di USB dan tidak
> menampilkan apa pun setelah force restart + charging + Download Mode
> adalah kasus hard-brick/hardware** (bootloader storage, PMIC, baterai,
> UFS, motherboard). Tidak ada script di komputer yang bisa menghidupkan
> board yang tidak menyala itu — bagian itu pekerjaan teknisi board-level
> (mis. JTAG/UFI/ISP) atau penggantian komponen. Panduan ini membantu Anda
> membuktikan Anda berada di kasus itu, bukan mengarang sebaliknya.

## Kasus acuan: ROM port One UI 8 tak teridentifikasi → crash/panas/restart → mati

Pola yang didokumentasikan di sini: perangkat sempat menjalankan ROM
unofficial One UI 8 yang filename/sumbernya kini tidak diketahui, lalu
muncul crash aplikasi, perangkat sangat panas, restart sendiri, dan
akhirnya mati total.

Keputusan teknis untuk pola ini:

1. **Jangan memasang ulang “ROM One UI 8 sejenis”.** Tanpa nama file,
   sumber, dan build yang persis sama, rollback ke konfigurasi yang sama
   tidak dapat direproduksi — dan konfigurasi itulah yang menunjukkan
   gejala panas/crash.
2. **Jangan transplantasi firmware One UI 9 A55.** Firmware resmi
   `SM-A556E` (codename `a55x`, Exynos 1480) memakai SoC, bootloader,
   partisi, dan tanda tangan yang berbeda dari S9+ (`star2lte`/Snapdragon).
   Yang dapat dipertimbangkan nanti hanyalah port yang sejak awal ditulis
   untuk `star2lte`, misalnya track UN1CA Exynos 9810 — bukan file A55.
3. **Selamatkan ke stok dulu (Tahap 4), bila Download Mode masuk.**
   Kemudian uji termal di stok: idle 10 menit, panggilan 5 menit, dan
   pemakaian normal 24–48 jam. Bila di stok pun panas berlebih/restart
   sendiri, penyebab dominannya hardware/baterai/thermal (baterai tua
   2018, pasta termal kering, beban latar), bukan ROM — servis dulu,
   jangan menimpa masalah hardware dengan ROM baru.
4. **Barcode termal pada port lama bukan bukti port One UI 9 akan dingin.**
   Branch One UI 9 upstream masih WIP; profil termal firmware basis yang
   ditulis untuk chipset yang jauh lebih baru tidak otomatis aman
   di Exynos 9810 berumur. Eksperimen termal hanya di device sekunder,
   dengan perhatian khusus pada suhu idle dan saat panggilan (bagian uji
   termal `../TEST-CHECKLIST.md`).

## Tahap 0 — Stop dan catat (5 menit, jangan lewati)

- Berhenti mencoba ROM/firmware lain. Setiap percobaan buta menaikkan risiko.
- Tulis: model persis dari stiker belakang/kotak (mis. `SM-G965F`),
  nama file ROM yang salah pasang bila ingat, dan apa layar terakhir yang muncul.
- **Keselamatan baterai:** bila bodi terasa menggelembung, panas ekstrem saat
  tidak diisi, atau bau menyengat — cabut, jangan di-charge, jangan dipaksa.
  Baterai lithium kembung adalah bahaya fisik, bukan masalah software.
- Siapkan: kabel USB data yang dikenal baik, charger, port USB langsung
  (bukan hub), dan komputer. Di Windows, siapkan juga Samsung USB driver + Odin
  untuk tahap Download Mode nanti.

## Tahap 1 — Force restart

1. Lepas kabel. Tahan **Volume Down + Power** bersamaan sampai logo muncul
   atau HP bergetar/mati-nyala. (Cara resmi Samsung untuk force restart.)
2. Bila muncul logo lalu mati lagi / bootloop: catat persis polanya, lanjut Tahap 3.
3. Bila tidak ada respons sama sekali: lanjut Tahap 2.

## Tahap 2 — Charging + deteksi USB

1. Charge minimal 30 menit dengan charger+kabel yang dikenal baik, langsung ke port USB komputer juga dicoba bergantian.
2. Setiap selesai percobaan, jalankan detector (Linux/macOS):

```bash
./scripts/detect-dead-device.sh
```

Hasil yang mungkin dan artinya:

| Kelas | Arti | Lanjut ke |
|---|---|---|
| `ADB_ONLINE` | Android sebenarnya hidup dan ADB terotorisasi | Berhenti rescue — pakai `../scripts/preflight-s9plus.sh`, ini bukan mati total |
| `USB_ENUMERATED` | Komputer melihat device Samsung (biasanya Download Mode / boot state) | Tahap 3 / 4 |
| `ADB_UNAUTHORIZED`/`OFFLINE` | Plumbing USB ada, sesi ADB tidak usable | Samakan dengan layar HP; bila boot normal, terima prompt ADB di layar |
| `NO_USB_DETECTED` | Tidak terlihat apa pun di komputer | Ulangi Tahap 1–2 sekali dengan kabel/port/charger lain, lalu Tahap 3. Bila tetap kosong: Tahap 5 |

Di Windows tanpa `lsusb`: buka Device Manager saat kabel tercolok — cari
entri Samsung/`Gadget Serial`/`unknown device` baru yang muncul-hilang saat
kabel dicabut-pasang. Itu bukti enumerasi USB yang sama.

## Tahap 3 — Download Mode (jendela rescue software)

1. Matikan HP (force restart seperti Tahap 1 bila perlu).
2. Tahan **Volume Down + Bixby + Power** sampai layar peringatan biru muncul,
   lalu lepas. Tekan **Volume Up** untuk masuk mode unduh.
   (Kombo ini sama dengan yang didokumentasikan wiki LineageOS `star2lte`.)
3. **Bila layar biru muncul:** HP masih punya jalur rescue software. Jangan
   langsung flash — lanjut Tahap 4.
4. **Bila tetap gelap:** lanjut Tahap 5. Mengulang kombo belasan kali tidak
   mengubah kelas kasusnya.

Keluar dari Download Mode tanpa flashing: tahan **Volume Down + Volume Up**
±7–10 detik sampai restart.

## Tahap 4 — Rescue dengan firmware STOCK resmi yang persis cocok

Hanya bila Download Mode bisa masuk. Tujuannya mengembalikan sistem ke
stok resmi, bukan ROM lain.

1. Tentukan model persis dan CSC dari: stiker/kotak HP, catatan Tahap 0,
   atau teks di layar Download Mode (product name). Jangan menebak dari
   nama file ROM yang salah kemarin.
2. Unduh firmware **stok resmi model yang sama** (mis. `SM-G965F`) dari
   sumber firmware Samsung yang tepercaya. Periksa nama file paketnya:

```bash
EXPECTED_MODEL=SM-G965F CURRENT_BIT=<bit-di-Download-Mode> \
  ./scripts/check-stock-package.sh /path/ke/folder-firmware
```

   Script ini hanya membaca nama file dan menolak dua kesalahan fatal:
   token model beda (mis. G965U di HP G965F) dan bit paket lebih rendah
   dari bit terpasang. Status `READY-TO-VERIFY-MANUALLY` tetap bukan
   izin flash — cocokkan CSC dan integritas file sendiri.
3. Di **Windows + Odin**: masukkan `BL/AP/CP/CSC` ke slot yang sama.
   Untuk HP yang sistemnya sudah korup total, `CSC` biasa (bukan
   `HOME_CSC`) adalah pilihan bersih — **data hilang, terima itu**.
   Jangan centang repartition kecuali paket Anda menyertakan `.pit`
   yang persis untuk model tersebut dan Anda paham akibatnya.
4. Jangan cabut kabel/loader di tengah proses. Bila Odin gagal di tengah,
   foto pesan errornya dan berhenti — diagnosa dari kegagalan itu,
   jangan mengganti file acak.
5. Setelah sukses, boot pertama bisa beberapa menit. Verifikasi model/CSC/
   build di sistem yang pulih, baru pasang ulang data dari backup.

Varian Snapdragon: langkah Tahap 4 dengan firmware stok resmi model persis
tetap berlaku bila Download Mode masuk; yang **tidak** berlaku adalah
segala build/custom recovery Exynos dari folder eksperimental ini.

## Tahap 5 — Tidak ada USB, tidak ada layar: hard-brick/hardware

Bila setelah Tahap 1–3 berurutan hasilnya tetap `NO_USB_DETECTED` dan layar
selalu gelap, berhenti di software. Kemungkinan teknisnya:

- Baterai mati total/kehilangan tegangan yang tidak bisa dipulihkan charger biasa
- PMIC/power path bermasalah
- Bootloader terkorup sampai tidak ada kode yang enumerate USB
  (hard brick sejati) — pemulihan board-level (JTAG/UFI/ISP) bervariasi
  per teknisi dan tidak selalu mungkin di Exynos
- Storage UFS gagal

Yang bisa dilakukan di level ini: teknisi board-level dengan alat tersebut,
atau penggantian mesin/board. Klaim “unlock service via software” untuk
kondisi tanpa enumerasi USB apa pun harus dianggap tidak masuk akal
secara teknis — komputer bahkan tidak melihat device-nya.

## Tahap 6 — Agar tidak terulang

- Backup EFS/modem + firmware stok resmi model+CSC+bit tercatat **sebelum**
  eksperimen ROM apa pun (lihat `../TEST-CHECKLIST.md` bagian 1).
- Satu percobaan dalam satu waktu, di device sekunder, dengan colokan
  stabil — bukan di HP yang sedang dibutuhkan.
- Simpan log `RESCUE-LOG.md` dari folder ini untuk setiap percobaan.
