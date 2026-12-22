# Pengambilan data sekunder Cikarang

## Perbaikan dataset

Dataset aktif menggunakan objek industri/logistik dan jalan sekitar Jababeka di Cikarang. Data Roma dan hasil auditnya telah dihapus sesuai keputusan pengguna karena tidak digunakan untuk penelitian ini.

Cakupan awal: bbox selatan -6.34, barat 107.10, utara -6.26, timur 107.19 (WGS84). Ini adalah kotak eksplorasi, bukan batas administratif Cikarang atau batas resmi kawasan Jababeka. Wilayah di luar kotak tidak dinilai; cakupan dapat diperluas jika konektivitas memerlukannya.

## Kueri

1. `01_kandidat_lokasi.overpassql`: kandidat bangunan gudang, objek/area industri, pabrik, kantor logistik, dan grosir.
2. `02_jaringan_jalan.overpassql`: jalan calon jaringan kendaraan, node penyusun geometri, dan relasi larangan belok yang terkait.

Tag OSM tidak otomatis membuktikan fungsi operasional terbaru. Area industri tidak identik dengan satu gudang. Kandidat tanpa nama atau operator memerlukan penelusuran lebih lanjut. Titik `center` poligon hanya penanda lokasi geometris dan bukan pintu masuk; titik akses harus ditentukan sebelum routing.

Jalan diunduh tanpa membuang tag akses agar informasi asli tetap utuh. Tahap penyusunan Edges harus menilai `access`, `vehicle`, `motor_vehicle`, `hgv`, `oneway`, `junction`, batas kendaraan, akses bersyarat, dan relasi larangan belok. Tidak semua jalan yang diunduh boleh dilalui kendaraan distribusi. Tidak adanya tag pembatas juga bukan jaminan akses di lapangan.

Panjang akan dihitung dengan menjumlahkan segmen geometri sepanjang jalan, bukan menghubungkan koordinat fasilitas dengan garis lurus. Sisi graf dibentuk melalui ID node jalan yang sama; persilangan visual belum tentu simpang, terutama pada jembatan atau terowongan. Jaringan lokal tidak otomatis mengikuti asumsi dua arah pada contoh dosen. Asumsi dua arah harus dinyatakan sebagai penyederhanaan jika dipakai; hasil rute nyata harus menghormati pembatasan yang relevan.

## Menjalankan dengan R

```r
source("Kode/02_ambil_data_cikarang.R")
```

Diperlukan paket `jsonlite`, `curl`, dan koneksi internet. Skrip memakai POST, memvalidasi respons JSON, menolak data kosong atau respons Overpass yang memiliki `remark`, dan menyimpan metadata serta checksum MD5. File JSON yang sudah ada tidak diunduh ulang. Untuk snapshot baru, gunakan salinan folder proyek atau arsipkan snapshot sebelumnya terlebih dahulu.

Jika server utama gagal, server alternatif yang tercantum dalam dokumentasi OSM dapat ditentukan sebelum menjalankan skrip:

```r
Sys.setenv(OVERPASS_ENDPOINT = "https://overpass.private.coffee/api/interpreter")
source("Kode/02_ambil_data_cikarang.R")
```

Server alternatif juga dapat mengalami gangguan. Respons HTML/XML kesalahan bukan dataset dan tidak boleh dipakai sebagai hasil.

## Alternatif menggunakan Overpass Turbo

1. Buka https://overpass-turbo.eu/.
2. Salin isi kueri pertama, jalankan, lalu pilih Export > raw data. Simpan sebagai `01_kandidat_lokasi.json` di folder ini.
3. Lakukan hal yang sama untuk kueri kedua dan simpan sebagai `02_jaringan_jalan.json`.
4. Simpan tangkapan layar hasil, catat tanggal/waktu unduh dan server yang digunakan. Jangan hanya mengekspor gambar atau titik jika membutuhkan ID node penyusun jalan.

## Sumber dan keterbatasan

- Data: OpenStreetMap contributors, lisensi ODbL: https://www.openstreetmap.org/copyright
- Dokumentasi Overpass QL: https://wiki.openstreetmap.org/wiki/Overpass_API/Overpass_QL
- Daftar server: https://wiki.openstreetmap.org/wiki/Overpass_API
- Rujukan konteks kawasan: https://jababekaindustrial.com/contact/ (alamat pengelola di Kota Jababeka, Cikarang Timur).

Kueri, tanggal unduh, timestamp basis data, dan sumber wajib dicantumkan dalam laporan. Data ini tidak menyediakan waktu kedatangan/pelayanan untuk Teori Antrian maupun kapasitas unit/hari untuk Maximum Flow. Jumlah lajur atau kelas jalan tidak boleh langsung diperlakukan sebagai kapasitas barang tanpa model dan asumsi teknik yang dijelaskan.
