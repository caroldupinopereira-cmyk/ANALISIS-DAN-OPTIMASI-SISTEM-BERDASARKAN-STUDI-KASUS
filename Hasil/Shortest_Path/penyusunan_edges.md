# Penyusunan Edges dan jarak koridor Cikarang

## Hasil tahap ini

Delapan titik A-H dihubungkan oleh 23 koridor berarah yang tersedia dari 26 arah rancangan (13 pasangan koridor). Jaringan delapan titik terhubung kuat setelah penyaringan: seluruh titik dapat saling dicapai di dalam model ini. Tiga arah rancangan BE, CE, dan DE tidak tersedia tanpa melewati titik studi lainnya pada jaringan yang sudah disaring; ini bukan kesimpulan bahwa tidak ada jalan nyata antara lokasi tersebut.

Input: snapshot OSM pada `Data/Referensi/Cikarang/02_jaringan_jalan.json` dan `Data/Olahan/Cikarang/Nodes_8_titik.csv`. Data sekunder ini terpisah dari data enam simpul A-F pada soal dosen.

## Asumsi model yang perlu dipahami pengguna

Skenario menggunakan kendaraan bermotor roda empat ringan. Ini bukan model truk berat atau truk kontainer; keberadaan Cikarang Dry Port sebagai acuan lokasi tidak menetapkan jenis kendaraan. Tidak dibuat klaim bahwa ada transaksi pengiriman nyata antara dua perusahaan. Titik asal/tujuan merupakan titik jalan sekitar fasilitas, bukan gerbang terverifikasi.

Jalan yang dipertimbangkan: primary/secondary/tertiary dan link-nya, unclassified, residential, dan living_street. Jalan servis, tol, serta kelas lain tidak termasuk skenario ini. Akses kosong diasumsikan dapat dipertimbangkan untuk model akademik, bukan bukti izin akses aktual. Nilai akses yes/permissive/designated diterima. Jika salah satu tag access/vehicle/motor_vehicle/motorcar menyatakan pembatasan lain (termasuk private, no, destination), way dikeluarkan. Pendekatan ini sengaja lebih ketat daripada hierarki akses OSM, sehingga dapat menghilangkan jalan yang sebenarnya boleh dilewati.

Way yang memiliki akses atau arah bersyarat, batas dimensi/berat eksplisit, atau nilai oneway tidak didukung dikeluarkan karena waktu keberangkatan dan spesifikasi kendaraan belum ditentukan. Segmen yang menyentuh node barrier atau node dengan pembatasan akses juga dikeluarkan; barrier=entrance/no tidak dianggap penghalang otomatis.

Arah oneway=yes/true/1 mengikuti urutan node way; oneway=-1 dibalik. Nilai no/false/0 memungkinkan dua arah. Roundabout tanpa tag oneway eksplisit diperlakukan satu arah sesuai urutan way.

### Penanganan larangan belok

Snapshot memuat 13 relasi restriction, termasuk via-way serta beberapa relasi yang tidak memiliki anggota lengkap. Implementasi ini **tidak mengabaikannya** dan **tidak mengimplementasikan mesin larangan belok penuh**: semua way yang dirujuk relasi itu dikeluarkan secara konservatif. Daftar tindakan tersedia di `audit_restriction.csv`.

Akibatnya, jaringan dapat mengandung detour dan menghilangkan gerakan yang sebenarnya legal. Bobot atau hasil optimasi tidak boleh diklaim sebagai jarak minimum seluruh jaringan jalan Cikarang. Ini merupakan jaringan studi terpilih yang terbatas oleh snapshot, kelas jalan, rancangan koridor, dan aturan penyaringan. Untuk rekomendasi operasional nyata diperlukan pemeriksaan rambu, izin, kondisi jalan, dimensi kendaraan, serta implementasi pembatasan belok yang lengkap.

Rujukan tag:
- https://wiki.openstreetmap.org/wiki/Key:access
- https://wiki.openstreetmap.org/wiki/Key:oneway
- https://wiki.openstreetmap.org/wiki/Relation:restriction

## Menghitung panjang jalan

Setiap way OSM terdiri dari node koordinat berurutan. Panjang dihitung untuk setiap pasangan node berturutan dengan Haversine, kemudian dijumlahkan sepanjang lintasan:

`a = sin²((phi2-phi1)/2) + cos(phi1) cos(phi2) sin²((lambda2-lambda1)/2)`

`d = 2 R atan2(sqrt(a), sqrt(1-a))`, dengan `R = 6.371.008,8 meter` dan koordinat sudut dalam radian.

`jarak koridor = jumlah d untuk seluruh segmen lintasan`.

Ini pendekatan bumi bola pada geometri polyline OSM; bukan pengukuran survei elipsoid, bukan estimasi waktu tempuh, dan tidak memperhitungkan elevasi. Tidak ada koneksi otomatis berdasarkan kedekatan titik atau perpotongan gambar: graf memakai ID node OSM yang sama.

Contoh pertama lintasan AB adalah node 4987743803 (-6.2680964, 107.1685027) ke node 6542744343 (-6.2684200, 107.1684518), way 564914941. Panjang segmen adalah sekitar 36,420 meter. Ini hanya satu segmen penyusun, bukan seluruh jarak AB. Koordinat dan panjang semua segmen tersedia untuk perhitungan ulang.

## Pemilihan koridor dan arah

Tiga belas pasangan rancangan adalah AB, AF, BC, BE, BF, CD, CE, DE, DG, EF, FG, FH, GH. Alasannya dicatat di `rancangan_koridor.csv`: mencakup koridor utara, barat, tengah, dan selatan antara titik studi. Pemilihan ini merupakan rancangan akademik, bukan daftar lengkap seluruh koneksi potensial Cikarang.

Untuk menyiapkan bobot tiap arah koridor, `igraph::shortest_paths` digunakan pada graf jalan berarah berbobot panjang segmen. Enam titik studi lain dikeluarkan dari pencarian setiap pasangan, sehingga edge AB tidak diam-diam melewati titik C-H. Rute koridor dipilih berdasarkan jarak pada graf hasil saringan; tidak menggunakan panjang garis penghubung A dan B sebagai bobot.

Penggunaan shortest_paths pada persiapan bobot berbeda dari tahap berikutnya: perhitungan Dijkstra A-H beserta tabel iterasi pada graf delapan titik. Dijkstra A-H belum dijalankan pada tahap ini. Arah yang tidak tersedia tidak dibuat dengan bobot rekaan. Pergi/pulang dihitung terpisah; simetri tidak dipaksakan. Koridor berbeda dapat berbagi jalan fisik, sehingga angka koridor tidak berarti jalur fisik yang sepenuhnya terpisah. Dataset ini tidak dapat langsung digunakan sebagai jaringan kapasitas Maximum Flow tanpa mencegah penghitungan ganda kapasitas jalan bersama.

## Pemeriksaan hasil

- Semua referensi node segmen ditemukan dalam snapshot.
- Tidak ada segmen memakai way relasi restriction yang dikeluarkan atau menyentuh node yang diblokir.
- Setiap lintasan berawal/berakhir pada node pasangan yang tepat, berurutan tanpa loncatan, dan tidak melewati titik studi lain di interiornya.
- Seluruh bobot finite dan nonnegatif, sesuai syarat Dijkstra.
- Total segmen sama dengan bobot edge hingga toleransi 0,000001 meter.
- Panjang koridor tidak lebih kecil daripada jarak Haversine antartitik ujung.
- Graf delapan titik tetap satu komponen terhubung kuat.

Audit menghasilkan 5.617 way lolos penyaringan dari 11.992 way awal, 1.466 node dibatasi, dan 66.087 arc jalan setelah penyaringan. Arc adalah segmen berarah, berbeda dari objek way dan koridor abstrak. Sumber tabel audit: `Hasil/Shortest_Path/audit_edges.csv`.

## File keluaran dan reproduksi

- `Data/Olahan/Cikarang/Edges_koridor.csv`: bobot presisi penuh untuk 23 koridor berarah.
- `Data/Olahan/Cikarang/jejak_segmen_edges.csv`: urutan segmen, ID way/node, koordinat, dan panjang; dasar pelacakan setiap bobot.
- `Data/Olahan/Cikarang/audit_saringan_jalan.csv`: keputusan untuk setiap way.
- `Data/Olahan/Cikarang/audit_restriction.csv`: daftar relasi dan way yang dikeluarkan.
- `Data/Olahan/Cikarang/koridor_tidak_tersedia.csv`: arah rancangan yang tidak tersedia.
- `Data/Olahan/Cikarang/jaringan_koridor.rds`: objek kerja R untuk tahap berikutnya.
- `Hasil/Shortest_Path/ringkasan_jarak_koridor.csv` dan `tabel_jarak_koridor.png`: ringkasan per pasangan; angka tampilan dibulatkan tiga desimal.
- `Hasil/Shortest_Path/peta_koridor_studi.png`: geometri lintasan; arah ada pada tabel Edges, bukan ditentukan dari gambar.

Jalankan dari root proyek:

```r
source("Kode/05_susun_edges_cikarang.R")
source("Kode/06_visualisasi_edges_cikarang.R")
```

Tahap berikutnya adalah membuat tabel iterasi Dijkstra dari A menuju H, memverifikasi hasil, membandingkan rute alternatif, dan membuat skenario perubahan pada jaringan studi yang sama.
