# Dua pendekatan kapasitas untuk Maximum Flow

## Perbedaan dan rekomendasi ruang lingkup

| Aspek | Armada dan ritase | Kapasitas lalu lintas jalan |
|---|---|---|
| Yang dibatasi | Pengiriman barang oleh armada yang dialokasikan | Arus kendaraan dalam jaringan jalan |
| Satuan alami | Unit muatan/hari | SMP/jam |
| Input pokok | Kendaraan, ritase, muatan, waktu operasi | Tipe/lebar jalan, lajur, arah, hambatan samping, ukuran kota, penyesuaian simpang |
| Contoh rumus | Kendaraan x ritase x muatan | C0 x faktor penyesuaian menurut PKJI |
| Kesesuaian dengan jumlah barang maksimum | Langsung bila unit muatan didefinisikan | Memerlukan konversi tambahan dari kendaraan ke barang |
| Status data Cikarang | Asumsi perencanaan dapat dibuat terbuka | Geometri/parameter lalu lintas belum lengkap untuk perhitungan aktual |

Kedua pendekatan boleh dibahas dalam tugas, tetapi hasilnya tidak dijumlahkan atau dibandingkan sebagai satu satuan. Usulan pengerjaan: model armada menjadi hitungan utama Edmonds-Karp; pedoman jalan menjadi landasan dan analisis batas data. Belum dibuat angka kapasitas jalan aktual karena parameter yang diperlukan belum tersedia.

## Audit jaringan Shortest Path yang sudah ada

Jejak koridor menggunakan 165 way OSM, dengan 1.853 segmen berarah unik. Sebanyak 874 segmen dipakai oleh lebih dari satu koridor. Contoh: AB dan AF sama-sama memakai segmen way 564914941, node 4987743803 ke 6542744343.

Di antara 165 way, tag lanes tersedia pada 90, est_width pada 13, maxspeed pada 9, sedangkan width dan capacity tidak tersedia. lanes:forward/backward juga tidak tersedia. Angka lanes tidak boleh dianggap sebagai kapasitas barang, dan est_width bukan hasil pengukuran lapangan yang telah diverifikasi.

Jika koridor AB/AF diberi kapasitas independen yang sebenarnya berasal dari satu jalan bersama, aliran jalan tersebut bisa dihitung ganda. Karena itu, usulan armada memakai jaringan proses abstrak dan armada khusus per link. Jika kelak memakai model jalan, graf harus mempertahankan segmen dan sumber daya bersama, termasuk kapasitas dua arah bersama pada ruas tak terbagi serta kapasitas simpang yang relevan.

## Model utama yang diusulkan: armada khusus per link

Jaringan proses terdiri atas enam simpul S, A, B, C, D, T. S adalah sumber, T tujuan akhir, dan A-D transit/konsolidasi. Diagram ini bukan peta jalan atau klaim relasi pengiriman aktual perusahaan di Cikarang. Labelnya terpisah dari titik A-H pada Shortest Path.

Satuan adalah **unit muatan standar**, yaitu satu muatan operasi yang belum ditetapkan berat/volumenya. Skenario mengasumsikan satu unit per perjalanan. Jangan menyebutnya ton, TEU, atau jumlah paket tertentu sebelum data muatan tersedia.

Seluruh nilai berikut adalah **asumsi perencanaan untuk ditinjau**, bukan data armada sekunder atau hasil pengamatan. Siklus mencakup perjalanan berangkat, penanganan, kembali, dan persiapan berikutnya. Angka 60/90/120/160 menit membedakan saluran dengan beban siklus pendek hingga panjang, bukan waktu tempuh yang dihitung dari jarak jalan.

Rumus:

`ritase/kendaraan/hari = floor(jam operasi x 60 / menit siklus pulang-pergi)`.

`kapasitas link/hari = kendaraan khusus x ritase/kendaraan/hari x unit muatan/perjalanan`.

| Link | Kendaraan khusus | Jam/hari | Siklus (menit) | Ritase/kendaraan | Muatan/trip | Kapasitas (unit/hari) |
|---|---:|---:|---:|---:|---:|---:|
| S-A | 2 | 8 | 90 | 5 | 1 | 10 |
| S-B | 2 | 8 | 120 | 4 | 1 | 8 |
| A-B | 1 | 8 | 90 | 5 | 1 | 5 |
| A-C | 1 | 8 | 60 | 8 | 1 | 8 |
| B-C | 1 | 8 | 160 | 3 | 1 | 3 |
| B-D | 3 | 8 | 160 | 3 | 1 | 9 |
| C-D | 1 | 8 | 120 | 4 | 1 | 4 |
| C-T | 2 | 8 | 120 | 4 | 1 | 8 |
| D-T | 3 | 8 | 120 | 4 | 1 | 12 |

Contoh manual S-A: `floor(8 x 60/90)=5 ritase`; kapasitas `2 x 5 x 1=10 unit/hari`.

Total alokasi adalah 16 kendaraan khusus, masing-masing hanya melayani linknya. Jika kendaraan sebenarnya dipakai bersama antarrute, model ini perlu kendala armada bersama dan tidak cukup memakai kapasitas link independen. Jam operasi dan muatan bisa disunting pada CSV asumsi; semua kapasitas kemudian dihitung ulang di R.

Arus barang satu arah mengikuti panah. Perjalanan kendaraan kosong saat kembali sudah masuk waktu siklus, sehingga tidak dibuat sebagai aliran barang balik. Tidak ada kehilangan barang, permintaan tujuan diasumsikan cukup, fasilitas transit tidak menambah batas kapasitas lain, dan stok transit dapat digunakan untuk menyeimbangkan aliran. Ini model throughput statis per hari, bukan jadwal yang membuktikan semua muatan melewati seluruh tahap pada hari kalender yang sama. Kendala jadwal, travel time, persediaan, dan simpang tidak dimodelkan pada hitungan dasar.

## Pendekatan pendukung: kapasitas jalan

Pedoman resmi: Direktorat Jenderal Bina Marga, *09/P/BM/2023 Pedoman Kapasitas Jalan Indonesia*:

https://binamarga.pu.go.id/index.php/nspk/detail/09pbm2023-pedoman-kapasitas-jalan-indonesia-

https://binamarga.pu.go.id/uploads/files/1942/09pbm2023-pedoman-kapasitas-jalan-indonesia-.pdf

Kapasitas jalan memerlukan faktor penyesuaian, dan perlakuan per arah berbeda antara jalan terbagi dan tak terbagi. Angka dasar per lajur tidak boleh langsung ditempel pada setiap koridor atau diartikan sebagai kapasitas perusahaan.

Jika kelak tersedia C dalam SMP/jam, untuk mengubahnya menjadi unit muatan/hari masih dibutuhkan komposisi dan ekivalensi kendaraan, bagian kapasitas yang dapat dialokasikan untuk distribusi setelah lalu lintas lain, jam operasi, serta muatan per kendaraan. Perkalian C dengan muatan saja belum cukup. Lalu lintas aktual, persimpangan dan arah bersama juga dapat membatasi aliran.

Informasi kapasitas tahunan suatu fasilitas logistik tidak menentukan kapasitas setiap jalan atau link armada. Informasi tersebut tidak dipakai untuk mengisi angka edge pada rancangan ini.

## Reproduksi dan tahap berikutnya

```r
source("Kode/15_siapkan_maximum_flow.R")
```

Input usulan: `Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv` dan `nodes_usulan.csv`. Output: `Data/Olahan/Maximum_Flow/kapasitas_usulan.csv` dan diagram usulan di folder hasil ini.

Tahap berikutnya adalah meninjau asumsi, kemudian menghitung Edmonds-Karp: jalur augmentasi BFS, bottleneck per iterasi, aliran, residual, dan minimum cut. Baru setelah itu menyusun rekomendasi peningkatan yang sesuai penyebab hambatan. Pada tahap persiapan ini **belum diklaim nilai maximum flow atau kapasitas distribusi aktual Cikarang**.
