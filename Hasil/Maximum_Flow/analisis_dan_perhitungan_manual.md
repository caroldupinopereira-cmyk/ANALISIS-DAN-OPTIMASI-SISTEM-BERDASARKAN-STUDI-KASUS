# Maximum Flow skenario armada: Edmonds-Karp dan rekomendasi

## Ruang lingkup, satuan, dan sumber kapasitas

Model ini melanjutkan rancangan armada yang telah ditinjau pengguna, dengan 6 simpul dan 9 sisi berarah. Seluruh kapasitas diturunkan dari **asumsi perencanaan** kendaraan khusus, jam operasi, siklus pulang-pergi, dan unit muatan per perjalanan; bukan hasil pengamatan ataupun kapasitas aktual jaringan jalan/perusahaan Cikarang.

Rumus kapasitas: `kendaraan khusus x floor(jam operasi x 60/menit siklus) x muatan per perjalanan`. Input dan alasan tiap link ada di `Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv`. Satu unit berarti unit muatan operasi yang dinormalisasi, belum memiliki padanan ton, TEU, atau jumlah paket. Semua hasil bersatuan **unit muatan standar/hari**.

S adalah sumber/gudang asal skenario, T tujuan akhir, dan A-D titik transit/konsolidasi abstrak. Ini bukan lokasi A-H pada Shortest Path dan bukan klaim hubungan bisnis nyata. Armada tiap link terpisah; perjalanan kembali sudah diperhitungkan dalam siklus. Model mengasumsikan konservasi barang, kapasitas transit/penyimpanan tidak membatasi, dan permintaan tujuan cukup. Ini throughput statis per hari, bukan penjadwalan seluruh perjalanan dalam satu hari kalender.

Landasan metode: MIT 6.046J, *Network Flow & Applications*, Lecture 14 (2015), membahas residual network, max-flow/min-cut, dan Edmonds-Karp:

https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/bdafe05f4f3c20cabfd08d2fbd099f63_MIT6_046JS15_lec14A.pdf

## Model matematika

Untuk setiap sisi u->v, f_uv adalah aliran dan c_uv kapasitas. Tujuannya:

`maksimum Z=f_SA+f_SB=f_CT+f_DT`.

Kendala kapasitas: `0<=f_uv<=c_uv` pada seluruh sisi. Kendala keseimbangan:

- A: `f_SA=f_AB+f_AC`.
- B: `f_SB+f_AB=f_BC+f_BD`.
- C: `f_AC+f_BC=f_CD+f_CT`.
- D: `f_BD+f_CD=f_DT`.

Seluruh kapasitas bulat, dan algoritma menghasilkan alokasi aliran bulat. Berbeda dari Shortest Path, tujuan optimasi adalah volume, bukan total jarak.

## Kapasitas dan diagram

| Sisi | Kapasitas |
|---|---:|
| S-A | 10 |
| S-B | 8 |
| A-B | 5 |
| A-C | 8 |
| B-C | 3 |
| B-D | 9 |
| C-D | 4 |
| C-T | 8 |
| D-T | 12 |

Diagram awal tersedia di `diagram_jaringan_usulan.png`. Pada `diagram_aliran_maksimum.png`, label menunjukkan aliran/kapasitas; sisi merah adalah minimum cut. Posisi simpul skematis, bukan koordinat geografis.

## Algoritma dan definisi residual

Mulai dari semua aliran nol. Edmonds-Karp mencari jalur S-T pada graf residual menggunakan BFS, sehingga memilih jumlah sisi paling sedikit. Bobot jarak tidak dipakai. Bila beberapa jalur sama pendek, urutan tetangga alfabet menentukan pilihan pada implementasi ini.

Untuk sisi asli tanpa sisi antiparalel pada rancangan ini:

- Residual maju: `r_uv=c_uv-f_uv`.
- Residual balik: `r_vu=f_uv`.
- Tambahan aliran pada jalur: `delta=min(residual setiap arc dalam jalur)`.

Arc balik memungkinkan pembatalan/revisi alokasi aliran sebelumnya; bukan perjalanan kendaraan fisik ke arah sebaliknya. Seluruh empat augmentasi dasar memakai arc maju, tetapi kapasitas balik tetap dibentuk. Algoritma berhenti ketika BFS tidak menemukan jalur S-T dengan residual positif.

## Perhitungan manual setiap augmentasi

| Iterasi | Jalur BFS | Residual sebelum augmentasi | Delta | Kumulatif |
|---|---|---|---:|---:|
| 1 | S-A-C-T | 10, 8, 8 | 8 | 8 |
| 2 | S-B-D-T | 8, 9, 12 | 8 | 16 |
| 3 | S-A-B-D-T | 2, 5, 1, 4 | 1 | 17 |
| 4 | S-A-B-C-D-T | 1, 4, 3, 4, 3 | 1 | 18 |

### Iterasi 1

`delta1=min(10,8,8)=8`. Tetapkan f_SA=f_AC=f_CT=8. Residual maju SA=2, AC=0, CT=0; residual balik AS=CA=TC=8. Total aliran 8.

### Iterasi 2

`delta2=min(8,9,12)=8`. Tetapkan f_SB=f_BD=f_DT=8. Residual maju SB=0, BD=1, DT=4. Total 8+8=16.

### Iterasi 3

Pada S-A-B-D-T, residualnya adalah SA=2, AB=5, BD=1, DT=4. `delta3=1`. Aliran menjadi f_SA=9, f_AB=1, f_BD=9, f_DT=9. Residual SA=1, AB=4, BD=0, DT=3. Total 17.

### Iterasi 4

Pada S-A-B-C-D-T, residual SA=1, AB=4, BC=3, CD=4, DT=3. `delta4=1`. Perbarui f_SA=10, f_AB=2, f_BC=1, f_CD=1, f_DT=10. Total **18**.

Kini kedua sisi keluar S memiliki residual nol. Tidak ada jalur residual dari S ke T, sehingga algoritma berhenti. Perhitungan lengkap ini dapat ditelusuri ulang melalui CSV residual tiap iterasi.

## Tabel aliran dan kapasitas residual akhir

| Sisi | Kapasitas | Aliran | Residual maju | Residual balik |
|---|---:|---:|---:|---:|
| S-A | 10 | 10 | 0 | 10 |
| S-B | 8 | 8 | 0 | 8 |
| A-B | 5 | 2 | 3 | 2 |
| A-C | 8 | 8 | 0 | 8 |
| B-C | 3 | 1 | 2 | 1 |
| B-D | 9 | 9 | 0 | 9 |
| C-D | 4 | 1 | 3 | 1 |
| C-T | 8 | 8 | 0 | 8 |
| D-T | 12 | 10 | 2 | 10 |

Ini salah satu alokasi optimum; nilai maximum flow tidak memerlukan alokasi per sisi yang unik.

Pemeriksaan konservasi: A menerima 10 dan mengirim 2+8=10; B menerima 8+2=10 dan mengirim 1+9=10; C menerima 8+1=9 dan mengirim 1+8=9; D menerima 9+1=10 dan mengirim 10. Tujuan menerima 8+10=18, sama dengan sumber mengirim 10+8=18.

## Maximum flow, minimum cut, dan bottleneck

Setelah algoritma selesai, hanya S yang dapat dicapai dari S pada graf residual. Potongan yang memisahkan {S} dari {A,B,C,D,T} memotong SA dan SB, dengan kapasitas `10+8=18`.

Setiap aliran S-T dibatasi 18 oleh potongan tersebut, dan alokasi feasible sebesar 18 sudah ditemukan. Maka **maximum flow=minimum cut=18 unit muatan standar/hari**. Enumerasi seluruh 16 kemungkinan cut pada graf ini mengonfirmasi bahwa potongan dasar tersebut merupakan satu-satunya minimum cut.

Bottleneck global dasar adalah kapasitas gabungan keluar sumber SA+SB. AC, BD, dan CT juga jenuh dalam alokasi ini, tetapi kejenuhan suatu sisi tidak otomatis membuktikan bahwa menaikkan kapasitasnya sendirian akan meningkatkan throughput jaringan.

## What-if: perubahan armada dengan dasar ritase yang sama

Skenario mempertahankan 8 jam operasi, waktu siklus, muatan/trip, dan asumsi lain; hanya jumlah kendaraan diubah. Seluruh kapasitas dihitung ulang dari input, bukan ditambah secara bebas tanpa dasar.

| Skenario | Total kendaraan | Perubahan kapasitas | Max flow/hari | Kenaikan |
|---|---:|---|---:|---:|
| Dasar | 16 | Tidak ada | 18 | 0% |
| Tambah 1 kendaraan DT | 17 | DT: 12->16 | 18 | 0% |
| Tambah 1 kendaraan SA | 17 | SA: 10->15 | 20 | 11,111111% |
| Tambah 1 masing-masing SA, SB, BD, CT | 20 | SA:15, SB:12, BD:12, CT:12 | 23 | 27,777778% |

Penambahan di DT tidak membantu karena sumber tetap dibatasi 18. Penambahan di SA menaikkan batas keluar sumber menjadi 23, tetapi jaringan hanya dapat mengalirkan 20: potongan {S,A,B} memiliki AC+BC+BD=8+3+9=20, dan potongan sebelum tujuan CT+DT=8+12=20 juga membatasi. Dengan demikian, seluruh tambahan 5 unit pada SA tidak otomatis terpakai sebagai tambahan throughput.

Paket empat kendaraan menghasilkan 23. Salah satu minimum cut adalah {S,A,B} ke {C,D,T}, dengan AC+BC+BD=8+3+12=23. Skenario ini mengilustrasikan kebutuhan meningkatkan beberapa tahap secara terkoordinasi. Paket tersebut belum dibuktikan sebagai penambahan armada paling murah atau paling sedikit untuk mencapai 23; optimasi biaya/alokasi armada bukan tujuan model dasar ini.

## Rekomendasi

Dalam lingkup asumsi model, prioritaskan kapasitas keluar sumber sebelum meningkatkan sisi hilir yang masih mempunyai ruang. Tambahan satu kendaraan khusus SA memberikan contoh peningkatan dari 18 menjadi 20 unit/hari. Setelah itu, tinjau ulang minimum cut karena hambatan berpindah ke bagian transit dan penerimaan akhir.

Jangan menyimpulkan bahwa kenaikan kapasitas satu sisi sama dengan kenaikan aliran total. Pertimbangkan biaya kendaraan, ketersediaan armada bersama, jadwal, dan validasi durasi siklus sebelum keputusan nyata. Rekomendasi ini adalah hasil skenario perencanaan, bukan klaim bahwa perusahaan tertentu di Cikarang seharusnya membeli kendaraan.

Pendekatan jalan berbasis PKJI tetap menjadi pembahasan pendukung; tidak ada konversi SMP/jam menjadi unit muatan/hari tanpa komposisi kendaraan, alokasi kapasitas, waktu operasi, dan muatan yang dapat dipertanggungjawabkan.

## Verifikasi, kode, dan batas implementasi

Jalankan:

```r
source("Kode/16_maximum_flow.R")
```

Fungsi ada di `Kode/lib/edmonds_karp.R`. Implementasi ditujukan untuk graf tanpa sisi paralel/antiparalel seperti rancangan DAG ini, dan memeriksa kondisi tersebut. Tidak dinyatakan sebagai pustaka routing umum untuk seluruh jaringan jalan.

Pemeriksaan dilakukan setelah setiap augmentasi: kapasitas tidak dilampaui, aliran asli tidak negatif, konservasi simpul transit terpenuhi, dan netto sumber sama dengan aliran ke tujuan. Nilai akhir setiap skenario cocok dengan `igraph::max_flow` dan minimum semua cut yang dienumerasi. Batas toleransi numerik 1e-9.

Uji tambahan pada graf kecil terpisah memaksa augmentasi kedua menggunakan arc balik C->A; hasil 2 unit uji sesuai harapan. Ini memastikan dukungan residual balik bekerja, bukan hanya memperoleh hasil benar pada alokasi dasar yang seluruhnya maju. Graf uji bukan data penelitian dan tidak dicampurkan dengan skenario armada.

Keluaran utama: `iterasi_edmonds_karp.csv`, `aliran_dan_residual.csv`, `residual_semua_iterasi.csv`, `keseimbangan_aliran.csv`, `semua_cut.csv`, `minimum_cut.csv`, `ringkasan_whatif.csv`, diagram aliran, tabel iterasi, dan tabel what-if. Detail skenario disimpan dalam subfolder `WhatIf/`. Panduan dan kode dibantu AI dan harus dipahami serta diperiksa penulis, lalu dicantumkan pada deklarasi AI.
