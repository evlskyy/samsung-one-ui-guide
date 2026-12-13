# RESEARCH-CHECKLIST — Jalur Unofficial (U3)

Semua item harus dicentang dengan bukti (catatan/log) sebelum prototipe pertama.
Lembar ini sengaja di-commit sebagai dokumen; isinya tidak mengizinkan flashing.

## Identitas & kelayakan
- [ ] Model terverifikasi `SM-A556E` via `adb shell getprop ro.product.model`
- [ ] CSC & build saat ini tercatat (`tools/firmware_snapshot.json` dibandingkan)
- [ ] Alasan tertulis mengapa U1 (tunggu resmi) dan U2 (firmware resmi CSC lain) tidak cukup
- [ ] Bit bootloader saat ini tercatat; rencana “tidak downgrade” disepakati

## Keselamatan data & device
- [ ] Backup terminal (`adb pull`) selesai + `SHA256SUMS.txt` terverifikasi
- [ ] Backup kedua (Smart Switch / in-app) selesai dan diuji buka
- [ ] 2FA/authenticator & kunci backup chat sudah diekspor/diamankan terpisah
- [ ] Device uji adalah unit sekunder, bukan HP utama; charger & kabel stabil tersedia

## Konsekuensi yang diterima tertulis
- [ ] Knox trip permanen dipahami (Samsung Pay/Pass + Secure Folder tidak dijamin kembali)
- [ ] Play Integrity tidak dijamin; aplikasi bank/e-wallet dapat menolak jalan
- [ ] Garansi dapat hangus untuk kerusakan terkait modifikasi
- [ ] Tidak ada dukungan OTA Samsung; update manual & bug ditanggung pengguna

## Sumber front — yang harus ada sebelum build apa pun
- [ ] Device tree `a55x` dengan lisensi jelas dan maintainer aktif
- [ ] Kernel Exynos 1480 yang cocok dengan vendor blob One UI 9
- [ ] Daftar fitur yang diketahui belum bekerja (VoLTE/kamera/sensor/dll.)
- [ ] Cara build reproducible dari source (bukan zip hasil porting anonim)
- [ ] Rencana rollback ke firmware stok resmi SM-A556E pada bit yang sama

## Gerbang prototipe
- [ ] `./scripts/preflight-check.sh` lolos (read-only)
- [ ] Rencana uji tertulis: boot pertama, panggilan/VoLTE, kamera, sensor, sleep/wake
- [ ] Log pengujian dipublikasikan di repo sebelum klaim “berhasil” apa pun
