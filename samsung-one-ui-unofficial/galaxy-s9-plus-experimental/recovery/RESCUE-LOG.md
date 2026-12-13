# RESCUE-LOG — Galaxy S9+ mati total (salah ROM)

Isi satu salinan per insiden. **Redaksi:** jangan bagikan IMEI penuh,
serial number, atau token akun secara publik — cukup 4 digit terakhir bila perlu.

```text
Tanggal insiden:        ______
Model persis (stiker):  SM-G965__   (F / FD / N / U / U1 / W / 9650)
CSC asal (bila ingat):  ______
ROM yang salah pasang:  nama file: ______________  sumber: ______________
Layar terakhir:         [ ] gelap total  [ ] logo bootloop  [ ] Download Mode  [ ] recovery  [ ] lain: ______

Tahap 1 force restart (Vol Bawah + Power):
  hasil: [ ] logo  [ ] getar saja  [ ] tidak ada respons

Tahap 2 charging + deteksi (tiap percobaan dicatat):
  durasi charge: ____ menit   kabel/port: ______________
  detect-dead-device.sh -> CLASS: ______________
  Device Manager (Windows, bila dipakai): ______________

Tahap 3 Download Mode (Vol Bawah + Bixby + Power):
  hasil: [ ] layar biru masuk  [ ] tidak muncul
  teks product name / bit di layar: ______________

Tahap 4 stock rescue (hanya bila Download Mode masuk):
  firmware stok dipakai: model ____________ CSC ____________ bit ______
  check-stock-package.sh -> [ ] READY-TO-VERIFY-MANUALLY  [ ] STOP (alasan: ______)
  pilihan CSC: [ ] CSC (wipe)  [ ] HOME_CSC
  hasil Odin: ______________
  boot pertama setelah rescue: [ ] normal  [ ] gagal: ______________

Tahap 5 (bila tidak ada USB/layar):
  [ ] dirujuk ke teknisi board-level   tanggal/rujukan: ______________
  catatan teknisi: ______________

Kesimpulan akhir:
  [ ] pulih ke stok   [ ] pulih sebagian: ______________   [ ] board-level/penutup: ______________
```
