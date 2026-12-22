# Perbandingan rute dan what-if Cikarang

## Hasil utama

Pada jaringan studi delapan titik dan 23 koridor berarah, Dijkstra menghasilkan A-F-H sepanjang 11,068709042 km. Seluruh 12 lintasan sederhana dari A ke H pada graf delapan titik telah dienumerasi untuk memilih pembanding secara objektif. Lintasan sederhana berarti tidak mengulang simpul A-H; ini tidak menjamin tidak mengulang node jalan di dalam koridor.

| Peringkat | Rute | Jarak (km) |
|---|---|---:|
| 1 | A-F-H | 11,068709 |
| 2 | A-B-F-H | 12,139049 |
| 3 | A-F-G-H | 12,892420 |
| 4 | A-B-F-G-H | 13,962760 |
| 5 | A-B-C-D-G-H | 16,075122 |

Peringkat 2 dipilih sebagai rute pembanding karena merupakan lintasan terpendek berikutnya dengan urutan simpul berbeda, bukan rute panjang yang dipilih untuk memperbesar penghematan. Semua angka hanya berlaku pada jaringan koridor yang sudah disaring secara konservatif. Jaringan ini tidak mencakup seluruh alternatif jalan di Cikarang.

## Perhitungan perbandingan yang dapat diperiksa manual

Rute utama: `A-F-H = 6,184996401 + 4,883712641 = 11,068709042 km`.

Rute pembanding: `A-B-F-H = 4,250873856 + 3,004462318 + 4,883712641 = 12,139048815 km`.

Penghematan jarak:

`12,139048815 - 11,068709042 = 1,070339772 km`.

Persentase penghematan terhadap rute pembanding:

`(1,070339772 / 12,139048815) x 100% = 8,817328%`, sekitar **8,82%**.

Penyebutnya adalah jarak rute pembanding. Jika menghitung tambahan jarak pembanding terhadap optimum, penyebutnya berbeda dan hasilnya 9,669960%; kedua persentase tersebut tidak boleh tertukar.

Persentase di atas adalah penghematan jarak, bukan penghematan biaya total atau waktu yang sudah diukur. Bila hanya komponen biaya variabel per km yang dianggap konstan, komponen itu sebanding dengan jarak; tidak ada tarif, konsumsi bahan bakar, kecepatan, atau biaya aktual yang diasumsikan dalam perhitungan ini.

## Skenario 1: koridor abstrak F->H tidak tersedia

Alasan pengujian: rute dasar bergantung pada koridor FH. Uji ini menilai kemampuan graf delapan titik menyediakan alternatif jika koridor tersebut tidak dapat dipakai.

Perubahan input: hapus hanya edge **F->H**. Edge H->F dan koridor lainnya tetap tersedia. Ini skenario hipotetis pada graf abstrak, bukan klaim seluruh Jalan Cikarang Baru Raya ditutup.

Hasil Dijkstra: **A-F-G-H**.

`6,184996401 + 4,298774084 + 2,408649944 = 12,892420430 km`.

Tambahan terhadap dasar: `12,892420430 - 11,068709042 = 1,823711388 km`, atau **16,476279%**.

Rute A-B-F-H tidak dapat menjadi cadangan untuk skenario ini karena masih memakai FH. Rute A-F-G-H adalah alternatif untuk kegagalan edge FH pada model ini; bukan jaminan cadangan yang seluruh jalan fisiknya terpisah dari rute utama.

## Skenario 2: satu segmen jalan fisik ditutup

Alasan pengujian: penutupan suatu ruas pendek tidak selalu membuat seluruh hubungan F-H hilang. Lintasan koridor dapat dihitung ulang melalui jalan lain.

Segmen dipilih secara deterministik pada lokasi setengah panjang lintasan awal FH, bukan berdasarkan hasil dampak terbesar. Segmen ini **tidak diketahui sedang ditutup di dunia nyata**.

- Way OSM: **188855538**, bertag nama **Jalan Cikarang Baru Raya**.
- Node ujung: **1994926463** dan **1994926461**.
- Koordinat: (-6.3077003, 107.1765717) ke (-6.3090013, 107.1778162).
- Panjang segmen: sekitar **199,616 meter**.

Perubahan input: hapus semua arc jalan antara kedua ID node tersebut pada kedua arah. Ini tidak berarti menutup seluruh way, seluruh jalan, atau lajur paralel yang memiliki ID node berbeda. Dalam snapshot dasar, koridor FH adalah satu-satunya koridor yang memakai pasangan node ini.

Semua 26 arah rancangan koridor dicari ulang pada graf jalan yang sudah berubah, dengan saringan akses dan aturan menghindari titik studi lain yang sama. Kemudian Dijkstra A-H dijalankan kembali pada graf koridor baru. Proses ini menangani koridor yang berbagi jalan; tidak sekadar menghapus satu edge tanpa melihat jejaknya.

Hasil: jarak FH berubah dari **4,883712641 km** menjadi **5,636641961 km**. Bobot koridor tersedia lainnya tidak berubah. Jejak baru tidak memakai segmen tertutup.

Rute optimum tetap **A-F-H**, tetapi lintasan fisik FH telah berubah:

`6,184996401 + 5,636641961 = 11,821638362 km`.

Tambahan terhadap dasar: **0,752929320 km**, atau **6,802323%**. Ini lebih pendek daripada alternatif A-F-G-H sepanjang 12,892420430 km, sehingga pergantian urutan simpul tidak diperlukan pada skenario ini.

## Ringkasan dan rekomendasi

| Kondisi hipotetis | Rute optimum | Jarak (km) | Tambahan terhadap dasar |
|---|---|---:|---:|
| Dasar | A-F-H | 11,068709 | 0% |
| Koridor FH tidak tersedia | A-F-G-H | 12,892420 | 16,476279% |
| Satu segmen fisik ditutup dan bobot dihitung ulang | A-F-H | 11,821638 | 6,802323% |

Rekomendasi dalam lingkup model:

1. Gunakan A-F-H sebagai pilihan minimum jarak pada kondisi dasar, setelah asumsi akses dan jenis kendaraan ditinjau oleh penulis tugas.
2. Simpan A-F-G-H sebagai alternatif saat hubungan FH pada graf tidak tersedia. A-B-F-H berguna sebagai pembanding rute dasar, tetapi masih bergantung pada FH.
3. Jika satu ruas fisik berubah, identifikasi semua koridor yang memakainya dan hitung ulang bobotnya. Jangan menyamakan urutan simpul yang tetap dengan lintasan jalan yang tidak berubah.
4. Untuk penerapan operasional nyata, verifikasi pintu akses, rambu, kondisi jalan, dan kendaraan. Model ini memakai titik jalan sekitar fasilitas, saringan konservatif, dan data sekunder; tidak membuktikan hubungan pengiriman aktual antarperusahaan.

## Verifikasi dan reproduksi

Skrip `Kode/08_alternatif_whatif_cikarang.R` dapat dijalankan dari root proyek:

```r
source("Kode/08_alternatif_whatif_cikarang.R")
```

Pemeriksaan yang dilakukan:

- Jarak minimum hasil enumerasi 12 lintasan sederhana sama dengan hasil Dijkstra dasar.
- Dijkstra eksplisit untuk setiap skenario cocok dengan implementasi igraph hingga toleransi 0,000001 meter.
- Setelah penghapusan arc jalan, jarak koridor yang tetap tersedia tidak boleh lebih pendek daripada sebelumnya.
- Jejak koridor hasil penghitungan ulang tidak mengandung pasangan node yang ditutup.
- Setiap lintasan baru tersambung, memakai node asal/tujuan yang tepat, dan tidak melewati titik studi lain di interior koridor.

File di folder ini meliputi seluruh rute sederhana, lima rute terpendek, tabel perbandingan, ringkasan what-if, iterasi Dijkstra per skenario, identitas segmen tertutup, perubahan bobot, Edges skenario, jejak koridor fisik baru, grafik, serta objek hasil RDS. Perhitungan memakai presisi penuh; angka penjelasan dibulatkan.

Rangkaian analisis data Cikarang untuk Shortest Path kini mencakup Nodes, Edges, jarak jalan, peta, Dijkstra, verifikasi, pembanding, what-if, dan rekomendasi model. Sesuai keputusan pengguna, bagian Shortest Path menggunakan studi Cikarang saja. Teori Antrian, Maximum Flow, laporan akhir, presentasi, dan deklarasi AI belum selesai.
