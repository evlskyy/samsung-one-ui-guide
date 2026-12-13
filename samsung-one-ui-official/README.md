# Samsung One UI Official — Galaxy A55 5G (SM-A556E/DS)

Backup via terminal, lalu update resmi yang aman: One UI 7 → One UI 8 → One UI 9.
Versi bahasa Indonesia. Istilah produk Samsung adalah milik Samsung Electronics;
proyek ini adalah panduan komunitas independen, bukan produk/resmi Samsung.

> **Status data (13 Des 2026):** SM-A556E mulai menerima **One UI 9 (Android 17)**
> secara resmi pada 25 Okt 2026, build awal `A556EXXUIEZJ1`. Snapshot lengkap ada di
> [`../tools/firmware_snapshot.json`](../tools/firmware_snapshot.json).
> Beberapa CSC Chile (`CHE, CHL, CHO, CHT, CHX`) pada snapshot 11 Des 2026 masih
> di build Android 16 `A556EXXSIDZI3` — itu keterlambatan region/CSC, bukan
> “model tidak didukung”.

## 1. Siapkan terminal

Aktifkan di HP: **Settings → About phone → Software information → ketuk
Build number 7×**, lalu **Settings → Developer options → USB debugging**.
Colokkan kabel USB, pilih **File transfer**, dan terima prompt otorisasi ADB di HP.

Pasang Android platform-tools (di distribusi Linux: paket `android-tools`/`adb`
tergantung distro), lalu verifikasi:

```bash
adb version
adb devices -l        # harus muncul serial dengan state "device"
                      # target: product:a55x (atau serupa), model:SM_A556E
```

Windows (PowerShell) & macOS memakai perintah `adb` yang sama setelah
platform-tools terpasang. Jalur checksum berbeda; lihat `../site/index.html`.

## 2. Inventaris device (read-only)

```bash
./scripts/check-device.sh
# atau manual:
adb shell getprop ro.product.model
adb shell getprop ro.build.display.id
adb shell getprop ro.build.version.security_patch
adb shell getprop | grep -i csc
```

Catat **model persis** (`SM-A556E`), **build**, dan **CSC**. Ketiganya menentukan
firmware mana yang sah. Nama pemasaran (“Galaxy A55”) saja tidak cukup.

## 3. Backup via terminal

Cara cepat (dry-run dulu, lalu eksekusi):

```bash
./scripts/backup-device.sh              # dry-run: hanya menampilkan rencana
./scripts/backup-device.sh --execute    # menarik folder media via adb pull
```

Manual, setara dengan script:

```bash
mkdir -p backup-a55/DCIM backup-a55/Pictures backup-a55/Download
mkdir -p backup-a55/Documents backup-a55/Music backup-a55/Movies
adb pull /sdcard/DCIM       backup-a55/DCIM
adb pull /sdcard/Pictures   backup-a55/Pictures
adb pull /sdcard/Download   backup-a55/Download
adb pull /sdcard/Documents  backup-a55/Documents
adb pull /sdcard/Music      backup-a55/Music
adb pull /sdcard/Movies     backup-a55/Movies
adb shell pm list packages -f > backup-a55/packages.txt
```

Verifikasi integritas (Linux/macOS):

```bash
cd backup-a55 && sha256sum -c SHA256SUMS.txt   # dibuat oleh script saat --execute
find . -type f | wc -l                          # jumlah file vs di HP
```

Windows PowerShell: `Get-FileHash .\file.jpg -Algorithm SHA256`.

### Yang TIDAK ter-backup oleh `adb pull`

| Data | Cara cadangan yang benar |
|---|---|
| Foto/video/file user `/sdcard/*` | `adb pull` di atas ✔ |
| Data privat aplikasi (`/data/data/...`) | Tidak bisa tanpa root. Pakai backup in-app / Smart Switch PC |
| SMS/MMS, riwayat panggilan | Smart Switch / ekspor in-app; akses database via ADB dibatasi Android modern |
| Kode 2FA authenticator | Ekspor dari aplikasi authenticator **sebelum** update; jangan andalkan backup file |
| Chat WhatsApp/media app | Backup in-app (Drive/lokal ter-enkripsi + kunci) |
| EFS/IMEI (partisi modem) | Jangan disentuh. Di jalur resmi partisi ini tidak perlu di-backup manual |

`adb backup` **sengaja tidak dipakai**: sudah deprecated di Android modern,
hasilnya tidak lengkap, dan banyak aplikasi menolak di-backup secara diam-diam.
Jadikan **dua lapis**: (1) terminal `adb pull` ini untuk media file,
(2) Smart Switch PC **atau** Google One untuk data aplikasi/sistem.

Uji hasil backup: buka beberapa foto/video dari folder backup di komputer,
putar satu video, dan pastikan `SHA256SUMS.txt` terverifikasi **sebelum**
menyentuh update.

## 4. Syarat sebelum update

- Baterai ≥ 50% atau terhubung charger.
- Ruang kosong lega (update besar A55 berukuran sekitar 1,9–2,2 GB unduhan;
  sisakan ruang jauh lebih besar untuk proses).
- Backup sudah terverifikasi (langkah 3).
- Wi-Fi stabil; matikan VPN/proksi yang mengganggu koneksi ke server Samsung.
- Catat PIN/password, kunci enkripsi backup chat, dan kode authenticator.

## 5. Update resmi via OTA (jalur utama)

1. **Settings → Software update → Download and install** (nama menu bisa sedikit
   berbeda per versi One UI).
2. Unduh, lalu **Restart now**. Jangan matikan daya selama instalasi.
3. Setelah restart, biarkan optimasi aplikasi selesai dan HP terhubung charger
   beberapa menit pertama.
4. Verifikasi: **Settings → About phone → Software information** —
   versi Android/One UI dan patch keamanan harus sesuai build target.

Urutan historis A55: One UI 6.1 (Android 14, bawaan) → **One UI 7 (Android 15)** →
**One UI 8 (Android 16)** → **One UI 9 (Android 17)**. Samsung menjanjikan
4× upgrade OS besar untuk A55, jadi One UI 9 adalah upgrade besar ke-3;
masih ada satu lompatan OS lagi yang dijanjikan (One UI 10) dan patch keamanan
± sampai Feb 2029.

## 6. Kalau update belum muncul

Peluncuran dilakukan bertahap per **CSC/region dan operator**, bisa berbeda
minggu antarnegara. Langkah aman, urut dari risiko terendah:

1. Ketuk **Download and install** manual sekali lagi; pastikan tanggal/HP online.
2. Cek CSC & build saat ini dengan `check-device.sh`, bandingkan ke
   `../tools/firmware_snapshot.json`. Contoh: CSC Chile di atas masih tertinggal
   pada snapshot Des 2026 → memang belum tersedia resmi untuk CSC itu.
3. Tunggu jendela rilis CSC tersebut. Ini jalur paling aman.
4. Opsi manual-resmi (lanjutan): unduh **firmware resmi SM-A556E** untuk CSC
   target dari server Samsung (mis. dengan
   [`samloader`](https://github.com/topjohnwu/samloader-rs-release):
   `samloader download -m SM-A556E -r XID` untuk Indonesia `XID`), verifikasi,
   lalu flash dengan **Odin (Windows)** memakai file `BL/AP/CP/CSC` yang cocok.
   - `HOME_CSC` ≈ mempertahankan data; `CSC` biasa ≈ wipe. Keduanya **tidak
     bergaransi** tidak menghapus data — backup tetap wajib.
   - Ganti CSC dapat mengubah fitur operator/VoLTE dan jalur OTA berikutnya.
   - **Bootloader bit tidak bisa turun**: begitu naik bit (mis. build Nov 2026
     bit 19), firmware bit lebih rendah akan ditolak/gagal. Jangan downgrade.
   - Di Linux tidak ada Odin resmi Samsung; flashing manual disarankan lewat
     Odin di Windows. Jangan pakai tool flashing tidak dikenal dari tutorial acak.

## 7. Troubleshooting singkat

| Gejala | Tindakan aman |
|---|---|
| `adb devices` kosong/unauthorized | Aktifkan USB debugging, cabut-colok, terima prompt di HP, ganti kabel/port |
| `adb pull` error permission | Itu batasan Android (/data). Pindah ke Smart Switch/in-app export |
| Update OTA lama tidak muncul | Cek CSC+build; kemungkinan memang belum dirilis untuk CSC itu |
| Gagal flashing manual | Putuskan dengan aman, jangan cabut di tengah; foto pesan error Odin/Download mode, cari padanan model+CSC persis sebelum mencoba lagi |
| Setelah update aplikasi tertentu crash | Hapus cache aplikasi tersebut, restart, perbarui aplikasi; data user tidak perlu dihapus dulu |

## Sumber data

- Firma publik SM-A556E (metadata build/CSC): <https://firmwareindex.com/samsung/sm-a556e/>
- Catatan rilis resmi Samsung per CSC: <https://doc.samsungmobile.com/SM-A556E/>
- Artikel rilis One UI 9 A55: SamMobile, 21 Okt 2026.

Periksa ulang ketiga sumber itu pada hari-H — tanggal/build di panduan ini
adalah snapshot, bukan jaminan ketersediaan di CSC Anda.
