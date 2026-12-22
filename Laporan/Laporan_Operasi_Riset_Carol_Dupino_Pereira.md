# Analisis dan Optimasi Sistem Berdasarkan Studi Kasus

![Logo ITSB](assets/logo_ITSB.jpeg)

**Carol Dupino Pereira — NIM 52250051**
Sains Data, Institut Teknologi Sains Bandung
Dosen: Bakti Siregar, M.Sc., CDS.
Status: Draf untuk tinjauan penulis

# RINGKASAN

[Repositori GitHub proyek](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS) — dataset dan seluruh skrip R dapat dibuka melalui Lampiran H.

Laporan individu ini menganalisis pelayanan, rute, dan kapasitas distribusi melalui tiga model yang saling melengkapi, tetapi dihitung secara terpisah. Parameter antrean berasal dari tugas; konteks rute menggunakan data jalan sekitar Jababeka, Cikarang; kapasitas aliran menggunakan skenario armada yang dinyatakan sebagai asumsi perencanaan.

Pada kedatangan 12 kendaraan/jam dan pelayanan 15 kendaraan/jam per server, penambahan server dari satu menjadi dua menurunkan rata-rata waktu tunggu dari 16 menjadi 0,761905 menit, atau 95,24%. Dijkstra pada delapan titik dan 23 koridor berarah menghasilkan rute A-F-H sepanjang 11,068709 km, lebih pendek 1,070340 km daripada pembanding A-B-F-H. Edmonds-Karp menghasilkan 18 unit muatan standar/hari, sama dengan minimum cut S-A dan S-B.

Data sekunder antrean meliputi sembilan interval SPBU Cikarang dan log kejadian call center bank di Israel. Kedua sumber dipakai untuk membahas audit satuan, kelengkapan timestamp, serta batas penerapan asumsi. Data bank tidak dipaksakan menjadi sistem satu atau dua server. Kapasitas armada dan parameter tugas tidak diklaim sebagai pengamatan aktual Cikarang.

Dokumen berstatus draf untuk tinjauan penulis. Identitas telah diisi; perhitungan, pembatasan model, dan sumber dapat ditelusuri. Deklarasi AI menjelaskan bantuan yang benar-benar digunakan, sedangkan pernyataan verifikasi pribadi dan tanda tangan tetap perlu diisi setelah penulis meninjau isi laporan.

## Daftar isi
Daftar isi bernomor halaman tersedia pada PDF.

# BAB I PENDAHULUAN DAN IDENTIFIKASI MASALAH

## 1.1 Latar belakang

Operasional distribusi dipengaruhi oleh kapasitas pelayanan di titik penerimaan, pilihan rute pengiriman, dan kemampuan jaringan mengalirkan muatan. Rata-rata kapasitas pelayanan yang lebih besar daripada kedatangan belum menjamin waktu tunggu pendek karena variasi acak tetap menimbulkan antrean. Demikian pula, rute terpendek belum tentu mempunyai kapasitas angkut terbesar.

Cikarang dipilih sebagai konteks jaringan distribusi kawasan industri. Data spasial diambil dari OpenStreetMap melalui Overpass API. Pemilihan ini menyediakan jaringan jalan nyata untuk analisis jarak, tetapi tidak menyediakan catatan armada, muatan, ataupun kapasitas setiap perusahaan. Oleh sebab itu, laporan membatasi setiap kesimpulan menurut jenis data yang mendasarinya.

## 1.2 Rumusan masalah dan tujuan

Pertama, bagaimana perbedaan kinerja M/M/1 dan M/M/2 pada parameter yang diberikan, serta sensitivitasnya ketika kedatangan meningkat? Kedua, rute mana yang meminimalkan jarak dari A ke H pada jaringan studi Cikarang? Ketiga, berapa aliran maksimum skenario armada dari S ke T, di mana hambatannya, dan penambahan kapasitas mana yang meningkatkan hasil?

Tujuan analisis adalah membentuk model yang jelas, memperlihatkan contoh perhitungan manual lengkap, memeriksa hasil dengan R, dan menghasilkan rekomendasi bersyarat pada data serta asumsi yang tersedia.

## 1.3 Ruang lingkup dan penyesuaian pengerjaan

Pengerjaan disusun secara individu. Berdasarkan arahan pengerjaan yang disampaikan penulis, data sekunder diperbolehkan. Bagian Shortest Path menggunakan studi Cikarang tanpa menambahkan penyelesaian jaringan contoh dosen. Parameter antrean 12 dan 15 per jam tetap dipertahankan sebagai skenario dasar yang telah disepakati. Maximum Flow memakai rancangan armada abstrak, bukan kapasitas jalan terukur.

**Tabel 1.1 Jenis bukti dan batas kesimpulan**

| Komponen | Dasar input | Batas penggunaan |
| --- | --- | --- |
| Antrean dasar | λ=12/jam; μ=15/jam/server; satu dan dua server | Hasil teoretis parameter tugas |
| Antrean lokal | 434 kendaraan dalam 9 interval satu jam, tahun 2020 | Laju empiris agregat; tanpa timestamp individu lokal |
| Pembanding antrean | Log bank tahun 1999; kohor 77 kedatangan | Contoh 30 timestamp; sistem aktual beberapa petugas |
| Shortest Path | Geometri jalan OSM; 8 titik; 23 koridor | Optimum jaringan studi dengan saringan akses konservatif |
| Maximum Flow | Asumsi kendaraan khusus, siklus, jam, dan muatan | Throughput skenario; bukan kapasitas perusahaan aktual |

## 1.4 Metode kerja dan perangkat komputasi

Urutan kerja meliputi pemeriksaan sumber, pencatatan metadata, penyusunan input, perhitungan manual yang dapat ditelusuri, verifikasi numerik, analisis perubahan, dan interpretasi. R versi 4.5.2 digunakan untuk perhitungan. Paket igraph 2.2.1 digunakan sebagai pemeriksaan silang graf, jsonlite 2.0.0 untuk JSON, dan readxl 1.5.0 untuk audit kandidat workbook. R dan igraph dirujuk pada daftar pustaka.

Nilai presisi penuh digunakan dalam perhitungan; pembulatan dilakukan hanya pada tabel dan uraian. Dokumen sumber serta hasil mentah tidak diganti untuk menyamakan hasil dengan dugaan. Identitas pelanggan dan nama petugas dikeluarkan dari data olahan yang ditujukan untuk lampiran.

## 1.5 Keterbatasan utama

Tidak dilakukan pengamatan lapangan mandiri. Data lokal antrean belum menyediakan 30 kejadian individu; contoh 30 kejadian berasal dari pembanding luar Cikarang. Pintu masuk fasilitas, izin akses jalan, dan kondisi terkini belum diverifikasi. Sebagian pembatasan jalan ditangani melalui pengecualian konservatif, sehingga hasil rute dapat mengandung putaran yang tidak diperlukan pada jaringan lengkap. Kapasitas Maximum Flow sepenuhnya berasal dari asumsi perencanaan yang perlu ditinjau penulis.

# BAB II LANDASAN TEORI DAN MODEL MATEMATIKA

## 2.1 Teori antrean dan notasi

Model M/M/c menggunakan proses kedatangan Poisson, waktu pelayanan eksponensial, dan c server identik. Analisis di sini menambahkan satu antrean bersama, FCFS, populasi dan ruang antrean tak terbatas, serta tidak ada pembatalan antrean. Kondisi stasioner memerlukan λ<cμ. Penggunaan μ selalu merujuk satu server (Wu, 2026).

**Tabel 2.1 Parameter dan ukuran kinerja**

| Simbol | Makna | Satuan |
| --- | --- | --- |
| λ | Rata-rata kedatangan | Kendaraan/jam |
| μ | Rata-rata kapasitas pelayanan satu server | Kendaraan/jam/server |
| c | Jumlah server identik | Server |
| ρ | Rasio kedatangan terhadap kapasitas cμ | Tanpa satuan |
| P₀ | Probabilitas sistem kosong | Probabilitas |
| Lq; Ls | Jumlah rata-rata dalam antrean; dalam sistem | Kendaraan |
| Wq; Ws | Waktu rata-rata menunggu; total dalam sistem | Jam, dikonversi menjadi menit |

![(2.1) Rumus M/M/1 untuk ρ<1.](../Laporan/assets/rumus/mm1.png)

![(2.2) Hubungan Little dan waktu pelayanan rata-rata.](../Laporan/assets/rumus/little.png)

![(2.3) Beban dan peluang harus menunggu pada M/M/c.](../Laporan/assets/rumus/mmc.png)

![(2.4) Probabilitas sistem kosong untuk M/M/c.](../Laporan/assets/rumus/mmc0.png)

![(2.5) Ukuran antrean dan waktu tunggu M/M/c.](../Laporan/assets/rumus/mmcq.png)

Dalam M/M/2, P₀ menyatakan kedua server kosong dan tidak sama dengan peluang satu server menganggur. Dua server dalam satu antrean bersama juga berbeda dari dua sistem M/M/1 dengan antrean terpisah. Jika ρ≥1, indikator stasioner tidak diberikan angka; rasio beban di atas satu bukan utilisasi fisik di atas 100%.

## 2.2 Graf berbobot dan Dijkstra

Jaringan rute ditulis sebagai graf G=(V,E). Simpul menunjukkan titik jalan dan sisi berarah menunjukkan koridor yang tersedia. Bobot adalah panjang jalan. Dijkstra memberi label jarak sementara, memilih simpul belum permanen dengan label minimum, lalu merelaksasi sisi keluar. Bobot nonnegatif merupakan syarat algoritma.

![(2.6) Pembaruan label jarak; pendahulu diganti jika kandidat lebih kecil.](../Laporan/assets/rumus/dijkstra.png)

Tujuannya adalah meminimalkan jumlah bobot sepanjang lintasan asal-tujuan. Tidak ada kewajiban mengunjungi semua simpul transit. Urutan simpul yang diproses algoritma berbeda dari urutan simpul dalam rute akhirnya.

## 2.3 Maximum Flow dan Edmonds-Karp

Maximum Flow memaksimalkan volume dari source ke sink. Pada setiap sisi, aliran dibatasi kapasitas; pada simpul transit, aliran masuk sama dengan aliran keluar. Edmonds-Karp menggunakan BFS untuk memilih jalur augmentasi dengan jumlah sisi minimum pada graf residual (Leiserson dkk., 2015).

![(2.7) Tujuan aliran maksimum dan kendala kapasitas.](../Laporan/assets/rumus/flow.png)

![(2.8) Residual maju, residual balik, dan tambahan aliran sepanjang jalur.](../Laporan/assets/rumus/residual.png)

Arc balik memungkinkan revisi alokasi sebelumnya dan tidak menunjukkan pengiriman kendaraan secara fisik ke belakang. Ketika tidak ada jalur augmentasi tersisa, aliran maksimum sama dengan kapasitas minimum cut. Sisi jenuh tidak otomatis menjadi hambatan global; potongan minimum dan uji perubahan membantu menentukan prioritas peningkatan.

## 2.4 Kapasitas armada dan kapasitas jalan

Kapasitas armada dalam unit muatan/hari diturunkan dari jumlah kendaraan, jumlah perjalanan, dan muatan. Kapasitas jalan dalam SMP/jam adalah kemampuan arus lalu lintas menurut pedoman teknis dan faktor penyesuaian. Konversi keduanya memerlukan komposisi kendaraan, ekivalensi, kapasitas yang dapat dialokasikan, jam operasi, dan muatan. Laporan ini memakai armada untuk hitungan utama dan PKJI sebagai pembahasan pendukung (Direktorat Jenderal Bina Marga, 2023).

# BAB III ANALISIS TEORI ANTREAN

## 3.1 Identifikasi sistem dan parameter dasar

Satu kendaraan memerlukan satu tahap pemeriksaan/penerimaan. Kedatangan rata-rata 12 kendaraan/jam setara dengan waktu antarkedatangan rata-rata 5 menit. Pelayanan 15 kendaraan/jam/server setara dengan rata-rata 4 menit per kendaraan. M/M/1 dan M/M/2 dibandingkan dengan λ dan μ yang sama; perubahan hanya pada jumlah server.

## 3.2 Perhitungan manual M/M/1

Kestabilan terpenuhi karena 12<15. Utilisasi ρ=12/15=0,8. Probabilitas kosong P₀=1−0,8=0,2. Rata-rata jumlah dalam antrean Lq=0,8²/(1−0,8)=3,2 kendaraan. Rata-rata jumlah dalam sistem Ls=0,8/(1−0,8)=4 kendaraan.

Wq=Lq/λ=3,2/12=0,266666667 jam=16 menit. Ws=Ls/λ=4/12=0,333333333 jam=20 menit. Selisih Ws−Wq adalah 4 menit, sesuai rata-rata durasi pelayanan. Pemeriksaan Little memberi 12×(16/60)=3,2 dan 12×(20/60)=4.

## 3.3 Perhitungan manual M/M/2

Kapasitas gabungan 2×15=30 kendaraan/jam, sehingga 12<30. Beban a=12/15=0,8 dan ρ=12/30=0,4. Bagian jumlah hingga c−1 pada penyebut P₀ adalah 1+0,8=1,8. Bagian ekornya 0,8²/[2!×(1−0,4)]=0,533333333.

P₀=1/(1,8+0,533333333)=0,428571429. P(tunggu)=0,533333333×0,428571429=0,228571429. Lq=0,228571429×0,4/0,6=0,152380952 kendaraan dan Ls=Lq+0,8=0,952380952 kendaraan.

Wq=0,152380952/12=0,012698413 jam=0,761904762 menit, sekitar 45,71 detik. Ws=Wq+1/15=0,079365079 jam=4,761904762 menit. Tambahan server memperpendek waktu menunggu; rata-rata durasi pelayanannya tetap 4 menit.

**Tabel 3.1 Perbandingan kinerja kondisi dasar**

| Indikator | Satuan | M/M/1 | M/M/2 |
| --- | --- | --- | --- |
| ρ | % | 80,00 | 40,00 |
| P₀ | % | 20,00 | 42,86 |
| Lq | kendaraan | 3,200000 | 0,152381 |
| Ls | kendaraan | 4,000000 | 0,952381 |
| Wq | menit | 16,000000 | 0,761905 |
| Ws | menit | 20,000000 | 4,761905 |
| P(tunggu) | % | 80,00 | 22,86 |

Kode perhitungan/visualisasi: Lampiran G.1–G.2.

## 3.4 Interpretasi dan rekomendasi server

Penurunan Wq adalah (16−0,761904762)/16×100%=95,238095%. Penurunan Ws adalah 76,190476%. Satu server stabil, tetapi waktu menunggu rata-ratanya empat kali durasi pelayanan. Dua server menjadi opsi peningkatan layanan yang kuat pada parameter ini. Jumlah paling ekonomis belum dapat ditentukan tanpa biaya server, biaya menunggu, dan target layanan.

Kedatangan pada kedua model tetap 12/jam. Kapasitas potensial bertambah, tetapi throughput rata-rata sistem stabil dengan kedatangan tetap tidak otomatis menjadi 30 kendaraan/jam. Angka 40% pada M/M/2 adalah utilisasi rata-rata per server, bukan proporsi waktu ketika kedua server bersamaan sibuk.

## 3.5 What-if kenaikan kedatangan

**Tabel 3.2 Sensitivitas kedatangan dengan μ tetap 15/jam/server**

| λ per jam | Model | ρ | Status | Wq (menit) | Ws (menit) |
| --- | --- | --- | --- | --- | --- |
| 12,0 | M/M/1 | 0,80 | Stabil | 16,0000 | 20,0000 |
| 12,0 | M/M/2 | 0,40 | Stabil | 0,7619 | 4,7619 |
| 14,4 | M/M/1 | 0,96 | Stabil | 96,0000 | 100,0000 |
| 14,4 | M/M/2 | 0,48 | Stabil | 1,1975 | 5,1975 |
| 18,0 | M/M/1 | 1,20 | Tidak stabil | Tidak tersedia | Tidak tersedia |
| 18,0 | M/M/2 | 0,60 | Stabil | 2,2500 | 6,2500 |

Kode perhitungan/visualisasi: Lampiran G.1–G.2.

Kenaikan 20% menjadi 14,4/jam mendekati kapasitas satu server. Secara manual, ρ=0,96, Lq=0,96²/0,04=23,04, dan Wq=23,04/14,4=1,6 jam=96 menit. Dua server pada kedatangan yang sama memberi Wq sekitar 1,197505 menit.

Pada λ=18/jam, satu server tidak memiliki keadaan stasioner. Dua server tetap stabil: a=1,2; ρ=0,6; P₀=[1+1,2+1,44/(2×0,4)]⁻¹=0,25; P(tunggu)=0,45; Lq=0,675; Wq=0,675/18×60=2,25 menit; Ws=6,25 menit. Kedua kenaikan adalah skenario hipotetis, bukan proyeksi permintaan.

![Gambar 3.1 Sensitivitas waktu tunggu. Kurva hanya berlaku pada λ<cμ; tampilan dibatasi 120 menit.](../Hasil/Teori_Antrian/sensitivitas_waktu_tunggu.png)

## 3.6 Data sekunder lokal: SPBU Sempu Jurong

Hoerunisa dan Sukanta (2021, Tabel 1, hlm. 14) melaporkan hitungan kedatangan pada tiga interval satu jam selama 10–12 Desember 2020. Transkripsi sembilan interval memberi total 434 kendaraan. Data ini merupakan pengamatan penelitian terdahulu, bukan observasi penulis; pelayanan yang dipakai sumber sebagai acuan adalah SOP 45 detik.

**Tabel 3.3 Hitungan dan normalisasi periode lokal**

| Periode | Total tiga hari | Jam pengamatan | Laju (kendaraan/jam) |
| --- | --- | --- | --- |
| 07:00–08:00 | 138 | 3 | 46,000000 |
| 16:00–17:00 | 150 | 3 | 50,000000 |
| 19:00–20:00 | 146 | 3 | 48,666667 |
| Gabungan | 434 | 9 | 48,222222 |

Kode perhitungan/visualisasi: Lampiran G.3.

Laju gabungan adalah 434/9=48,222222 kendaraan/jam. Angka 138, 150, dan 146 pada tabel laju sumber sesuai dengan jumlah tiga hari; normalisasi per jam memerlukan pembagian tiga jam pengamatan untuk setiap periode. Angka sumber dipertahankan pada audit, sedangkan laju hasil normalisasi dipakai untuk proyeksi. Perbedaan ini dinyatakan secara terbuka.

Jika SOP 45 detik secara bersyarat diperlakukan sebagai rata-rata pelayanan, μ=3.600/45=80/jam/server. M/M/1 memberi Wq=1,138112 menit dan M/M/2 memberi Wq=0,074933 menit. Keduanya adalah proyeksi model; SOP tidak membuktikan rata-rata aktual ataupun distribusi eksponensial. Tabel publik tidak menyediakan 30 timestamp individu lokal.

## 3.7 Pembanding luar Cikarang: log Anonymous Bank

Log bank tahun 1999 digunakan melalui mirror publik yang merujuk dokumentasi Guedj dan Mandelbaum (2000), dengan konteks ilmiah Brown dkk. (2005). Kohor ilustrasi ditetapkan pada 9 November 1999, 12:00–13:00, tipe PS. Tahap antrean agen dimulai setelah VRU; panggilan PHANTOM dan yang keluar di VRU tidak masuk kohor agen. Server utama tidak berhasil diakses saat unduh, sehingga URL mirror aktual dicatat.

**Tabel 3.4 Ringkasan kohor pembanding**

| Ukuran | Hasil |
| --- | --- |
| Kedatangan yang meminta agen | 77 panggilan |
| Dilayani; meninggalkan antrean | 75; 2 |
| Rata-rata layanan panggilan terlayani | 2,651778 menit |
| Estimasi μ pada kohor terlayani | 22,626330 panggilan/jam/server hipotetis |
| Rata-rata q_time panggilan terlayani | 0,34 menit atau 20,4 detik |
| Baris dengan tiga timestamp konsisten | 43; contoh lampiran 30 baris |
| Kondisi satu dan dua server hipotetis | ρ=3,403115 dan 1,701557; keduanya tidak stabil |

Kode perhitungan/visualisasi: Lampiran G.3.

Contoh 30 kejadian dipilih sebagai 30 baris kronologis pertama yang memenuhi kedatangan≤mulai≤selesai. Ini bukan sampel acak; lambda dihitung dari seluruh 77 permintaan selama satu jam, termasuk abandonment. Rata-rata layanan memakai 75 panggilan terlayani yang durasinya konsisten, bukan hanya 30 contoh. Pada sebagian log, service start tercatat sebelum VRU exit; nilai asli tidak diperbaiki tanpa bukti. q_time sistem dan selisih timestamp diberi label terpisah.

Dokumentasi menyebut prioritas, abandonment, dan beberapa petugas. Karena itu, data ini tidak dijadikan bukti bahwa bank adalah sistem M/M/1 atau M/M/2. Batas c>λ/μ pada skenario sederhana memberi minimum empat server untuk kestabilan beban, bukan rekomendasi jumlah optimum bagi operasi aktual. Data bank dan SPBU tidak dirangking berdasarkan angka tunggu karena objek, unit, staffing, serta jenis buktinya berbeda.

## 3.8 Verifikasi dan batas analisis antrean

Probabilitas stasioner dihitung ulang secara independen melalui rekursi birth-death: q₀=1 dan qₙ=qₙ₋₁λ/[min(n,c)μ], kemudian dinormalisasi. Harapan jumlah kendaraan dari distribusi tersebut cocok dengan rumus pada seluruh skenario stabil hingga toleransi absolut 10⁻¹⁰. Hukum Little, jumlah probabilitas, dan rata-rata server sibuk juga diperiksa. Verifikasi matematis ini tidak sama dengan pengujian kecocokan terhadap observasi nyata.

# BAB IV ANALISIS SHORTEST PATH CIKARANG

## 4.1 Wilayah, sumber, dan pemilihan titik

Snapshot OpenStreetMap melalui Overpass API diambil pada 22 Desember 2026. Kotak eksplorasi menggunakan batas selatan −6,34, barat 107,10, utara −6,26, timur 107,19 dalam WGS84. Kotak tersebut bukan batas administratif resmi. Data awal mencakup 232 objek kandidat, 11.992 way jalan, 62.883 node, dan 13 relasi restriction. Semua referensi node jalan ditemukan. Atribusi data: OpenStreetMap contributors, ODbL (2026).

**Tabel 4.1 Delapan titik studi**

| Node | Peran | Titik jalan | Lintang | Bujur |
| --- | --- | --- | --- | --- |
| A | Asal | Jalan sekitar Cikarang Dry Port | -6,268096 | 107,168503 |
| B | Transit | Cibarusah–Industri Pasir Gombong | -6,289487 | 107,152610 |
| C | Transit | Jababeka Raya–Jababeka IV | -6,290113 | 107,140949 |
| D | Transit | Inspeksi Kalimalang–Jababeka IV | -6,295153 | 107,138061 |
| E | Transit | Industri Utara 1–Industri Utara 2 | -6,297468 | 107,152459 |
| F | Transit | Industri Selatan–Niaga Raya | -6,300174 | 107,159276 |
| G | Transit | Kali Malang Jababeka–Tarum Barat 1 | -6,318729 | 107,160255 |
| H | Tujuan | Cikarang Baru Raya sekitar objek Kao | -6,321148 | 107,169383 |

Kode perhitungan/visualisasi: Lampiran G.4.

A dan H merupakan titik jalan sekitar fasilitas, bukan gerbang terverifikasi. Nama simpang adalah label analisis berdasarkan nama jalan yang bertemu pada node OSM, bukan klaim nama simpang resmi. Peran asal dan tujuan merupakan skenario akademik; tidak ada klaim transaksi pengiriman antara perusahaan yang disebut. Node ID dan sumber tiap titik tersedia pada lampiran keterlacakan.

## 4.2 Asumsi akses dan pembentukan graf

Skenario memakai kendaraan bermotor roda empat ringan. Jalan servis dan tol tidak termasuk. Akses eksplisit terbatas, akses/arah bersyarat, batas dimensi yang belum dapat dinilai, serta segmen yang menyentuh node penghalang dikeluarkan. Oneway dan arah bundaran diterapkan pada graf berarah. Akses kosong dianggap dapat dipertimbangkan dalam model, bukan bukti izin akses lapangan.

Seluruh way yang dirujuk 13 relasi restriction dikeluarkan secara konservatif. Ini bukan implementasi penuh mesin larangan belok dan dapat menghilangkan gerakan yang sebenarnya legal. Sebanyak 5.617 way lolos saringan, menghasilkan 66.087 arc jalan. Delapan titik berada dalam satu komponen berarah yang saling terjangkau.

Tiga belas pasangan koridor ditetapkan sebagai rancangan studi. Setiap arah dicari pada graf jalan berbobot, dengan enam titik studi lain dikeluarkan dari interior pencarian. Hasilnya 23 arah tersedia; BE, CE, dan DE tidak tersedia menurut aturan ini. Ini tidak menyatakan bahwa tidak ada jalan nyata antara lokasinya. Koridor dapat berbagi segmen; hasil rute hanya optimum pada graf studi terpilih.

## 4.3 Menghitung panjang mengikuti geometri jalan

Panjang setiap segmen antara node OSM berurutan dihitung dengan Haversine, lalu dijumlahkan sepanjang lintasan. φ adalah lintang dan λ pada persamaan ini adalah bujur, bukan parameter kedatangan pada Bab III; seluruh sudut dalam radian.

![(4.1) Komponen Haversine pada sepasang node geometri.](../Laporan/assets/rumus/hav1.png)

![(4.2) Panjang segmen dengan pendekatan bumi bola.](../Laporan/assets/rumus/hav2.png)

Contoh segmen awal AB: node 4987743803 (−6,2680964; 107,1685027) ke 6542744343 (−6,2684200; 107,1684518), way 564914941, panjang sekitar 36,419892 meter. Itu satu segmen penyusun, bukan keseluruhan AB. Pendekatan ini mengikuti polyline jalan, bukan garis lurus antarfasilitas, serta tidak memasukkan elevasi atau waktu tempuh.

**Tabel 4.2 Bobot koridor dua arah yang dihitung terpisah**

| Pasangan | Arah | Jarak (km) | Arah balik | Jarak (km) |
| --- | --- | --- | --- | --- |
| A–B | A → B | 4,250874 | B → A | 8,041101 |
| A–F | A → F | 6,184996 | F → A | 6,237846 |
| B–C | B → C | 2,098614 | C → B | 5,232655 |
| B–E | B → E | Tidak tersedia | E → B | 3,401763 |
| B–F | B → F | 3,004462 | F → B | 2,396245 |
| C–D | C → D | 3,636936 | D → C | 4,803430 |
| C–E | C → E | Tidak tersedia | E → C | 6,356741 |
| D–E | D → E | Tidak tersedia | E → D | 8,958686 |
| D–G | D → G | 3,680048 | G → D | 3,678472 |
| E–F | E → F | 1,063358 | F → E | 1,063358 |
| F–G | F → G | 4,298774 | G → F | 3,784313 |
| F–H | F → H | 4,883713 | H → F | 5,331286 |
| G–H | G → H | 2,408650 | H → G | 1,353241 |

Kode perhitungan/visualisasi: Lampiran G.5–G.6.

![Gambar 4.1 Geometri seluruh koridor studi. Arah dan bobot dibaca pada Tabel 4.2. Sumber: OpenStreetMap contributors (ODbL), https://www.openstreetmap.org/copyright.](../Hasil/Shortest_Path/peta_koridor_studi.png)

## 4.4 Dijkstra: perhitungan manual dan iterasi

Inisialisasi d(A)=0 dan label lain tak hingga. Setelah A diproses, B=4,250874 dan F=6,184996 km. Pilih B terlebih dahulu: C menjadi 4,250874+2,098614≈6,349488 km, sedangkan kandidat F melalui B sebesar 7,255336 km tidak mengganti F yang lebih pendek.

Pilih F karena 6,184996<6,349488. Relaksasi memberi E≈7,248354, G≈10,483770, dan H≈11,068709 km. H baru ditemukan dan belum permanen. C kemudian memberi D≈9,986424 km. Kandidat E-D≈16,207040, D-G≈13,666472, dan G-H≈12,892420 tidak memperbaiki label yang sudah ada. Urutan permanen adalah A, B, F, C, E, D, G, H.

**Tabel 4.3 Label jarak setelah setiap iterasi Dijkstra, dalam km**

| Iter. | Pilih | A | B | C | D | E | F | G | H |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Awal | 0,000 | ∞ | ∞ | ∞ | ∞ | ∞ | ∞ | ∞ |
| 1 | A | 0,000 | 4,251 | ∞ | ∞ | ∞ | 6,185 | ∞ | ∞ |
| 2 | B | 0,000 | 4,251 | 6,349 | ∞ | ∞ | 6,185 | ∞ | ∞ |
| 3 | F | 0,000 | 4,251 | 6,349 | ∞ | 7,248 | 6,185 | 10,484 | 11,069 |
| 4 | C | 0,000 | 4,251 | 6,349 | 9,986 | 7,248 | 6,185 | 10,484 | 11,069 |
| 5 | E | 0,000 | 4,251 | 6,349 | 9,986 | 7,248 | 6,185 | 10,484 | 11,069 |
| 6 | D | 0,000 | 4,251 | 6,349 | 9,986 | 7,248 | 6,185 | 10,484 | 11,069 |
| 7 | G | 0,000 | 4,251 | 6,349 | 9,986 | 7,248 | 6,185 | 10,484 | 11,069 |
| 8 | H | 0,000 | 4,251 | 6,349 | 9,986 | 7,248 | 6,185 | 10,484 | 11,069 |

Kode perhitungan/visualisasi: Lampiran G.7.

Pendahulu H adalah F dan pendahulu F adalah A. Penelusuran mundur H←F←A menghasilkan rute A→F→H. Jaraknya 6,184996401+4,883712641=11,068709042 km. Label yang diproses tidak perlu semuanya muncul dalam rute.

![Gambar 4.2 Rute optimum A-F-H pada geometri jalan, 11,069 km setelah pembulatan. Sumber: OpenStreetMap contributors (ODbL), https://www.openstreetmap.org/copyright.](../Hasil/Shortest_Path/peta_rute_terpendek.png)

## 4.5 Rute pembanding dan skenario perubahan

**Tabel 4.4 Lima lintasan sederhana terpendek pada graf studi**

| Peringkat | Rute | Jarak (km) |
| --- | --- | --- |
| 1 | A → F → H | 11,068709 |
| 2 | A → B → F → H | 12,139049 |
| 3 | A → F → G → H | 12,892420 |
| 4 | A → B → F → G → H | 13,962760 |
| 5 | A → B → C → D → G → H | 16,075122 |

Kode perhitungan/visualisasi: Lampiran G.8.

Dari 12 lintasan sederhana pada graf delapan titik, A-B-F-H dipilih sebagai pembanding karena merupakan lintasan terpendek berikutnya, bukan rute panjang yang dipilih untuk memperbesar penghematan. Selisihnya 12,139048815−11,068709042=1,070339772 km. Persentase penghematan terhadap pembanding adalah 1,070339772/12,139048815×100%=8,817328%. Ini penghematan jarak; biaya total dan waktu tidak diukur.

**Tabel 4.5 What-if pada jaringan rute**

| Kondisi | Rute optimum | Jarak (km) | Kenaikan (%) |
| --- | --- | --- | --- |
| Dasar | A-F-H | 11,068709 | 0 |
| Koridor F→H tidak tersedia | A-F-G-H | 12,892420 | 16,48 |
| Satu segmen fisik ditutup; bobot dicari ulang | A-F-H, lintasan fisik berubah | 11,821638 | 6,80 |

Kode perhitungan/visualisasi: Lampiran G.8.

Penutupan segmen fisik merupakan skenario hipotetis pada way 188855538, antara node 1994926463 dan 1994926461 di Jalan Cikarang Baru Raya, sepanjang sekitar 199,616 meter. Kedua arah pasangan node dikeluarkan dan seluruh bobot koridor dihitung ulang. Jarak FH berubah dari 4,883713 menjadi 5,636642 km, sehingga rute simpul tetap A-F-H tetapi lintasan jalan berbeda. Ini tidak berarti seluruh jalan atau lajur paralel ditutup.

## 4.6 Verifikasi dan rekomendasi rute

Dijkstra eksplisit, igraph Dijkstra, dan Bellman-Ford sebagai pemeriksaan tambahan menghasilkan nilai yang sama, dengan toleransi 0,000001 meter. Jejak dua koridor juga tersambung dan jumlah segmennya sama dengan total rute. Enumerasi 12 lintasan sederhana memberi nilai minimum yang sama. Shortest Path tugas tetap menggunakan Dijkstra.

Dalam lingkup model, pilih A-F-H untuk minimum jarak dan pertimbangkan A-F-G-H ketika edge FH tidak tersedia. A-B-F-H tidak menjadi cadangan kegagalan FH karena masih menggunakan FH. Rute alternatif juga belum terbukti terpisah secara fisik seluruhnya. Sebelum digunakan sebagai petunjuk operasional, akses dan kesesuaian kendaraan perlu diperiksa; pengecualian konservatif dapat membatasi ketepatan jarak optimum aktual.

# BAB V ANALISIS MAXIMUM FLOW SKENARIO ARMADA

## 5.1 Rancangan jaringan dan asumsi kapasitas

Sumber S, tujuan T, dan transit A-D membentuk jaringan proses distribusi abstrak. Setiap link memiliki kendaraan khusus yang tidak dipakai bersama link lain. Hari operasi diasumsikan 8 jam dan muatan satu unit standar per perjalanan. Waktu siklus mencakup berangkat, penanganan, kembali, dan persiapan. Semua angka berikut berstatus asumsi perencanaan yang dapat disunting, bukan data armada empiris.

![(5.1) Kapasitas link dari n kendaraan, H jam operasi, t menit siklus, dan q unit muatan per perjalanan.](../Laporan/assets/rumus/capacity.png)

**Tabel 5.1 Penurunan kapasitas dari asumsi armada**

| Link | Kendaraan | Siklus (menit) | Ritase/kendaraan | Muatan/trip | Kapasitas/hari |
| --- | --- | --- | --- | --- | --- |
| SA | 2 | 90 | 5 | 1 | 10 |
| SB | 2 | 120 | 4 | 1 | 8 |
| AB | 1 | 90 | 5 | 1 | 5 |
| AC | 1 | 60 | 8 | 1 | 8 |
| BC | 1 | 160 | 3 | 1 | 3 |
| BD | 3 | 160 | 3 | 1 | 9 |
| CD | 1 | 120 | 4 | 1 | 4 |
| CT | 2 | 120 | 4 | 1 | 8 |
| DT | 3 | 120 | 4 | 1 | 12 |

Kode perhitungan/visualisasi: Lampiran G.9.

Contoh S-A: floor(8×60/90)=5 perjalanan per kendaraan, sehingga kapasitas 2×5×1=10 unit/hari. Total alokasi seluruh link adalah 16 kendaraan. Model statis mengasumsikan fasilitas transit tidak memberi batas tambahan dan stok dapat menyeimbangkan aliran; bukan jadwal yang membuktikan setiap muatan menyelesaikan semua tahap pada hari kalender yang sama.

Jaringan ini tidak ditempel pada koridor Shortest Path. Sebanyak 874 dari 1.853 segmen berarah unik pada koridor jalan dipakai lebih dari satu koridor. Memberi kapasitas independen pada setiap koridor bisa menghitung sumber daya jalan yang sama berulang. Pemisahan jaringan proses dan asumsi kendaraan khusus menghindari klaim kapasitas jalan yang tidak didukung.

## 5.2 Formulasi dan alur Edmonds-Karp

Maksimalkan Z=fSA+fSB=fCT+fDT dengan 0≤fuv≤cuv. Pada A berlaku fSA=fAB+fAC; B: fSB+fAB=fBC+fBD; C: fAC+fBC=fCD+fCT; D: fBD+fCD=fDT. Tidak ada kehilangan barang. Seluruh aliran mula-mula nol, lalu BFS mencari jalur pada graf residual. Besarnya tambahan adalah residual terkecil sepanjang jalur.

**Tabel 5.2 Iterasi Edmonds-Karp kondisi dasar**

| Iter. | Jalur augmentasi | Residual sebelum | Tambahan | Kumulatif |
| --- | --- | --- | --- | --- |
| 1 | S-A-C-T | 10, 8, 8 | 8 | 8 |
| 2 | S-B-D-T | 8, 9, 12 | 8 | 16 |
| 3 | S-A-B-D-T | 2, 5, 1, 4 | 1 | 17 |
| 4 | S-A-B-C-D-T | 1, 4, 3, 4, 3 | 1 | 18 |

Kode perhitungan/visualisasi: Lampiran G.10–G.11.

## 5.3 Perhitungan manual dan residual

Iterasi 1 memakai S-A-C-T: min(10,8,8)=8. Aliran SA, AC, CT masing-masing menjadi 8; residual majunya 2, 0, 0 dan residual balik AS, CA, TC masing-masing 8. Iterasi 2 memakai S-B-D-T: min(8,9,12)=8. Total menjadi 16; residual SB=0, BD=1, DT=4.

Iterasi 3 memakai S-A-B-D-T dengan residual 2,5,1,4. Tambahan 1 membuat fSA=9, fAB=1, fBD=9, fDT=9; total 17. Iterasi 4 memakai S-A-B-C-D-T dengan residual 1,4,3,4,3. Tambahan 1 membuat fSA=10, fAB=2, fBC=1, fCD=1, fDT=10; total 18. Setelah itu kedua sisi keluar S tidak mempunyai residual maju, sehingga BFS tidak lagi mencapai T.

**Tabel 5.3 Kapasitas, aliran, dan residual akhir**

| Link | Kapasitas | Aliran | Residual maju | Residual balik |
| --- | --- | --- | --- | --- |
| SA | 10 | 10 | 0 | 10 |
| SB | 8 | 8 | 0 | 8 |
| AB | 5 | 2 | 3 | 2 |
| AC | 8 | 8 | 0 | 8 |
| BC | 3 | 1 | 2 | 1 |
| BD | 9 | 9 | 0 | 9 |
| CD | 4 | 1 | 3 | 1 |
| CT | 8 | 8 | 0 | 8 |
| DT | 12 | 10 | 2 | 10 |

Kode perhitungan/visualisasi: Lampiran G.10–G.11.

Keseimbangan dapat diperiksa langsung: A menerima 10 dan mengirim 2+8; B menerima 8+2 dan mengirim 1+9; C menerima 8+1 dan mengirim 1+8; D menerima 9+1 dan mengirim 10. T menerima 8+10=18, sama dengan S mengirim 10+8=18. Tabel ini adalah salah satu alokasi optimum; alokasi per sisi tidak harus unik.

![Gambar 5.1 Aliran/kapasitas optimum skenario armada. Sisi merah menunjukkan minimum cut; semua kapasitas merupakan asumsi perencanaan.](../Hasil/Maximum_Flow/diagram_aliran_maksimum.png)

## 5.4 Pembuktian optimum dan identifikasi bottleneck

Potongan {S} dan {A,B,C,D,T} memotong SA serta SB dengan kapasitas 10+8=18. Setiap aliran dibatasi 18 oleh potongan itu, sementara alokasi feasible sebesar 18 sudah ditemukan. Maka maximum flow=minimum cut=18 unit muatan standar/hari. Enumerasi 16 kemungkinan cut mengonfirmasi bahwa minimum cut dasar tersebut unik.

AC, BD, dan CT juga jenuh dalam alokasi yang ditampilkan. Kejenuhan saja tidak membuktikan bahwa penambahan di sana menaikkan throughput. Hambatan global dasar adalah kapasitas gabungan keluar sumber. Residual balik disediakan untuk merevisi alokasi, bukan untuk memodelkan perjalanan kosong yang sudah dimasukkan ke waktu siklus.

## 5.5 What-if dan rekomendasi peningkatan

**Tabel 5.4 Dampak perubahan alokasi armada**

| Skenario | Total kendaraan | Max flow/hari | Kenaikan (%) |
| --- | --- | --- | --- |
| Dasar | 16 | 18 | 0 |
| Tambahkan satu pada DT | 17 | 18 | 0 |
| Tambahkan satu pada SA | 17 | 20 | 11,11 |
| Tambahkan satu masing-masing SA, SB, BD, CT | 20 | 23 | 27,78 |

Kode perhitungan/visualisasi: Lampiran G.11.

Tambahan satu kendaraan DT meningkatkan kapasitas DT dari 12 ke 16, tetapi aliran tetap 18 karena batas sumber tidak berubah. Tambahan satu kendaraan SA meningkatkan kapasitas SA dari 10 ke 15 dan aliran menjadi 20. Hambatan bergeser: potongan {S,A,B} mempunyai AC+BC+BD=8+3+9=20, sedangkan kapasitas masuk T juga 8+12=20.

Paket empat kendaraan mengubah SA=15, SB=12, BD=12, dan CT=12; aliran menjadi 23. Salah satu minimum cut baru adalah AC+BC+BD=8+3+12=23. Skenario menunjukkan perlunya peningkatan terkoordinasi, tetapi belum membuktikan paket kendaraan paling murah atau paling sedikit untuk mencapai target tersebut.

Prioritaskan pemeriksaan kapasitas keluar sumber sebelum menambah sisi hilir yang masih mempunyai ruang. Sesudah perubahan, hitung ulang minimum cut karena hambatan dapat berpindah. Keputusan nyata tetap memerlukan biaya, ketersediaan armada, waktu siklus terverifikasi, dan kendala jadwal; hasil tidak menjadi anjuran pembelian kendaraan bagi perusahaan tertentu.

## 5.6 Verifikasi dan pendekatan jalan sebagai pendukung

Setiap augmentasi diperiksa terhadap kendala kapasitas dan konservasi. Hasil semua skenario sama dengan igraph max_flow dan minimum seluruh cut. Uji solver terpisah memaksa pemakaian arc balik dan menghasilkan 2 unit uji sebagaimana diharapkan. Implementasi sengaja dibatasi pada graf tanpa sisi paralel atau antiparalel seperti rancangan ini.

Perhitungan kapasitas jalan aktual belum dilakukan. Tag lajur tersedia pada 90 dari 165 way yang dipakai koridor; tag width dan capacity tidak tersedia, sementara est_width hanya ada pada 13 way. PKJI memerlukan faktor penyesuaian dan perlakuan per arah yang sesuai. Angka kapasitas fasilitas tahunan atau jumlah lajur tidak dapat langsung menjadi kapasitas barang setiap edge.

# BAB VI KESIMPULAN, REKOMENDASI, DAN REFLEKSI

## 6.1 Kesimpulan per metode

**Tabel 6.1 Ringkasan hasil dan batas keputusan**

| Metode | Hasil utama | Batas keputusan |
| --- | --- | --- |
| Teori antrean | Wq 16 menjadi 0,761905 menit dengan dua server | Parameter teoretis; belum optimasi biaya atau bukti operasi gudang |
| Shortest Path | A-F-H; 11,068709 km; penghematan jarak 8,817328% | 23 koridor dengan saringan konservatif, bukan seluruh jalan Cikarang |
| Maximum Flow | 18 unit/hari; minimum cut SA+SB; usulan perubahan dapat memberi 20 atau 23 | Skenario armada dengan unit muatan dinormalisasi, bukan kapasitas aktual |

Data lokal dan pembanding memperlihatkan pentingnya audit sebelum memakai rumus. Hitungan harus dibagi dengan lama pengamatan yang benar; SOP bukan otomatis rata-rata layanan; timestamp memerlukan pemeriksaan; dan model satu/dua server tidak harus cocok pada sistem nyata yang memakai beberapa petugas dan mengalami abandonment.

## 6.2 Rekomendasi terpadu dan kebutuhan lanjutan

Gunakan dua server sebagai opsi perbaikan waktu tunggu pada parameter tugas, lalu nilai biaya dan target layanan. Pada jaringan jalan studi, gunakan rute minimum jarak dengan alternatif yang sesuai jenis gangguan. Pada skenario kapasitas, arahkan peningkatan ke minimum cut dan hitung ulang aliran sesudah perubahan. Ketiga rekomendasi tidak membentuk satu prediksi numerik operasi nyata karena input, unit, dan objeknya berbeda.

Pengembangan berikutnya memerlukan timestamp layanan lokal, pengukuran waktu pelayanan, validasi asumsi distribusi, verifikasi akses jalan dan pintu fasilitas, serta data armada dan siklus yang benar-benar dicatat. Untuk menghubungkan kendaraan/jam, kilometer, dan unit muatan/hari dibutuhkan rasio muatan per kendaraan, jam operasi, serta batas sumber daya bersama.

## 6.3 Jawaban pertanyaan reflektif 41–45

### 41. Mengapa teori antrean penting dalam keputusan operasional?

Teori antrean menghubungkan variasi kedatangan, kecepatan pelayanan, dan jumlah server dengan waktu tunggu serta jumlah pelanggan yang menumpuk. Manajemen dapat menilai pertukaran antara biaya fasilitas dan kualitas layanan. Pada model tugas, utilisasi 80% masih menghasilkan tunggu 16 menit; kestabilan saja tidak menjamin pelayanan sesuai target.

### 42. Bagaimana Shortest Path membantu mengurangi biaya distribusi?

Algoritma memilih rute dengan total bobot minimum sehingga dapat mengurangi komponen biaya yang bertambah dengan jarak, jika biaya per kilometer dianggap tetap. Pada studi ini, selisih 1,070340 km terhadap pembanding berarti penghematan jarak 8,817328%. Penghematan biaya total tidak otomatis sama karena tarif, bahan bakar, kemacetan, tol, dan waktu belum diukur.

### 43. Apa perbedaan tujuan Shortest Path dan Maximum Flow?

Shortest Path meminimalkan akumulasi bobot satu lintasan dari asal ke tujuan. Maximum Flow memaksimalkan total volume yang dapat melalui beberapa lintasan dengan kapasitas dan konservasi sebagai kendala. Rute terpendek menghasilkan ukuran kilometer, sedangkan Maximum Flow pada model ini menghasilkan unit muatan standar/hari.

### 44. Apakah rute terpendek selalu memberi kapasitas maksimum?

Tidak. Sebagai ilustrasi matematika, dua jalur terpisah menghubungkan S ke T: jalur pertama sepanjang 2 km berkapasitas 1 unit/hari, dan jalur kedua 4 km berkapasitas 10 unit/hari. Jalur terpendek hanya mampu 1 unit/hari, sedangkan jaringan dapat mengalirkan 11 unit/hari melalui keduanya. Jarak pendek tidak menetapkan kapasitas besar; contoh ini ilustrasi, bukan data penelitian tambahan.

### 45. Bagaimana ketiga metode dapat diintegrasikan?

Teori antrean mengevaluasi kapasitas pelayanan di titik penerimaan atau pemuatan. Shortest Path membantu memilih lintasan yang efisien untuk kendaraan yang sudah dilayani. Maximum Flow menilai apakah jaringan mempunyai kapasitas cukup untuk target muatan. Integrasinya memerlukan unit dan sumber daya yang konsisten: pelayanan membatasi keberangkatan, ruas bersama membatasi transportasi, dan tujuan membatasi penerimaan. Data penelitian ini belum cukup untuk menghitung satu model terpadu end-to-end, tetapi ketiga hasil memberi kerangka keputusan yang saling melengkapi.

# DAFTAR PUSTAKA

Antonov, M., Csárdi, G., Horvát, S., dkk. (2023). igraph enables fast and robust network analysis across programming languages. arXiv:2311.10260. https://doi.org/10.48550/arXiv.2311.10260

Brown, L., Gans, N., Mandelbaum, A., Sakov, A., Shen, H., Zeltyn, S., & Zhao, L. (2005). Statistical analysis of a telephone call center: A queueing-science perspective. Journal of the American Statistical Association, 100(469), 36–50. https://doi.org/10.1198/016214504000001808

Csárdi, G., & Nepusz, T. (2006). The igraph software package for complex network research. InterJournal, Complex Systems, 1695. https://igraph.org

Csardi, G., Nepusz, T., Traag, V., dkk. (2026). igraph: Network Analysis and Visualization in R, versi 2.2.1. https://doi.org/10.5281/zenodo.7682609

Direktorat Jenderal Bina Marga. (2023). 09/P/BM/2023 Pedoman Kapasitas Jalan Indonesia. https://binamarga.pu.go.id/index.php/nspk/detail/09pbm2023-pedoman-kapasitas-jalan-indonesia-

Guedj, I., & Mandelbaum, A. (2000). Anonymous Bank Call-Center Data: Documentation, 9 Februari 2000. Technion. Salinan dokumentasi dan log November 1999 diperoleh melalui mirror publik. https://github.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/tree/main/data

Hoerunisa, I., & Sukanta. (2021). Penerapan model antrian multi channel-single phase pada SPBU Sempu Jurong Cikarang Utara. UNISTEK, 8(1), 11–17. https://doi.org/10.33592/unistek.v8i1.1202

Instruksi Tugas Operasi Riset. (t.t.). Analisis dan Optimasi Sistem Berdasarkan Studi Kasus. Dokumen penugasan, 7 halaman.

Leiserson, C. E., dkk. (2015). Network Flow & Applications, Lecture 14. MIT 6.046J/18.401J. https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/bdafe05f4f3c20cabfd08d2fbd099f63_MIT6_046JS15_lec14A.pdf

OpenStreetMap contributors. (2026). Data titik dan jalan sekitar Jababeka, Cikarang. Snapshot 22 Desember 2026 melalui Overpass API. Open Database License. https://www.openstreetmap.org/copyright

OpenStreetMap Wiki contributors. (t.t.). Overpass API/Overpass QL; Key:access; Key:oneway; Relation:restriction. Diakses 22 Desember 2026. https://wiki.openstreetmap.org/wiki/Overpass_API/Overpass_QL

R Core Team. (2025). R: A language and environment for statistical computing, versi yang digunakan 4.5.2. R Foundation for Statistical Computing. https://www.R-project.org/

Wu, C. (2026). Queuing models: Stochastic throughput. MIT 1.041/1.200 Transportation: Foundations and Methods, Spring 2026. https://web.mit.edu/1.041/www/lectures/L8-queuing-models-2026sp.pdf

# LAMPIRAN A. DATA LOKAL DAN BUKTI SUMBER

Transkripsi Tabel 1 sumber SPBU, halaman PDF 4/halaman jurnal 14. Sembilan baris adalah interval pengamatan, bukan sembilan kendaraan. File PDF dan gambar halaman sumber disimpan pada Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/. Metadata unduhan mencatat URL penerbit dan checksum.

**Tabel A.1 Sembilan interval pengamatan lokal**

| Tanggal | Mulai | Selesai | Durasi (jam) | Jumlah |
| --- | --- | --- | --- | --- |
| 2020-12-10 | 07:00 | 08:00 | 1 | 31 |
| 2020-12-10 | 16:00 | 17:00 | 1 | 54 |
| 2020-12-10 | 19:00 | 20:00 | 1 | 27 |
| 2020-12-11 | 07:00 | 08:00 | 1 | 63 |
| 2020-12-11 | 16:00 | 17:00 | 1 | 38 |
| 2020-12-11 | 19:00 | 20:00 | 1 | 58 |
| 2020-12-12 | 07:00 | 08:00 | 1 | 44 |
| 2020-12-12 | 16:00 | 17:00 | 1 | 58 |
| 2020-12-12 | 19:00 | 20:00 | 1 | 61 |

Sumber PDF: https://ejournal.unis.ac.id/index.php/UNISTEK/article/download/1202/921. Checksum MD5 arsip sumber: 02902d0f010f640f5d966c3d397bad9d. Gambar halaman disediakan sebagai bukti pemeriksaan, bukan dokumentasi lapangan penulis.

# LAMPIRAN B. CONTOH 30 KEJADIAN PEMBANDING

Seluruh baris bertanggal 9 November 1999, tipe PS. Kedatangan adalah waktu keluar VRU; mulai dan selesai adalah timestamp pelayanan asli. Baris sumber merujuk nomor baris file november.txt termasuk header. Tidak ada ID pelanggan atau nama petugas dalam tabel. Sampel kronologis tersaring ini untuk ilustrasi, bukan dasar menghitung lambda kohor.

**Tabel B.1 Tiga timestamp asli dan durasi dari selisihnya**

| No. | Datang | Mulai | Selesai | Tunggu (dtk) | Layanan (dtk) | Baris sumber |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 12:00:40 | 12:01:29 | 12:03:15 | 49 | 106 | 2245 |
| 2 | 12:03:57 | 12:04:00 | 12:04:39 | 3 | 39 | 21721 |
| 3 | 12:04:00 | 12:04:09 | 12:06:10 | 9 | 121 | 34874 |
| 4 | 12:04:17 | 12:04:33 | 12:05:49 | 16 | 76 | 3940 |
| 5 | 12:04:17 | 12:04:44 | 12:05:22 | 27 | 38 | 24961 |
| 6 | 12:04:41 | 12:05:26 | 12:06:12 | 45 | 46 | 7362 |
| 7 | 12:05:54 | 12:05:56 | 12:06:15 | 2 | 19 | 19997 |
| 8 | 12:07:44 | 12:08:07 | 12:10:59 | 23 | 172 | 36639 |
| 9 | 12:07:54 | 12:10:46 | 12:12:12 | 172 | 86 | 26718 |
| 10 | 12:12:23 | 12:13:36 | 12:15:34 | 73 | 118 | 23441 |
| 11 | 12:12:54 | 12:13:14 | 12:14:06 | 20 | 52 | 11454 |
| 12 | 12:15:16 | 12:15:24 | 12:18:00 | 8 | 156 | 2246 |
| 13 | 12:15:57 | 12:17:13 | 12:18:51 | 76 | 98 | 18463 |
| 14 | 12:15:58 | 12:16:08 | 12:19:44 | 10 | 216 | 9710 |
| 15 | 12:19:42 | 12:21:31 | 12:26:21 | 109 | 290 | 33440 |
| 16 | 12:19:49 | 12:21:39 | 12:22:49 | 110 | 70 | 31985 |
| 17 | 12:20:03 | 12:20:16 | 12:21:05 | 13 | 49 | 28475 |
| 18 | 12:20:14 | 12:20:31 | 12:21:24 | 17 | 53 | 36640 |
| 19 | 12:20:17 | 12:21:10 | 12:22:43 | 53 | 93 | 26719 |
| 20 | 12:21:20 | 12:21:53 | 12:24:17 | 33 | 144 | 38370 |
| 21 | 12:21:47 | 12:21:58 | 12:23:11 | 11 | 73 | 13456 |
| 22 | 12:22:46 | 12:22:49 | 12:24:13 | 3 | 84 | 508 |
| 23 | 12:27:40 | 12:28:20 | 12:31:15 | 40 | 175 | 36641 |
| 24 | 12:30:25 | 12:30:25 | 12:33:56 | 0 | 211 | 31986 |
| 25 | 12:35:16 | 12:35:21 | 12:37:11 | 5 | 110 | 9712 |
| 26 | 12:39:05 | 12:39:10 | 12:42:11 | 5 | 181 | 36642 |
| 27 | 12:40:56 | 12:41:47 | 12:53:38 | 51 | 711 | 33442 |
| 28 | 12:41:50 | 12:42:08 | 12:42:52 | 18 | 44 | 38372 |
| 29 | 12:43:06 | 12:43:36 | 12:48:05 | 30 | 269 | 510 |
| 30 | 12:43:45 | 12:45:04 | 12:48:36 | 79 | 212 | 23444 |

Kolom q_time sistem yang terpisah tersedia pada CSV dan dapat berbeda sedikit dari selisih timestamp. Log mentah November memuat 41.019 baris; data tahap agen yang sudah dibuang identitasnya memuat 38.891 baris. Untuk lampiran digital, gunakan contoh_30_kejadian_bank.csv dan kohor_bank_1999_11_09_12_13_PS.csv, bukan log asli yang masih mempunyai kolom identitas.

# LAMPIRAN C. KETERLACAKAN JARINGAN DAN HASIL

**Tabel C.1 ID node OSM dan label penelitian**

| Label | Node OSM | Sumber |
| --- | --- | --- |
| A | 4987743803 | https://www.openstreetmap.org/node/4987743803 |
| B | 1285642696 | https://www.openstreetmap.org/node/1285642696 |
| C | 1995413272 | https://www.openstreetmap.org/node/1995413272 |
| D | 1995532414 | https://www.openstreetmap.org/node/1995532414 |
| E | 1766017868 | https://www.openstreetmap.org/node/1766017868 |
| F | 1994925860 | https://www.openstreetmap.org/node/1994925860 |
| G | 6310218508 | https://www.openstreetmap.org/node/6310218508 |
| H | 4881067022 | https://www.openstreetmap.org/node/4881067022 |

Snapshot basis OSM jalan: 2026-12-22T00:10:17Z. Waktu unduh arsip: 2026-12-22 00:11:26 UTC. MD5 file jalan: fe4d60709c0a79ff09872486426a4538. Data jalan dipulihkan dari respons tersimpan yang valid setelah masalah pembacaan encoding, sehingga waktu mulai permintaan tidak diisi ulang dengan angka yang tidak tercatat. Metadata sumber tetap disimpan.

**Tabel C.2 Berkas yang mendasari angka utama**

| Hasil | Berkas relatif terhadap folder tugas |
| --- | --- |
| Bobot koridor | [Data/Olahan/Cikarang/Edges_koridor.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Edges_koridor.csv) |
| Jejak seluruh segmen | [Data/Olahan/Cikarang/jejak_segmen_edges.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) |
| Asumsi kapasitas armada | [Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) |
| Kinerja antrean | [Hasil/Teori_Antrian/perbandingan_dasar.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Hasil/Teori_Antrian/perbandingan_dasar.csv) |
| Audit probabilitas antrean | [Hasil/Teori_Antrian/verifikasi_birth_death.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Hasil/Teori_Antrian/verifikasi_birth_death.csv) |
| Verifikasi Dijkstra | [Hasil/Shortest_Path/verifikasi_dijkstra.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Hasil/Shortest_Path/verifikasi_dijkstra.csv) |
| Aliran dan residual | [Hasil/Maximum_Flow/aliran_dan_residual.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Hasil/Maximum_Flow/aliran_dan_residual.csv) |
| Hasil semua cut | [Hasil/Maximum_Flow/semua_cut.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Hasil/Maximum_Flow/semua_cut.csv) |

Data turunan OpenStreetMap diberi atribusi OpenStreetMap contributors dan mengikuti ketentuan ODbL: https://www.openstreetmap.org/copyright. Dokumentasi bank meminta atribusi dan pemberitahuan kepada pengelola; atribusi dicantumkan, tetapi asisten tidak mengirim pesan kepada pihak luar. Penulis perlu memperhatikan tindak lanjut tersebut ketika memakai data pada laporan akhir.

# LAMPIRAN D. REPRODUKSI PERHITUNGAN R

Buka Operasi_Riset.Rproj, kemudian jalankan skrip dari folder utama. Tidak diperlukan sf untuk alur yang digunakan. Paket yang dipakai tersedia pada komputer saat pemeriksaan. Versi: R 4.5.2, igraph 2.2.1, jsonlite 2.0.0, dan readxl 1.5.0. Peringatan locale pada startup R tidak menghentikan perhitungan, tetapi penulisan file teks ditetapkan UTF-8 bila diperlukan.

**Tabel D.1 Urutan perhitungan luring setelah data tersedia**

| Tahap | Skrip R | Input dan output utama |
| --- | --- | --- |
| Antrean | [Kode/09_teori_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R) | Parameter skenario → indikator, what-if, audit birth-death |
| Pemilihan titik | [Kode/04_pilih_titik_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R) | Snapshot OSM → delapan titik |
| Bobot koridor | [Kode/05_susun_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R) | Geometri dan saringan → Edges dan jejak segmen |
| Visual koridor | [Kode/06_visualisasi_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R) | Objek jaringan → tabel dan peta |
| Dijkstra | [Kode/07_dijkstra_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R) | Edges → iterasi, rute, verifikasi |
| Alternatif | [Kode/08_alternatif_whatif_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R) | Jaringan → perbandingan dan penutupan |
| Data sekunder | [Kode/14_bandingkan_data_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R) | SPBU/log bank → audit, kohor, contoh 30 |
| Kapasitas | [Kode/15_siapkan_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R) | Asumsi armada → kapasitas/hari |
| Maximum Flow | [Kode/16_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R) | Kapasitas → augmentasi, residual, cut, what-if |

```r
source("Kode/09_teori_antrian.R")
source("Kode/04_pilih_titik_cikarang.R")
source("Kode/05_susun_edges_cikarang.R")
source("Kode/06_visualisasi_edges_cikarang.R")
source("Kode/07_dijkstra_cikarang.R")
source("Kode/08_alternatif_whatif_cikarang.R")
source("Kode/14_bandingkan_data_antrian.R")
source("Kode/15_siapkan_maximum_flow.R")
source("Kode/16_maximum_flow.R")
```

Skrip unduhan 02, 10, dan 13 dipakai hanya jika ingin mengambil ulang sumber melalui internet; snapshot baru bisa berbeda. Skrip 11–12 adalah audit kandidat Nigeria yang tidak dipilih sebagai pembanding utama. Laporan tidak memerlukan penggabungan atau pemakaian kandidat tersebut. Kode lengkap beserta komentar berada di folder Kode; cuplikan di bawah membantu membaca proses utama.

## D.1 Fungsi ukuran kinerja antrean

```r
# M/M/c dengan antrean bersama, server identik, dan populasi/kapasitas tak terbatas.
# mu adalah kapasitas SATU server per jam. Waktu keluaran jam dan menit.
antrian_mmc <- function(lambda, mu, c) {
  stopifnot(length(lambda) == 1, length(mu) == 1, length(c) == 1,
            is.finite(lambda), is.finite(mu), is.finite(c),
            lambda >= 0, mu > 0, c >= 1, c == as.integer(c))
  a <- lambda/mu
  rho <- lambda/(c*mu)
  stable <- rho < 1
  row <- data.frame(model = paste0("M/M/", c), lambda_per_jam = lambda,
    mu_per_server_per_jam = mu, jumlah_server = c,
    kapasitas_total_per_jam = c*mu, rho = rho, stabil = stable,
    utilisasi_per_server = if (stable) rho else NA_real_,
    P0 = NA_real_, P_tunggu = NA_real_, Lq = NA_real_, Ls = NA_real_,
    Wq_jam = NA_real_, Ws_jam = NA_real_, Wq_menit = NA_real_, Ws_menit = NA_real_)
  if (!stable) return(row)  # Tidak ada distribusi stasioner normalizable.
  if (lambda == 0) {
    row$P0 <- 1; row$P_tunggu <- 0; row$Lq <- 0; row$Ls <- 0
    row$Wq_jam <- 0; row$Ws_jam <- 1/mu
  } else {
    finite_sum <- sum(a^(0:(c-1))/factorial(0:(c-1)))
    tail <- a^c/(factorial(c)*(1-rho))
    row$P0 <- 1/(finite_sum+tail)
    row$P_tunggu <- tail*row$P0
    row$Lq <- row$P_tunggu*rho/(1-rho)
    row$Ls <- row$Lq+a
    row$Wq_jam <- row$Lq/lambda
    row$Ws_jam <- row$Wq_jam+1/mu
  }
  row$Wq_menit <- 60*row$Wq_jam
  row$Ws_menit <- 60*row$Ws_jam
  row
}
```

## D.2 Inisialisasi dan relaksasi Dijkstra

```r
d <- setNames(rep(Inf, length(labels)), labels)
d["A"] <- 0
p <- setNames(rep(NA_character_, length(labels)), labels)
fixed <- setNames(rep(FALSE, length(labels)), labels)
# Pada setiap langkah: pilih u belum permanen dengan d terkecil.
# Untuk setiap sisi u -> v, jika v belum permanen:
candidate <- d[u] + bobot_uv
if (candidate < d[v]) {
  d[v] <- candidate
  p[v] <- u
}
# Berhenti ketika H permanen; telusuri p dari H kembali ke A.
```

Cuplikan D.2 adalah pseudokode R untuk menjelaskan relaksasi, bukan skrip mandiri. Implementasi lengkap yang dapat dijalankan, penanganan pilihan simpul, dan penyimpanan tabel berada di [Kode/07_dijkstra_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R).

## D.3 Pembaruan aliran dan residual

```r
R <- C - F
# BFS memilih path yang semua residualnya positif.
delta <- min(residuals)
for (i in seq_along(from)) {
  F[from[i], to[i]] <- F[from[i], to[i]] + delta
  F[to[i], from[i]] <- F[to[i], from[i]] - delta
}
# F antisimetri, sehingga pembaruan balik memungkinkan revisi alokasi.
# Pemeriksaan: konservasi, kapasitas, dan tidak ada jalur residual
# ketika algoritma selesai. Lihat Kode/lib/edmonds_karp.R.
```

Kode ditujukan untuk jaringan tanpa sisi paralel/antiparalel. Pada data ini, validasi perhitungan mencakup keseimbangan setiap augmentasi, pemeriksaan dengan igraph, enumerasi cut, serta uji pembatalan melalui arc balik. Semua hasil numerik yang ditampilkan di badan laporan dibaca dari CSV hasil R, bukan diketik ulang sebagai hasil simulasi baru.

# LAMPIRAN E. DEKLARASI PENGGUNAAN AI

**Tabel E.1 Deklarasi bantuan AI pada pengerjaan individu**

| Pertanyaan | Jawaban |
| --- | --- |
| Menggunakan AI generatif? | Ya. |
| Nama alat | ChatGPT/Codex dari OpenAI. |
| Tujuan penggunaan | Memahami konsep, meninjau sumber, mengusulkan model/asumsi, menyusun dan memeriksa kode R, membantu perhitungan serta visualisasi, dan menyusun draf laporan. |
| Contoh prompt utama | “Periksa apakah data di folder sudah sesuai”; “lanjut ke tahap selanjutnya”; permintaan perbandingan M/M/1–M/M/2, Dijkstra, Edmonds-Karp, dan penyusunan laporan. |
| Bagian yang dibantu | Audit dataset, pemilihan titik awal, usulan asumsi armada, implementasi algoritma, penjelasan manual, interpretasi awal, referensi, dan draf BAB I–VI. |
| Verifikasi yang telah tersedia | Skrip R, rekursi birth-death, pemeriksaan Little, pembandingan Dijkstra/igraph, pengecekan jejak segmen, konservasi aliran, enumerasi cut, dan uji arc balik. Ini pemeriksaan komputasi, bukan bukti verifikasi pribadi penulis. |
| Status data | Tidak ada observasi mandiri yang diklaim. Data empiris berasal dari sumber sekunder; seluruh kapasitas armada dilabeli asumsi perencanaan. |
| Tanggung jawab penulis | Penulis bertanggung jawab meninjau keakuratan, memahami perhitungan, menilai asumsi dan rekomendasi, serta memastikan penggunaan bantuan sesuai ketentuan tugas. |

Pernyataan yang diisi setelah tinjauan pribadi: Saya, Carol Dupino Pereira (NIM 52250051), telah memeriksa data, perhitungan, analisis, sumber, dan kesimpulan laporan ini serta dapat mempertanggungjawabkannya. Pernyataan ini belum ditandatangani pada tahap draf dan tidak dianggap sudah dipenuhi oleh pemeriksaan otomatis.

Tanggal tinjauan penulis: ........................................

Tanda tangan penulis: ........................................

Nama: Carol Dupino Pereira

# LAMPIRAN F. KELENGKAPAN DAN TINJAUAN PENULIS

**Tabel F.1 Pemetaan keluaran terhadap kebutuhan tugas**

| Kebutuhan | Status dalam draf |
| --- | --- |
| Pengerjaan individu | Identitas dan narasi individu tersedia. |
| Ketiga metode | BAB III, IV, dan V tersedia. |
| Rumus dan contoh manual | M/M/1-M/M/2, iterasi Dijkstra, serta empat augmentasi dijelaskan. |
| Data sekunder dan bukti | Sumber lokal, log pembanding, metadata OSM, dan arsip dokumen tersedia. |
| Minimal 30 catatan | 30 contoh lengkap tersedia dari bank luar Cikarang; bukan 30 observasi lokal atau mandiri. |
| Jaringan lokasi nyata | Delapan titik jalan ber-ID OSM; pintu dan akses aktual belum diverifikasi. |
| Dasar kapasitas | Asumsi armada ditulis terbuka; belum kapasitas aktual perusahaan. |
| What-if dan rekomendasi | Tersedia pada setiap metode, dengan batas kesimpulan. |
| Refleksi 41–45 | Tersedia di BAB VI. |
| Deklarasi AI | Terisi menurut bantuan yang digunakan; pernyataan pribadi menunggu tinjauan/tanda tangan. |
| File perhitungan | Skrip R dan data ada di folder proyek; daftar reproduksi pada Lampiran D. |
| Presentasi | Belum dibuat pada tahap penyusunan laporan ini. |

Rubrik terbaru bagian K menilai identifikasi/model 10%, kualitas data/validasi 15%, rumus 15%, hitung manual/verifikasi 20%, interpretasi/rekomendasi 10%, laporan/visual/sumber 10%, dan presentasi/pemahaman 20%. Daftar ini membantu tinjauan, bukan pernyataan bahwa nilai penuh atau persetujuan dosen telah diperoleh.

Sebelum pengumpulan, penulis perlu mengulang contoh manual, menjalankan skrip yang relevan, meninjau pemilihan titik dan asumsi kapasitas, memeriksa penerimaan penyesuaian data sekunder, serta mengisi tanggal dan tanda tangan deklarasi. Tidak ada klaim bahwa pemahaman individu sudah diuji melalui tanya jawab.

# LAMPIRAN G. KODE R LENGKAP PERHITUNGAN DAN VISUALISASI

Penyajian mengikuti notebook: cell In berisi kode R dan cell Out berisi output aktual dari eksekusi ulang. Gambar hasil tampil setelah cell yang membuatnya. Notebook interaktif tersedia sebagai HTML dan IPYNB di folder Laporan. Tidak ada output eksekusi yang dikarang. Kode berikut ditampilkan lengkap dari berkas R proyek, termasuk fungsi pendukung, perhitungan, verifikasi, serta perintah pembentukan tabel dan gambar. Jalankan dari folder utama sesuai urutan Lampiran D; nomor bagian di sini disusun menurut metode. Data masukan harus tersedia. Kode pengunduhan hanya dijalankan jika diperlukan; pengambilan ulang dapat menghasilkan snapshot berbeda.

Baris yang panjang dipenggal secara visual agar muat pada PDF. Untuk menjalankan atau menyalin kode secara utuh, gunakan berkas .R asli atau blok kode pada naskah Markdown. Pemenggalan PDF bukan penambahan langkah algoritma. Skrip audit kandidat Nigeria yang tidak dipakai pada hasil akhir tidak disertakan di sini.

**Tabel G.1 Indeks kode lengkap**

| Bagian | Berkas R | Isi |
| --- | --- | --- |
| G.1 | [Kode/lib/antrian_mmc.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/antrian_mmc.R) | Fungsi M/M/c dan verifikasi birth-death |
| G.2 | [Kode/09_teori_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R) | Perhitungan antrean, what-if, tabel, dan grafik sensitivitas |
| G.3 | [Kode/14_bandingkan_data_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R) | Audit data sekunder, contoh 30 kejadian, dan visualisasi |
| G.4 | [Kode/04_pilih_titik_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R) | Pemilihan titik dan peta lokasi |
| G.5 | [Kode/05_susun_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R) | Perhitungan bobot jalan dan pembentukan koridor |
| G.6 | [Kode/06_visualisasi_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R) | Tabel dan peta jaringan koridor |
| G.7 | [Kode/07_dijkstra_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R) | Iterasi Dijkstra, verifikasi, tabel, dan peta rute |
| G.8 | [Kode/08_alternatif_whatif_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R) | Rute alternatif, penutupan jalan, tabel, dan peta |
| G.9 | [Kode/15_siapkan_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R) | Kapasitas armada dan diagram jaringan awal |
| G.10 | [Kode/lib/edmonds_karp.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/edmonds_karp.R) | Edmonds-Karp, residual, konservasi, dan enumerasi cut |
| G.11 | [Kode/16_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R) | Maximum Flow, verifikasi, what-if, tabel, dan diagram |
| G.12 | [Kode/17_rumus_laporan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/17_rumus_laporan.R) | Rendering persamaan matematika |
| G.13 | [Kode/00_periksa_lingkungan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/00_periksa_lingkungan.R) | Pemeriksaan lingkungan R |
| G.14 | [Kode/02_ambil_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/02_ambil_data_cikarang.R) | Pengambilan snapshot OSM |
| G.15 | [Kode/03_periksa_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/03_periksa_data_cikarang.R) | Audit snapshot OSM |
| G.16 | [Kode/10_ambil_sumber_antrian_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/10_ambil_sumber_antrian_cikarang.R) | Pengambilan sumber antrean lokal |
| G.17 | [Kode/13_ambil_callcenter_pembanding.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/13_ambil_callcenter_pembanding.R) | Pengambilan sumber pembanding bank |

## G.1 Fungsi M/M/c dan verifikasi birth-death

Berkas: [Kode/lib/antrian_mmc.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/antrian_mmc.R). Kode sumber asli ditampilkan berikut.

**In [1]**

```r
# M/M/c dengan antrean bersama, server identik, dan populasi/kapasitas tak terbatas.
# mu adalah kapasitas SATU server per jam. Waktu keluaran jam dan menit.
antrian_mmc <- function(lambda, mu, c) {
  stopifnot(length(lambda) == 1, length(mu) == 1, length(c) == 1,
            is.finite(lambda), is.finite(mu), is.finite(c),
            lambda >= 0, mu > 0, c >= 1, c == as.integer(c))
  a <- lambda/mu
  rho <- lambda/(c*mu)
  stable <- rho < 1
  row <- data.frame(model = paste0("M/M/", c), lambda_per_jam = lambda,
    mu_per_server_per_jam = mu, jumlah_server = c,
    kapasitas_total_per_jam = c*mu, rho = rho, stabil = stable,
    utilisasi_per_server = if (stable) rho else NA_real_,
    P0 = NA_real_, P_tunggu = NA_real_, Lq = NA_real_, Ls = NA_real_,
    Wq_jam = NA_real_, Ws_jam = NA_real_, Wq_menit = NA_real_, Ws_menit = NA_real_)
  if (!stable) return(row)  # Tidak ada distribusi stasioner normalizable.
  if (lambda == 0) {
    row$P0 <- 1; row$P_tunggu <- 0; row$Lq <- 0; row$Ls <- 0
    row$Wq_jam <- 0; row$Ws_jam <- 1/mu
  } else {
    finite_sum <- sum(a^(0:(c-1))/factorial(0:(c-1)))
    tail <- a^c/(factorial(c)*(1-rho))
    row$P0 <- 1/(finite_sum+tail)
    row$P_tunggu <- tail*row$P0
    row$Lq <- row$P_tunggu*rho/(1-rho)
    row$Ls <- row$Lq+a
    row$Wq_jam <- row$Lq/lambda
    row$Ws_jam <- row$Wq_jam+1/mu
  }
  row$Wq_menit <- 60*row$Wq_jam
  row$Ws_menit <- 60*row$Ws_jam
  row
}

# Verifikasi independen melalui rekursi birth-death, bukan substitusi rumus Erlang-C.
# q_n/q_(n-1)=lambda/(min(n,c)*mu); normalisasi dan hitung harapan dari p_n.
verifikasi_birth_death <- function(lambda, mu, c) {
  stopifnot(lambda >= 0, mu > 0, c >= 1, lambda < c*mu)
  q <- numeric(100001); q[1] <- 1
  last <- 0L
  if (lambda > 0) for (n in seq_len(100000L)) {
    q[n+1] <- q[n]*lambda/(min(n, c)*mu)
    last <- n
    if (n > c && q[n+1] < 1e-18) break
    if (n == 100000L) stop("Truncation belum konvergen.")
  }
  q <- q[seq_len(last+1)]; p <- q/sum(q); states <- 0:last
  lq <- sum(p*pmax(states-c, 0)); ls <- sum(p*states)
  wq <- if (lambda > 0) lq/lambda else 0
  data.frame(P0 = p[1], P_tunggu = sum(p[states >= c]), Lq = lq, Ls = ls,
    Wq_jam = wq, Ws_jam = wq+1/mu,
    rata_server_sibuk = sum(p*pmin(states, c)),
    jumlah_probabilitas = sum(p), batas_state = last)
}
```

**Out [1]**

```text
Selesai tanpa output teks; fungsi/objek telah tersedia.
```

## G.2 Perhitungan antrean, what-if, tabel, dan grafik sensitivitas

Berkas: [Kode/09_teori_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R). Kode sumber asli ditampilkan berikut.

**In [2]**

```r
# Perbandingan M/M/1-M/M/2 dan what-if berbasis parameter soal.
# Bukan data observasi Cikarang; tidak menghasilkan kejadian kedatangan rekaan.
stopifnot(file.exists("Operasi_Riset.Rproj"))
source("Kode/lib/antrian_mmc.R")
input <- read.csv("Data/Referensi/Teori_Antrian/parameter_skenario.csv")
out <- "Hasil/Teori_Antrian"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
results <- do.call(rbind, lapply(seq_len(nrow(input)), function(i) {
  r <- antrian_mmc(input$lambda_per_jam[i], input$mu_per_server_per_jam[i], input$jumlah_server[i])
  cbind(skenario = input$skenario[i], jenis_data = input$jenis_data[i], r)
}))
write.csv(results, file.path(out, "hasil_semua_skenario.csv"), row.names = FALSE, na = "")
base <- results[results$skenario == "dasar", ]
write.csv(base, file.path(out, "perbandingan_dasar.csv"), row.names = FALSE)

# Pemeriksaan matematis yang berbeda: rekursi probabilitas stasioner.
checks <- list()
for (i in which(results$stabil)) {
  r <- results[i, ]
  reference <- verifikasi_birth_death(r$lambda_per_jam, r$mu_per_server_per_jam, r$jumlah_server)
  fields <- c("P0", "P_tunggu", "Lq", "Ls", "Wq_jam", "Ws_jam")
  for (f in fields) {
    error <- abs(r[[f]]-reference[[f]])
    stopifnot(error < 1e-10)
    checks[[length(checks)+1]] <- data.frame(skenario = r$skenario, model = r$model,
      indikator = f, rumus = r[[f]], rekursi = reference[[f]], selisih_absolut = error)
  }
  stopifnot(abs(reference$jumlah_probabilitas-1) < 1e-12,
    abs(reference$rata_server_sibuk-r$lambda_per_jam/r$mu_per_server_per_jam) < 1e-10,
    abs(r$Ls-r$lambda_per_jam*r$Ws_jam) < 1e-10,
    abs(r$Lq-r$lambda_per_jam*r$Wq_jam) < 1e-10)
}
write.csv(do.call(rbind, checks), file.path(out, "verifikasi_birth_death.csv"), row.names = FALSE)
# Untuk c=1, pastikan rumus umum konsisten dengan bentuk tertutup M/M/1.
mm1 <- base[base$jumlah_server == 1, ]; mm2 <- base[base$jumlah_server == 2, ]
stopifnot(abs(mm1$Lq-mm1$rho^2/(1-mm1$rho)) < 1e-12,
          abs(mm1$Ws_jam-1/(15-12)) < 1e-12)
change <- data.frame(indikator = c("Lq", "Ls", "Wq_menit", "Ws_menit"),
  satu_server = c(mm1$Lq, mm1$Ls, mm1$Wq_menit, mm1$Ws_menit),
  dua_server = c(mm2$Lq, mm2$Ls, mm2$Wq_menit, mm2$Ws_menit))
change$penurunan_persen <- (change$satu_server-change$dua_server)/change$satu_server*100
write.csv(change, file.path(out, "perubahan_kinerja.csv"), row.names = FALSE)

png(file.path(out, "tabel_perbandingan_dasar.png"), width = 1500, height = 1100, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 10))
title("Perbandingan M/M/1 dan M/M/2 - parameter dasar")
xs <- c(0.23, 0.58, 0.85)
rect(0, 8.8, 1, 9.7, col = "#16324f", border = NA)
text(xs, 9.25, c("Indikator", "M/M/1", "M/M/2"), col = "white", font = 2)
metrics <- c("Utilisasi per server", "P0: sistem kosong", "Lq: kendaraan antre", "Ls: kendaraan dalam sistem",
             "Wq: tunggu (menit)", "Ws: total (menit)", "P(tunggu): kedatangan harus antre")
fmt <- function(r) c(sprintf("%.2f%%", r$rho*100), sprintf("%.2f%%", r$P0*100),
                     sprintf("%.4f", r$Lq), sprintf("%.4f", r$Ls),
                     sprintf("%.4f", r$Wq_menit), sprintf("%.4f", r$Ws_menit),
                     sprintf("%.2f%%", r$P_tunggu*100))
v1 <- fmt(mm1); v2 <- fmt(mm2)
for (i in seq_along(metrics)) {
  y <- 8.1-(i-1)*1.05
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xs, y, c(metrics[i], v1[i], v2[i]), cex = 0.9)
}
mtext("lambda = 12 kendaraan/jam; mu = 15 kendaraan/jam per server; satu antrean bersama.", side = 1, line = 1, cex = 0.75)
mtext("Hasil model parameter soal, bukan hasil pengamatan empiris Cikarang.", side = 1, line = 2.7, cex = 0.75)
mtext("Asumsi: Poisson, pelayanan eksponensial, FCFS, kapasitas antrean tak terbatas.", side = 1, line = 4.3, cex = 0.75)
dev.off()

# Grafik sensitivitas hanya menampilkan bagian yang stabil.
curve <- do.call(rbind, lapply(c(1, 2), function(c)
  do.call(rbind, lapply(seq(0.5, 29.5, by = 0.25), function(l) antrian_mmc(l, 15, c)))))
write.csv(curve, file.path(out, "sensitivitas_lambda.csv"), row.names = FALSE, na = "")
png(file.path(out, "sensitivitas_waktu_tunggu.png"), width = 1500, height = 1000, res = 150)
par(mar = c(6, 5, 4, 1))
plot(NA, xlim = c(0, 30), ylim = c(0, 120), xlab = "Kedatangan (kendaraan/jam)",
     ylab = "Rata-rata waktu tunggu Wq (menit)", main = "Sensitivitas waktu tunggu terhadap kedatangan")
for (c in 1:2) {
  x <- curve[curve$jumlah_server == c & curve$stabil, ]
  lines(x$lambda_per_jam, x$Wq_menit, col = c("#b2182b", "#2166ac")[c], lwd = 2.5)
}
abline(v = c(15, 30), lty = 2, col = "#89939d")
points(results$lambda_per_jam[results$stabil], results$Wq_menit[results$stabil], pch = 19,
       col = ifelse(results$jumlah_server[results$stabil] == 1, "#b2182b", "#2166ac"))
legend("topleft", c("M/M/1", "M/M/2", "Batas kapasitas 15 dan 30/jam"),
       col = c("#b2182b", "#2166ac", "#89939d"), lty = c(1, 1, 2), lwd = c(2, 2, 1), bty = "n")
mtext("Kurva hanya untuk lambda < c*mu. Nilai di atas 120 menit terpotong oleh batas tampilan.", side = 1, line = 3.8, cex = 0.7)
mtext("Skenario sensitivitas hipotetis; bukan hasil observasi atau proyeksi kedatangan.", side = 1, line = 5, cex = 0.7)
dev.off()
saveRDS(list(results = results, change = change), file.path(out, "hasil_antrian.rds"))
print(results[c("skenario", "model", "rho", "stabil", "P0", "Lq", "Ls", "Wq_menit", "Ws_menit")], row.names = FALSE)
cat("Penurunan Wq dengan dua server:", change$penurunan_persen[change$indikator == "Wq_menit"], "%\n")
cat("NA pada model tidak stabil berarti indikator stasioner tidak tersedia.\n")
```

**Out [2]**

```text
null device 
          1 
null device 
          1 
                  skenario model  rho stabil        P0         Lq        Ls
                     dasar M/M/1 0.80   TRUE 0.2000000  3.2000000  4.000000
                     dasar M/M/2 0.40   TRUE 0.4285714  0.1523810  0.952381
 kedatangan_naik_20_persen M/M/1 0.96   TRUE 0.0400000 23.0400000 24.000000
 kedatangan_naik_20_persen M/M/2 0.48   TRUE 0.3513514  0.2874012  1.247401
 kedatangan_naik_50_persen M/M/1 1.20  FALSE        NA         NA        NA
 kedatangan_naik_50_persen M/M/2 0.60   TRUE 0.2500000  0.6750000  1.875000
   Wq_menit   Ws_menit
 16.0000000  20.000000
  0.7619048   4.761905
 96.0000000 100.000000
  1.1975052   5.197505
         NA         NA
  2.2500000   6.250000
Penurunan Wq dengan dua server: 95.2381 %
NA pada model tidak stabil berarti indikator stasioner tidak tersedia.
```

![Output cell 2: sensitivitas_waktu_tunggu.png](../Hasil/Teori_Antrian/sensitivitas_waktu_tunggu.png)

![Output cell 2: tabel_perbandingan_dasar.png](../Hasil/Teori_Antrian/tabel_perbandingan_dasar.png)

## G.3 Audit data sekunder, contoh 30 kejadian, dan visualisasi

Berkas: [Kode/14_bandingkan_data_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R). Kode sumber asli ditampilkan berikut.

**In [3]**

```r
# Sumber lokal agregat dan pembanding event-level. Seluruh analisis memakai R.
# Kolom identitas pelanggan dan nama petugas tidak diekspor ke data olahan.
stopifnot(file.exists("Operasi_Riset.Rproj"))
source("Kode/lib/antrian_mmc.R")
out <- "Hasil/Teori_Antrian/Data_Sekunder"
data_out <- "Data/Olahan/Teori_Antrian"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
dir.create(data_out, recursive = TRUE, showWarnings = FALSE)

local <- read.csv("Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv")
stopifnot(nrow(local) == 9, sum(local$jumlah_kendaraan) == 434, sum(local$durasi_jam) == 9)
local_lambda <- sum(local$jumlah_kendaraan)/sum(local$durasi_jam)
periods <- aggregate(cbind(jumlah_kendaraan, durasi_jam) ~ mulai + selesai, local, sum)
periods$lambda_per_jam <- periods$jumlah_kendaraan/periods$durasi_jam
periods$angka_tabel_2_sumber <- c(138, 150, 146)[match(periods$mulai, c("07:00", "16:00", "19:00"))]
periods$rasio_tabel_2_vs_laju <- periods$angka_tabel_2_sumber/periods$lambda_per_jam
write.csv(periods, file.path(out, "audit_laju_cikarang.csv"), row.names = FALSE)
local_models <- do.call(rbind, lapply(1:2, function(c) antrian_mmc(local_lambda, 3600/45, c)))
local_models$catatan <- "proyeksi_dengan_mu_SOP_bukan_waktu_layanan_empiris"
write.csv(local_models, file.path(out, "proyeksi_SOP_cikarang.csv"), row.names = FALSE)

raw <- read.delim("Data/Referensi/Teori_Antrian/Anonymous_Bank/november.txt",
                  colClasses = "character", check.names = FALSE, quote = "")
stopifnot(ncol(raw) == 17)
raw$baris_sumber <- seq_len(nrow(raw))+1L
seconds <- function(x) {
  chunks <- strsplit(x, ":", fixed = TRUE)
  vapply(chunks, function(z) {
    if (length(z) != 3) return(NA_real_)
    n <- suppressWarnings(as.numeric(z))
    if (anyNA(n) || n[1] < 0 || n[1] >= 24 || any(n[2:3] < 0 | n[2:3] >= 60)) return(NA_real_)
    sum(n*c(3600, 60, 1))
  }, numeric(1))
}
raw$arrival_sec <- seconds(raw$vru_exit)
raw$start_sec <- seconds(raw$ser_start)
raw$end_sec <- seconds(raw$ser_exit)
raw$queue_start_sec <- seconds(raw$q_start)
raw$q_time_num <- as.numeric(raw$q_time)
raw$service_num <- as.numeric(raw$ser_time)
raw$tanggal <- as.Date(raw$date, format = "%y%m%d")
stopifnot(!anyNA(raw$arrival_sec), !anyNA(raw$tanggal))

# Unit antrean agen dimulai setelah VRU, bukan sejak panggilan pertama masuk VRU.
# HANG tanpa q_start adalah keluar di VRU, tidak masuk kohor antrean agen.
eligible <- raw$outcome == "AGENT" | (raw$outcome == "HANG" & raw$queue_start_sec > 0)
active <- raw[eligible & raw$outcome != "PHANTOM", ]
anonymous <- data.frame(id_baris = seq_len(nrow(active)), baris_sumber = active$baris_sumber,
  tanggal = active$tanggal, tipe = active$type, prioritas = active$priority,
  tiba_setelah_VRU = active$vru_exit, masuk_antrean_asli = active$q_start,
  mulai_layanan_asli = active$ser_start, selesai_layanan_asli = active$ser_exit,
  outcome = active$outcome, tunggu_sistem_detik = active$q_time_num,
  layanan_sistem_detik = active$service_num,
  selisih_start_vs_tiba_detik = ifelse(active$outcome == "AGENT", active$start_sec-active$arrival_sec, NA_real_))
write.csv(anonymous, file.path(data_out, "anonymous_bank_november_tanpa_identitas.csv"), row.names = FALSE, na = "")

# Kohor terpilih sebelum melihat hasil: 9 November 1999, 12:00-13:00, tipe PS.
# Semua kedatangan yang meminta agen masuk pembagi lambda, termasuk HANG antrean.
cohort <- active[active$tanggal == as.Date("1999-11-09") & active$type == "PS" &
                  active$arrival_sec >= 12*3600 & active$arrival_sec < 13*3600, ]
cohort <- cohort[order(cohort$arrival_sec, cohort$baris_sumber), ]
stopifnot(nrow(cohort) >= 30)
served <- cohort[cohort$outcome == "AGENT", ]
diff_service <- (served$end_sec-served$start_sec) %% (24*3600)
valid_service <- served$service_num > 0 & abs(diff_service-served$service_num) <= 1
valid <- served[valid_service, ]
stopifnot(nrow(valid) >= 30)

# Lampiran contoh: 30 baris kronologis pertama yang timestamp-nya ketat konsisten.
# Tiga timestamp asli disimpan; tidak dibuat start/end dari rumus antrean.
strict <- valid[valid$start_sec >= valid$arrival_sec & valid$end_sec >= valid$start_sec, ]
stopifnot(nrow(strict) >= 30)
example <- head(strict, 30)
example_export <- data.frame(nomor = 1:30, tanggal = example$tanggal,
  waktu_kedatangan = example$vru_exit, waktu_mulai_layanan = example$ser_start,
  waktu_selesai_layanan = example$ser_exit,
  tunggu_timestamp_detik = example$start_sec-example$arrival_sec,
  layanan_timestamp_detik = example$end_sec-example$start_sec,
  tunggu_sistem_detik = example$q_time_num,
  layanan_sistem_detik = example$service_num,
  baris_sumber = example$baris_sumber, catatan = "30_baris_contoh_bukan_sampel_acak")
write.csv(example_export, file.path(data_out, "contoh_30_kejadian_bank.csv"), row.names = FALSE)
cohort_export <- anonymous[anonymous$baris_sumber %in% cohort$baris_sumber, ]
cohort_export <- cohort_export[match(cohort$baris_sumber, cohort_export$baris_sumber), ]
write.csv(cohort_export, file.path(data_out, "kohor_bank_1999_11_09_12_13_PS.csv"), row.names = FALSE, na = "")

lambda <- nrow(cohort)/1 # Satu jam tetap, bukan rentang 30 contoh yang tersaring.
mu <- 3600/mean(valid$service_num)
bank_models <- do.call(rbind, lapply(1:2, function(c) antrian_mmc(lambda, mu, c)))
bank_models$catatan <- "skenario_kapasitas_hipotetis_bukan_model_operasi_bank_aktual"
write.csv(bank_models, file.path(out, "skenario_M_M_1_2_bank.csv"), row.names = FALSE, na = "")
cohort_summary <- data.frame(tanggal = "1999-11-09", periode = "12:00-13:00", tipe = "PS",
  jumlah_kedatangan = nrow(cohort), dilayani = nrow(served), hang_antrean = sum(cohort$outcome == "HANG"),
  layanan_valid = nrow(valid), contoh_timestamp_konsisten = nrow(strict),
  lambda_per_jam = lambda, mu_estimasi_per_jam = mu,
  rata_tunggu_terlayani_menit = mean(valid$q_time_num)/60,
  rata_layanan_terlayani_menit = mean(valid$service_num)/60,
  cv_layanan = sd(valid$service_num)/mean(valid$service_num),
  minimum_c_untuk_syarat_stabil_skenario = floor(lambda/mu)+1)
write.csv(cohort_summary, file.path(out, "ringkasan_kohor_bank.csv"), row.names = FALSE)
audit <- data.frame(pemeriksaan = c("Baris log November", "Baris masuk antrean agen",
  "PHANTOM dalam log", "AGENT dengan start sebelum VRU exit",
  "AGENT kohor dengan waktu layanan tidak konsisten", "Contoh kejadian timestamp lengkap"),
  jumlah = c(nrow(raw), nrow(active), sum(raw$outcome == "PHANTOM"),
    sum(active$outcome == "AGENT" & active$start_sec < active$arrival_sec),
    sum(!valid_service), nrow(example_export)))
write.csv(audit, file.path(out, "audit_anonymous_bank.csv"), row.names = FALSE)

comparison <- data.frame(aspek = c("Lokasi", "Objek", "Unit data", "Jumlah data terpilih", "Laju kedatangan",
  "Dasar pelayanan", "Bisa mengamati waktu tunggu individu", "Keterbatasan utama"),
  Cikarang = c("Cikarang Utara", "SPBU kendaraan roda dua", "Interval satu jam",
    "9 interval; 434 kendaraan; 9 jam", sprintf("%.6f kendaraan/jam", local_lambda),
    "SOP 45 detik; bukan durasi layanan teramati", "Tidak dari tabel publik",
    "Tidak ada timestamp individu atau uji distribusi"),
  pembanding = c("Israel; bank anonim", "Layanan call center tipe PS", "Kejadian panggilan",
    paste(nrow(cohort), "kedatangan kohor; contoh 30 timestamp lengkap"), sprintf("%.0f panggilan/jam", lambda),
    sprintf("Rata-rata durasi terlayani valid %.6f menit", mean(valid$service_num)/60), "Ya, kohor dan populasi terlayani dijelaskan",
    "Ada prioritas, abandonment, dan beberapa petugas; bukan M/M/1 atau M/M/2 aktual"))
write.csv(comparison, file.path(out, "perbandingan_sumber.csv"), row.names = FALSE)

png(file.path(out, "kedatangan_cikarang.png"), width = 1400, height = 950, res = 150)
par(mar = c(6, 5, 4, 1))
pos <- barplot(periods$lambda_per_jam, names.arg = paste(periods$mulai, periods$selesai, sep = "-"),
  col = "#2166ac", ylim = c(0, 60), ylab = "Kendaraan per jam", main = "SPBU Cikarang: rata-rata kedatangan per interval")
text(pos, periods$lambda_per_jam, sprintf("%.2f", periods$lambda_per_jam), pos = 3)
mtext("Total 434 kendaraan pada sembilan interval satu jam, 10-12 Desember 2020.", side = 1, line = 3.4, cex = 0.75)
mtext("Sumber: Hoerunisa & Sukanta (2021), Tabel 1. Laju dihitung ulang dengan lama pengamatan.", side = 1, line = 5, cex = 0.7)
dev.off()
cat("Cikarang:\n"); print(periods, row.names = FALSE); print(local_models[c("model", "rho", "Wq_menit", "Ws_menit")])
cat("Bank pembanding:\n"); print(cohort_summary, row.names = FALSE); print(audit, row.names = FALSE)
print(bank_models[c("model", "rho", "stabil", "Wq_menit")])
```

**Out [3]**

```text
null device 
          1 
Cikarang:
 mulai selesai jumlah_kendaraan durasi_jam lambda_per_jam angka_tabel_2_sumber
 07:00   08:00              138          3       46.00000                  138
 16:00   17:00              150          3       50.00000                  150
 19:00   20:00              146          3       48.66667                  146
 rasio_tabel_2_vs_laju
                     3
                     3
                     3
  model       rho   Wq_menit Ws_menit
1 M/M/1 0.6027778 1.13811189 1.888112
2 M/M/2 0.3013889 0.07493301 0.824933
Bank pembanding:
    tanggal     periode tipe jumlah_kedatangan dilayani hang_antrean
 1999-11-09 12:00-13:00   PS                77       75            2
 layanan_valid contoh_timestamp_konsisten lambda_per_jam mu_estimasi_per_jam
            75                         43             77            22.62633
 rata_tunggu_terlayani_menit rata_layanan_terlayani_menit cv_layanan
                        0.34                     2.651778  0.8380924
 minimum_c_untuk_syarat_stabil_skenario
                                      4
                                      pemeriksaan jumlah
                               Baris log November  41019
                         Baris masuk antrean agen  38891
                                PHANTOM dalam log    297
              AGENT dengan start sebelum VRU exit  11262
 AGENT kohor dengan waktu layanan tidak konsisten      0
                Contoh kejadian timestamp lengkap     30
  model      rho stabil Wq_menit
1 M/M/1 3.403115  FALSE       NA
2 M/M/2 1.701557  FALSE       NA
```

![Output cell 3: kedatangan_cikarang.png](../Hasil/Teori_Antrian/Data_Sekunder/kedatangan_cikarang.png)

## G.4 Pemilihan titik dan peta lokasi

Berkas: [Kode/04_pilih_titik_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [4]**

```r
# Pemilihan 8 titik jalan untuk studi rute sekunder, bukan klaim rute komersial.
# Audit arah jalan awal; belum memperhitungkan larangan belok/akses bersyarat.
stopifnot(file.exists("Operasi_Riset.Rproj"))
stopifnot(requireNamespace("jsonlite", quietly = TRUE), requireNamespace("igraph", quietly = TRUE))
raw <- jsonlite::fromJSON("Data/Referensi/Cikarang/02_jaringan_jalan.json", simplifyVector = FALSE)
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
all_nodes <- Filter(function(x) x$type == "node", raw$elements)
coords <- data.frame(id = vapply(all_nodes, function(x) as.character(x$id), character(1)),
                     lat = vapply(all_nodes, function(x) x$lat, numeric(1)),
                     lon = vapply(all_nodes, function(x) x$lon, numeric(1)))
classes <- c("primary", "primary_link", "secondary", "secondary_link", "tertiary",
             "tertiary_link", "unclassified", "residential", "living_street")
# Saringan awal konservatif: keluarkan akses eksplisit no/private dan jalan servis.
# Ini bukan mesin routing legal lengkap, dan bukan bukti izin akses lapangan.
ways <- Filter(function(x) x$type == "way" && tag(x, "highway") %in% classes &&
                 !any(vapply(c("access", "vehicle", "motor_vehicle", "motorcar"),
                             function(k) tag(x, k) %in% c("no", "private"), logical(1))), raw$elements)
arcs <- do.call(rbind, lapply(ways, function(w) {
  ids <- as.character(unlist(w$nodes))
  if (length(ids) < 2) return(NULL)
  e <- data.frame(from = head(ids, -1), to = tail(ids, -1))
  one <- tag(w, "oneway")
  if (one == "-1") return(data.frame(from = e$to, to = e$from))
  if (one %in% c("yes", "true", "1") ||
      (one == "" && tag(w, "junction") == "roundabout")) return(e)
  rbind(e, data.frame(from = e$to, to = e$from))
}))
g <- igraph::graph_from_data_frame(arcs, directed = TRUE)
selected <- data.frame(
  label = LETTERS[1:8],
  node_osm = c("4987743803", "1285642696", "1995413272", "1995532414",
               "1766017868", "1994925860", "6310218508", "4881067022"),
  nama = c("Titik jalan sekitar Cikarang Dry Port",
           "Simpang Raya Cibarusah - Industri Pasir Gombong",
           "Simpang Jababeka Raya - Jababeka IV",
           "Simpang Inspeksi Kalimalang - Jababeka IV",
           "Simpang Industri Utara 1 - Industri Utara 2",
           "Simpang Industri Selatan - Niaga Raya",
           "Simpang Kali Malang Jababeka - Tarum Barat 1",
           "Titik Cikarang Baru Raya sekitar objek Kao"),
  peran = c("asal_skenario", rep("transit", 6), "tujuan_skenario"),
  alasan = c("Kedekatan spasial dengan objek logistik; bukan gerbang terverifikasi",
             "Simpang koridor kawasan industri",
             "Percabangan koridor Jababeka",
             "Penghubung koridor Kalimalang dan Jababeka",
             "Percabangan jalan industri",
             "Penghubung jalan industri dan koridor Niaga",
             "Percabangan koridor selatan kawasan",
             "Jalan luar dekat objek warehouse Kao; bukan gerbang terverifikasi"),
  stringsAsFactors = FALSE)
idx <- match(selected$node_osm, coords$id)
stopifnot(!anyNA(idx), all(selected$node_osm %in% igraph::V(g)$name))
selected$latitude <- coords$lat[idx]
selected$longitude <- coords$lon[idx]
selected$sumber_url <- paste0("https://www.openstreetmap.org/node/", selected$node_osm)
comp <- igraph::components(g, mode = "strong")$membership
selected$komponen_berarah_awal <- unname(comp[selected$node_osm])
stopifnot(length(unique(selected$komponen_berarah_awal)) == 1,
          !anyDuplicated(selected$node_osm))
# Catat nama way yang benar-benar memakai node tersebut; bukan nama simpang resmi.
selected$nama_jalan_osm <- vapply(selected$node_osm, function(n) {
  names <- vapply(Filter(function(w) n %in% as.character(unlist(w$nodes)), ways),
                  function(w) tag(w, "name"), character(1))
  paste(sort(unique(names[nzchar(names)])), collapse = " | ")
}, character(1))
selected$status <- "titik_studi_akses_dan_larangan_belok_belum_final"
dir.create("Data/Olahan/Cikarang", recursive = TRUE, showWarnings = FALSE)
write.csv(selected, "Data/Olahan/Cikarang/Nodes_8_titik.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Peta posisi saja: garis jalan dari geometri OSM, bukan edge/rute pilihan.
png("Hasil/Shortest_Path/peta_8_titik.png", width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
xlim <- range(selected$longitude) + c(-0.006, 0.006)
ylim <- range(selected$latitude) + c(-0.004, 0.004)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(selected$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = "Delapan titik studi jalan - Jababeka, Cikarang")
for (w in ways) {
  ix <- match(as.character(unlist(w$nodes)), coords$id)
  xx <- coords$lon[ix]; yy <- coords$lat[ix]
  if (any(xx >= xlim[1] & xx <= xlim[2] & yy >= ylim[1] & yy <= ylim[2]))
    lines(xx, yy, col = "#a9b7c5", lwd = 0.8)
}
colors <- ifelse(selected$peran == "transit", "#2166ac", "#b2182b")
points(selected$longitude, selected$latitude, pch = 21, bg = colors, col = "white", cex = 1.8)
text(selected$longitude, selected$latitude, labels = selected$label, pos = 4, cex = 1.1, font = 2)
legend("bottomleft", legend = c("Asal / tujuan skenario", "Simpang transit", "Jalan OSM (saringan awal)"),
       col = c("#b2182b", "#2166ac", "#a9b7c5"), pch = c(19, 19, NA),
       lty = c(NA, NA, 1), bty = "n", cex = 0.8)
mtext("Sumber: OpenStreetMap contributors, ODbL | Snapshot 22 Desember 2026", side = 1, line = 4.7, cex = 0.65)
dev.off()
cat("8 titik tersimpan. Seluruhnya dalam satu komponen berarah pada audit awal.\n")
print(selected[c("label", "nama", "latitude", "longitude")], row.names = FALSE)
cat("Peta menunjukkan posisi; belum memuat rute, jarak, atau hasil Dijkstra.\n")
```

**Out [4]**

```text
null device 
          1 
8 titik tersimpan. Seluruhnya dalam satu komponen berarah pada audit awal.
 label                                            nama  latitude longitude
     A           Titik jalan sekitar Cikarang Dry Port -6.268096  107.1685
     B Simpang Raya Cibarusah - Industri Pasir Gombong -6.289487  107.1526
     C             Simpang Jababeka Raya - Jababeka IV -6.290113  107.1409
     D       Simpang Inspeksi Kalimalang - Jababeka IV -6.295153  107.1381
     E     Simpang Industri Utara 1 - Industri Utara 2 -6.297468  107.1525
     F           Simpang Industri Selatan - Niaga Raya -6.300174  107.1593
     G    Simpang Kali Malang Jababeka - Tarum Barat 1 -6.318729  107.1603
     H      Titik Cikarang Baru Raya sekitar objek Kao -6.321148  107.1694
Peta menunjukkan posisi; belum memuat rute, jarak, atau hasil Dijkstra.
```

![Output cell 4: peta_8_titik.png](../Hasil/Shortest_Path/peta_8_titik.png)

## G.5 Perhitungan bobot jalan dan pembentukan koridor

Berkas: [Kode/05_susun_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [5]**

```r
# Susun bobot koridor delapan titik dari panjang segmen jalan OSM.
# Skenario: kendaraan roda empat ringan, bukan truk kontainer.
# Model konservatif: jalan terbatas/bersyarat/barrier dan semua way yang
# terkait relasi restriction dikeluarkan, bukan diabaikan atau diizinkan.
# Hasil optimum kelak berlaku pada jaringan koridor terpilih ini saja.
stopifnot(file.exists("Operasi_Riset.Rproj"))
stopifnot(requireNamespace("jsonlite", quietly = TRUE), requireNamespace("igraph", quietly = TRUE))
out <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
d <- jsonlite::fromJSON("Data/Referensi/Cikarang/02_jaringan_jalan.json", simplifyVector = FALSE)
sel <- read.csv(file.path(out, "Nodes_8_titik.csv"), colClasses = "character", check.names = FALSE)
sel$latitude <- as.numeric(sel$latitude); sel$longitude <- as.numeric(sel$longitude)
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
nodes <- Filter(function(x) x$type == "node", d$elements)
co <- data.frame(id = vapply(nodes, function(x) as.character(x$id), character(1)),
  latitude = vapply(nodes, function(x) x$lat, numeric(1)),
  longitude = vapply(nodes, function(x) x$lon, numeric(1)))
rownames(co) <- co$id
classes <- c("primary", "primary_link", "secondary", "secondary_link", "tertiary",
             "tertiary_link", "unclassified", "residential", "living_street")
access_keys <- c("access", "vehicle", "motor_vehicle", "motorcar")
allowed <- c("", "yes", "permissive", "designated")
reason_tags <- function(x) {
  reason <- character()
  for (key in access_keys) if (!tag(x, key) %in% allowed)
    reason <- c(reason, paste0(key, "=", tag(x, key)))
  keys <- names(x$tags)
  conditional <- keys[grepl("conditional", keys) & grepl("access|vehicle|motor|oneway", keys)]
  physical <- keys[grepl("^(maxweight|maxaxleload|maxheight|maxwidth|maxlength)(:|$)", keys)]
  if (length(conditional)) reason <- c(reason, paste0("bersyarat:", paste(conditional, collapse = ",")))
  if (length(physical)) reason <- c(reason, paste0("batas_fisik:", paste(physical, collapse = ",")))
  reason
}
blocked_nodes <- vapply(Filter(function(x) nzchar(tag(x, "barrier")) &&
                                !tag(x, "barrier") %in% c("no", "entrance") ||
                                length(reason_tags(x)) > 0, nodes),
                       function(x) as.character(x$id), character(1))
relations <- Filter(function(x) x$type == "relation" && tag(x, "type") == "restriction", d$elements)
restriction_ways <- unique(unlist(lapply(relations, function(r)
  vapply(Filter(function(m) m$type == "way", r$members), function(m) as.character(m$ref), character(1)))))
audit_rel <- do.call(rbind, lapply(relations, function(r) data.frame(
  relation_osm = as.character(r$id), restriction = tag(r, "restriction"),
  way_dikeluarkan = paste(vapply(Filter(function(m) m$type == "way", r$members),
    function(m) as.character(m$ref), character(1)), collapse = " | "),
  tindakan = "keluarkan_semua_way_terkait_secara_konservatif")))
write.csv(audit_rel, file.path(out, "audit_restriction.csv"), row.names = FALSE)
allways <- Filter(function(x) x$type == "way" && nzchar(tag(x, "highway")), d$elements)
audit <- do.call(rbind, lapply(allways, function(w) {
  reasons <- reason_tags(w)
  if (!tag(w, "highway") %in% classes) reasons <- c(reasons, "kelas_di_luar_skenario")
  if (as.character(w$id) %in% restriction_ways) reasons <- c(reasons, "terkait_relasi_restriction")
  if (tag(w, "area") == "yes") reasons <- c(reasons, "area_bukan_garis_jalan")
  if (!tag(w, "oneway") %in% c("", "yes", "true", "1", "no", "false", "0", "-1"))
    reasons <- c(reasons, "oneway_tidak_didukung")
  data.frame(way_osm = as.character(w$id), nama = tag(w, "name"),
    highway = tag(w, "highway"), dipakai = !length(reasons),
    alasan = paste(reasons, collapse = " | "))
}))
write.csv(audit, file.path(out, "audit_saringan_jalan.csv"), row.names = FALSE, fileEncoding = "UTF-8")
ways <- allways[audit$dipakai]

# Haversine di setiap pasangan node berturutan, R bumi rerata IUGG 6371008.8 m.
# Ini pendekatan bola, bukan jarak elipsoid survei; bukan garis lurus fasilitas.
haversine <- function(lat1, lon1, lat2, lon2) {
  rad <- pi / 180
  a <- sin((lat2-lat1)*rad/2)^2 + cos(lat1*rad)*cos(lat2*rad)*sin((lon2-lon1)*rad/2)^2
  2 * 6371008.8 * atan2(sqrt(pmin(1, pmax(0, a))), sqrt(pmax(0, 1-a)))
}
arcs <- do.call(rbind, lapply(ways, function(w) {
  ids <- as.character(unlist(w$nodes))
  if (length(ids) < 2) return(NULL)
  from <- head(ids, -1); to <- tail(ids, -1)
  ix <- match(from, co$id); iy <- match(to, co$id)
  stopifnot(!anyNA(ix), !anyNA(iy))
  e <- data.frame(from = from, to = to, way_osm = as.character(w$id),
    nama_jalan = tag(w, "name"),
    panjang_m = haversine(co$latitude[ix], co$longitude[ix], co$latitude[iy], co$longitude[iy]))
  # Jangan izinkan lintasan masuk/keluar node dengan pembatas yang belum dinilai.
  e <- e[!e$from %in% blocked_nodes & !e$to %in% blocked_nodes & e$from != e$to, ]
  reverse <- e; reverse$from <- e$to; reverse$to <- e$from
  one <- tag(w, "oneway")
  if (one == "-1") return(reverse)
  if (one %in% c("yes", "true", "1") ||
      (one == "" && tag(w, "junction") == "roundabout")) return(e)
  rbind(e, reverse)
}))
rownames(arcs) <- NULL
stopifnot(nrow(arcs) > 0, all(is.finite(arcs$panjang_m)), all(arcs$panjang_m >= 0),
          !any(arcs$from %in% blocked_nodes | arcs$to %in% blocked_nodes),
          !any(arcs$way_osm %in% restriction_ways))
arcs$arc_id <- paste0("arc_", seq_len(nrow(arcs)))
g <- igraph::graph_from_data_frame(arcs[c("from", "to", "panjang_m", "arc_id")], directed = TRUE)
stopifnot(all(sel$node_osm %in% igraph::V(g)$name))
comp <- igraph::components(g, mode = "strong")$membership
if (length(unique(comp[sel$node_osm])) != 1)
  stop("Titik tidak lagi satu komponen setelah penyaringan. Tinjau titik sebelum melanjutkan.")

# Koridor studi dipilih eksplisit agar graf delapan titik dapat ditelusuri manual.
# Tidak mengklaim semua jalan Cikarang terwakili atau seluruh alternatif tercakup.
pairs <- c("AB", "AF", "BC", "BE", "BF", "CD", "CE", "DE", "DG", "EF", "FG", "FH", "GH")
pair_table <- data.frame(koridor = pairs, alasan = c(
  "Utara menuju simpang tengah", "Alternatif utara menuju koridor timur",
  "Penghubung simpang kawasan barat-tengah", "Penghubung simpang tengah ke industri utara",
  "Alternatif tengah menuju Niaga", "Koridor Jababeka menuju Kalimalang",
  "Alternatif kawasan barat menuju industri utara", "Alternatif Kalimalang menuju industri utara",
  "Alternatif koridor barat menuju selatan", "Penghubung industri utara menuju Niaga",
  "Koridor tengah menuju Kalimalang selatan", "Alternatif tengah menuju tujuan timur",
  "Penghubung selatan menuju tujuan"))
write.csv(pair_table, file.path(out, "rancangan_koridor.csv"), row.names = FALSE)
edges <- list(); traces <- list(); unavailable <- list()
for (pair in pairs) {
  for (direction in c(pair, paste0(substr(pair, 2, 2), substr(pair, 1, 1)))) {
    a <- substr(direction, 1, 1); b <- substr(direction, 2, 2)
    s <- sel$node_osm[sel$label == a]; t <- sel$node_osm[sel$label == b]
    # Edge tidak boleh diam-diam melewati salah satu dari enam titik lainnya.
    forbidden <- sel$node_osm[!sel$label %in% c(a, b)]
    subg <- igraph::delete_vertices(g, igraph::V(g)[name %in% forbidden])
    path <- suppressWarnings(igraph::shortest_paths(subg, from = s, to = t,
      weights = igraph::E(subg)$panjang_m, mode = "out", output = "epath")$epath[[1]])
    if (!length(path)) {
      unavailable[[length(unavailable)+1]] <- data.frame(dari = a, ke = b, alasan = "tidak_terjangkau_tanpa_titik_lain")
      next
    }
    ids <- igraph::edge_attr(subg, "arc_id", index = path)
    route <- arcs[match(ids, arcs$arc_id), ]
    stopifnot(route$from[1] == s, tail(route$to, 1) == t,
      all(head(route$to, -1) == tail(route$from, -1)),
      !any(c(route$from, route$to) %in% forbidden))
    distance <- sum(route$panjang_m)
    sa <- sel[sel$label == a, ]; sb <- sel[sel$label == b, ]
    lower <- haversine(sa$latitude, sa$longitude, sb$latitude, sb$longitude)
    stopifnot(distance + 1e-5 >= lower)
    edges[[length(edges)+1]] <- data.frame(edge_id = direction, dari = a, ke = b,
      jarak_m = distance, jarak_km = distance/1000, jumlah_segmen = nrow(route),
      nama_jalan = paste(unique(route$nama_jalan[nzchar(route$nama_jalan)]), collapse = " | "),
      model = "koridor_berarah_saringan_konservatif")
    route$edge_id <- direction; route$urutan <- seq_len(nrow(route))
    route$latitude_awal <- co[route$from, "latitude"]
    route$longitude_awal <- co[route$from, "longitude"]
    route$latitude_akhir <- co[route$to, "latitude"]
    route$longitude_akhir <- co[route$to, "longitude"]
    traces[[length(traces)+1]] <- route
  }
}
edges <- do.call(rbind, edges); trace <- do.call(rbind, traces)
stopifnot(!is.null(edges), !anyDuplicated(edges$edge_id))
totals <- tapply(trace$panjang_m, trace$edge_id, sum)
stopifnot(all(abs(edges$jarak_m - totals[edges$edge_id]) < 1e-6))
macro <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                     vertices = data.frame(name = sel$label))
stopifnot(igraph::is_connected(macro, mode = "strong"))
write.csv(edges, file.path(out, "Edges_koridor.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(trace, file.path(out, "jejak_segmen_edges.csv"), row.names = FALSE, fileEncoding = "UTF-8")
saveRDS(list(nodes = sel, edges = edges, trace = trace, arcs = arcs, coords = co,
             model = "koridor_berarah_saringan_konservatif"), file.path(out, "jaringan_koridor.rds"))
if (length(unavailable)) write.csv(do.call(rbind, unavailable), file.path(out, "koridor_tidak_tersedia.csv"), row.names = FALSE)
summary <- data.frame(pemeriksaan = c("Way mentah", "Way lolos saringan", "Node dibatasi",
  "Relasi restriction ditangani dengan eksklusi", "Arc jalan setelah saringan", "Titik studi",
  "Koridor berarah tersedia", "Koridor berarah tidak tersedia", "Komponen kuat graf delapan titik"),
  jumlah = c(nrow(audit), sum(audit$dipakai), length(blocked_nodes), length(relations),
             nrow(arcs), nrow(sel), nrow(edges), length(unavailable), igraph::components(macro, mode = "strong")$no))
write.csv(summary, file.path(hasil, "audit_edges.csv"), row.names = FALSE)
cat("Hasil penyusunan Edges:\n"); print(summary, row.names = FALSE)
print(edges[c("edge_id", "dari", "ke", "jarak_km")], row.names = FALSE)
cat("Jarak tersimpan tanpa pembulatan. Dijkstra A-H pada graf delapan titik belum dijalankan.\n")
```

**Out [5]**

```text
Hasil penyusunan Edges:
                                  pemeriksaan jumlah
                                   Way mentah  11992
                           Way lolos saringan   5617
                                Node dibatasi   1466
 Relasi restriction ditangani dengan eksklusi     13
                   Arc jalan setelah saringan  66087
                                  Titik studi      8
                     Koridor berarah tersedia     23
               Koridor berarah tidak tersedia      3
             Komponen kuat graf delapan titik      1
 edge_id dari ke jarak_km
      AB    A  B 4.250874
      BA    B  A 8.041101
      AF    A  F 6.184996
      FA    F  A 6.237846
      BC    B  C 2.098614
      CB    C  B 5.232655
      EB    E  B 3.401763
      BF    B  F 3.004462
      FB    F  B 2.396245
      CD    C  D 3.636936
      DC    D  C 4.803430
      EC    E  C 6.356741
      ED    E  D 8.958686
      DG    D  G 3.680048
      GD    G  D 3.678472
      EF    E  F 1.063358
      FE    F  E 1.063358
      FG    F  G 4.298774
      GF    G  F 3.784313
      FH    F  H 4.883713
      HF    H  F 5.331286
      GH    G  H 2.408650
      HG    H  G 1.353241
Jarak tersimpan tanpa pembulatan. Dijkstra A-H pada graf delapan titik belum dijalankan.
```

## G.6 Tabel dan peta jaringan koridor

Berkas: [Kode/06_visualisasi_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [6]**

```r
# Ringkasan jarak dua arah dan peta lintasan; bukan hasil Dijkstra A-H.
stopifnot(file.exists("Operasi_Riset.Rproj"))
folder <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
net <- readRDS(file.path(folder, "jaringan_koridor.rds"))
edges <- net$edges; sel <- net$nodes; tr <- net$trace
pairs <- read.csv(file.path(folder, "rancangan_koridor.csv"))$koridor
km <- function(id) {
  ix <- match(id, edges$edge_id)
  if (is.na(ix)) NA_real_ else edges$jarak_km[ix]
}
summary <- data.frame(koridor = paste(substr(pairs, 1, 1), substr(pairs, 2, 2), sep = "-"),
  arah_maju = paste(substr(pairs, 1, 1), "->", substr(pairs, 2, 2)),
  jarak_maju_km = vapply(pairs, km, numeric(1)),
  arah_balik = paste(substr(pairs, 2, 2), "->", substr(pairs, 1, 1)),
  jarak_balik_km = vapply(paste0(substr(pairs, 2, 2), substr(pairs, 1, 1)), km, numeric(1)))
write.csv(summary, file.path(hasil, "ringkasan_jarak_koridor.csv"), row.names = FALSE, na = "")

png(file.path(hasil, "tabel_jarak_koridor.png"), width = 1500, height = 1150, res = 150)
par(mar = c(6, 1, 4, 1))
plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 16))
title("Jarak koridor berarah - delapan titik Cikarang")
x <- c(0.08, 0.29, 0.48, 0.68, 0.89)
rect(0, 14.2, 1, 15.4, col = "#16324f", border = NA)
text(x, 14.8, c("Koridor", "Arah maju", "Jarak (km)", "Arah balik", "Jarak (km)"),
     col = "white", cex = 0.95, font = 2)
fmt <- function(z) ifelse(is.na(z), "--", sprintf("%.3f", z))
for (i in seq_len(nrow(summary))) {
  y <- 14-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(x, y, c(summary$koridor[i], summary$arah_maju[i], fmt(summary$jarak_maju_km[i]),
               summary$arah_balik[i], fmt(summary$jarak_balik_km[i])), cex = 1.05)
}
mtext("-- : tidak tersedia dalam saringan dan rancangan koridor ini; bukan bukti tidak ada jalan.",
      side = 1, line = 1, cex = 0.75)
mtext("Panjang geometri jalan OSM; angka tampilan dibulatkan. Perhitungan memakai nilai penuh.",
      side = 1, line = 2.5, cex = 0.75)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.",
      side = 1, line = 4, cex = 0.75)
dev.off()

png(file.path(hasil, "peta_koridor_studi.png"), width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
# Semua geometri koridor ditampilkan, termasuk jika memutar keluar kotak titik.
xlim <- range(c(tr$longitude_awal, tr$longitude_akhir)) + c(-0.002, 0.002)
ylim <- range(c(tr$latitude_awal, tr$latitude_akhir)) + c(-0.002, 0.002)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(sel$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = "Lintasan koridor studi - Jababeka, Cikarang")
segments(tr$longitude_awal, tr$latitude_awal, tr$longitude_akhir, tr$latitude_akhir,
         col = "#527d97", lwd = 1)
cols <- ifelse(sel$peran == "transit", "#2166ac", "#b2182b")
points(sel$longitude, sel$latitude, pch = 21, bg = cols, col = "white", cex = 1.7)
text(sel$longitude, sel$latitude, labels = sel$label, pos = 4, font = 2, cex = 1.1)
legend("bottomleft", legend = c("Asal / tujuan skenario", "Titik transit", "Geometri koridor (arah pada tabel Edges)"),
       col = c("#b2182b", "#2166ac", "#527d97"), pch = c(19, 19, NA),
       lty = c(NA, NA, 1), bg = "white", bty = "o", box.col = "#d0d7de", cex = 0.75)
mtext("Saringan akses konservatif | Belum menunjukkan rute optimum A-H", side = 1, line = 3.8, cex = 0.7)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026", side = 1, line = 5, cex = 0.65)
dev.off()
cat("Ringkasan CSV, tabel PNG, dan peta koridor disimpan.\n")
print(summary, row.names = FALSE)
```

**Out [6]**

```text
null device 
          1 
null device 
          1 
Ringkasan CSV, tabel PNG, dan peta koridor disimpan.
 koridor arah_maju jarak_maju_km arah_balik jarak_balik_km
     A-B    A -> B      4.250874     B -> A       8.041101
     A-F    A -> F      6.184996     F -> A       6.237846
     B-C    B -> C      2.098614     C -> B       5.232655
     B-E    B -> E            NA     E -> B       3.401763
     B-F    B -> F      3.004462     F -> B       2.396245
     C-D    C -> D      3.636936     D -> C       4.803430
     C-E    C -> E            NA     E -> C       6.356741
     D-E    D -> E            NA     E -> D       8.958686
     D-G    D -> G      3.680048     G -> D       3.678472
     E-F    E -> F      1.063358     F -> E       1.063358
     F-G    F -> G      4.298774     G -> F       3.784313
     F-H    F -> H      4.883713     H -> F       5.331286
     G-H    G -> H      2.408650     H -> G       1.353241
```

![Output cell 6: peta_koridor_studi.png](../Hasil/Shortest_Path/peta_koridor_studi.png)

![Output cell 6: tabel_jarak_koridor.png](../Hasil/Shortest_Path/tabel_jarak_koridor.png)

## G.7 Iterasi Dijkstra, verifikasi, tabel, dan peta rute

Berkas: [Kode/07_dijkstra_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [7]**

```r
# Dijkstra eksplisit pada graf studi 8 titik, lalu pemeriksaan silang igraph.
# Input bobot meter presisi penuh. Pembulatan hanya untuk tampilan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
folder <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
edges <- read.csv(file.path(folder, "Edges_koridor.csv"), stringsAsFactors = FALSE)
nodes <- read.csv(file.path(folder, "Nodes_8_titik.csv"), stringsAsFactors = FALSE)
labels <- sort(nodes$label)
stopifnot(!anyDuplicated(edges$edge_id), all(is.finite(edges$jarak_m)),
          all(edges$jarak_m >= 0), all(c(edges$dari, edges$ke) %in% labels))
asal <- "A"; tujuan <- "H"
dist <- setNames(rep(Inf, length(labels)), labels)
prev <- setNames(rep(NA_character_, length(labels)), labels)
tetap <- setNames(rep(FALSE, length(labels)), labels)
dist[asal] <- 0
snapshots <- list(); predecessors <- list(); relax <- list(); settled_order <- character()
snapshot <- function(iterasi, dipilih) {
  row <- data.frame(iterasi = iterasi, dipilih = dipilih,
                    simpul_tetap = paste(settled_order, collapse = " "))
  for (v in labels) row[[paste0("d_", v, "_km")]] <- unname(dist[v])/1000
  snapshots[[length(snapshots)+1]] <<- row
  predecessors[[length(predecessors)+1]] <<- data.frame(iterasi = iterasi,
    simpul = labels, jarak_m = unname(dist), pendahulu = unname(prev), tetap = unname(tetap))
}
snapshot(0, "inisialisasi")
for (i in seq_along(labels)) {
  remaining <- labels[!tetap]
  if (!length(remaining)) break
  # labels diurutkan alfabet; which.min menyelesaikan seri secara deterministik.
  u <- remaining[which.min(dist[remaining])]
  if (!is.finite(dist[u])) break
  tetap[u] <- TRUE; settled_order <- c(settled_order, u)
  outgoing <- edges[edges$dari == u, ]
  if (nrow(outgoing) && u != tujuan) {
    outgoing <- outgoing[order(outgoing$ke), ]
    for (j in seq_len(nrow(outgoing))) {
      v <- outgoing$ke[j]
      if (tetap[v]) next
      old <- unname(dist[v])
      candidate <- unname(dist[u]) + outgoing$jarak_m[j]
      changed <- candidate < old
      if (changed) { dist[v] <- candidate; prev[v] <- u }
      relax[[length(relax)+1]] <- data.frame(iterasi = i, dari = u, ke = v,
        jarak_dari_m = unname(dist[u]), bobot_m = outgoing$jarak_m[j],
        jarak_lama_m = old, kandidat_m = candidate,
        diperbarui = changed, jarak_baru_m = unname(dist[v]))
    }
  }
  snapshot(i, u)
  if (u == tujuan) break  # H sudah permanen, optimum A-H sudah diketahui.
}
stopifnot(tetap[tujuan])
path <- tujuan
while (head(path, 1) != asal) {
  p <- prev[head(path, 1)]
  stopifnot(!is.na(p), !p %in% path)
  path <- c(unname(p), path)
}
edge_ids <- paste0(head(path, -1), tail(path, -1))
chosen <- edges[match(edge_ids, edges$edge_id), ]
stopifnot(!anyNA(chosen$edge_id), abs(sum(chosen$jarak_m)-dist[tujuan]) < 1e-6)

# Pemeriksaan silang memakai implementasi pustaka yang berbeda.
g <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                 vertices = data.frame(name = labels))
ref_distance <- as.numeric(igraph::distances(g, v = asal, to = tujuan,
                               mode = "out", weights = igraph::E(g)$jarak_m, algorithm = "dijkstra"))
ref_path <- igraph::as_ids(igraph::shortest_paths(g, from = asal, to = tujuan,
                                mode = "out", weights = igraph::E(g)$jarak_m)$vpath[[1]])
stopifnot(abs(ref_distance-dist[tujuan]) < 1e-6)
# Bellman-Ford menjadi pemeriksaan jarak tambahan pada graf kecil yang sama.
bellman <- as.numeric(igraph::distances(g, v = asal, to = tujuan,
                           mode = "out", weights = igraph::E(g)$jarak_m, algorithm = "bellman-ford"))
stopifnot(abs(bellman-dist[tujuan]) < 1e-6)
iter <- do.call(rbind, snapshots)
write.csv(iter, file.path(hasil, "iterasi_dijkstra.csv"), row.names = FALSE)
write.csv(do.call(rbind, predecessors), file.path(hasil, "status_pendahulu_dijkstra.csv"), row.names = FALSE, na = "")
write.csv(do.call(rbind, relax), file.path(hasil, "langkah_relaksasi_dijkstra.csv"), row.names = FALSE)
write.csv(chosen, file.path(hasil, "edges_rute_terpendek.csv"), row.names = FALSE, fileEncoding = "UTF-8")
verification <- data.frame(metode = c("Dijkstra eksplisit", "igraph Dijkstra", "igraph Bellman-Ford"),
                           jarak_m = c(unname(dist[tujuan]), ref_distance, bellman))
write.csv(verification, file.path(hasil, "verifikasi_dijkstra.csv"), row.names = FALSE)

# Jejak rute optimum harus tersambung setelah koridor digabungkan.
trace <- read.csv(file.path(folder, "jejak_segmen_edges.csv"),
                  colClasses = c(from = "character", to = "character", way_osm = "character"))
selected_trace <- do.call(rbind, lapply(edge_ids, function(id) {
  z <- trace[trace$edge_id == id, ]; z[order(z$urutan), ]
}))
stopifnot(all(head(selected_trace$to, -1) == tail(selected_trace$from, -1)),
          abs(sum(selected_trace$panjang_m)-dist[tujuan]) < 1e-6)
write.csv(selected_trace, file.path(hasil, "jejak_rute_terpendek.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Tabel iterasi untuk dibaca bersama panduan manual.
png(file.path(hasil, "tabel_iterasi_dijkstra.png"), width = 2000, height = 1050, res = 160)
par(mar = c(6, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(-1, nrow(iter)+1.5))
title("Iterasi Dijkstra A-H - jaringan studi Cikarang")
xs <- c(0.025, 0.11, seq(0.23, 0.96, length.out = length(labels)))
header_y <- nrow(iter)+0.7
rect(0, header_y-0.45, 1, header_y+0.45, col = "#16324f", border = NA)
text(xs, header_y, c("Iter.", "Dipilih", labels), col = "white", font = 2, cex = 0.9)
for (i in seq_len(nrow(iter))) {
  y <- nrow(iter)-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  vals <- unlist(iter[i, paste0("d_", labels, "_km")])
  cells <- ifelse(is.infinite(vals), "Inf", sprintf("%.3f", vals))
  text(xs, y, c(iter$iterasi[i], if (i == 1) "Awal" else iter$dipilih[i], cells), cex = 1)
}
mtext("Satuan km. Setiap baris: label jarak setelah simpul terpilih diproses; Inf = belum terjangkau.",
      side = 1, line = 1, cex = 0.75)
mtext("Angka tampilan dibulatkan; perhitungan memakai meter presisi penuh. Nilai sementara dapat berubah.",
      side = 1, line = 2.5, cex = 0.75)
mtext("Sumber bobot: geometri OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.",
      side = 1, line = 4, cex = 0.7)
dev.off()

# Peta lintasan jalan aktual dari koridor yang dipilih algoritma.
png(file.path(hasil, "peta_rute_terpendek.png"), width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
xlim <- range(c(trace$longitude_awal, trace$longitude_akhir)) + c(-0.002, 0.002)
ylim <- range(c(trace$latitude_awal, trace$latitude_akhir)) + c(-0.002, 0.002)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(nodes$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = sprintf("Dijkstra: %s | %.3f km", paste(path, collapse = " - "), dist[tujuan]/1000))
segments(trace$longitude_awal, trace$latitude_awal, trace$longitude_akhir, trace$latitude_akhir,
         col = "#d7dee4", lwd = 0.7)
segments(selected_trace$longitude_awal, selected_trace$latitude_awal,
         selected_trace$longitude_akhir, selected_trace$latitude_akhir, col = "#d14936", lwd = 2.2)
points(nodes$longitude, nodes$latitude, pch = 21,
       bg = ifelse(nodes$label %in% path, "#d14936", "#2166ac"), col = "white", cex = 1.5)
text(nodes$longitude, nodes$latitude, nodes$label, pos = 4, font = 2)
# Penunjuk arah pada dua bagian lintasan untuk membantu membaca peta.
for (id in edge_ids) {
  z <- selected_trace[selected_trace$edge_id == id, ]; k <- max(1, floor(nrow(z)/2))
  arrows(z$longitude_awal[k], z$latitude_awal[k], z$longitude_akhir[k], z$latitude_akhir[k],
         length = 0.10, col = "#9c2718", lwd = 1.8)
}
legend("bottomleft", legend = c("Rute optimum jaringan studi", "Koridor lain", "Titik rute", "Titik lain"),
       col = c("#d14936", "#d7dee4", "#d14936", "#2166ac"),
       lty = c(1, 1, NA, NA), pch = c(NA, NA, 19, 19),
       bg = "white", box.col = "#d0d7de", cex = 0.75)
mtext("Optimum pada 23 koridor terpilih; bukan seluruh jaringan jalan Cikarang.", side = 1, line = 3.8, cex = 0.7)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026", side = 1, line = 5, cex = 0.65)
dev.off()

saveRDS(list(path = path, distance_m = unname(dist[tujuan]), chosen_edges = chosen,
             iterations = iter, relaxation = do.call(rbind, relax), verification = verification),
        file.path(hasil, "hasil_dijkstra.rds"))
cat("Urutan simpul permanen:", paste(settled_order, collapse = " -> "), "\n")
cat("Rute optimum:", paste(path, collapse = " -> "), "\n")
cat(sprintf("Jarak: %.9f km\n", dist[tujuan]/1000))
print(verification, row.names = FALSE)
cat("Rute igraph:", paste(ref_path, collapse = " -> "), "\n")
print(iter, row.names = FALSE)
```

**Out [7]**

```text
null device 
          1 
null device 
          1 
Urutan simpul permanen: A -> B -> F -> C -> E -> D -> G -> H 
Rute optimum: A -> F -> H 
Jarak: 11.068709042 km
              metode  jarak_m
  Dijkstra eksplisit 11068.71
     igraph Dijkstra 11068.71
 igraph Bellman-Ford 11068.71
Rute igraph: A -> F -> H 
 iterasi      dipilih    simpul_tetap d_A_km   d_B_km   d_C_km   d_D_km
       0 inisialisasi                      0      Inf      Inf      Inf
       1            A               A      0 4.250874      Inf      Inf
       2            B             A B      0 4.250874 6.349488      Inf
       3            F           A B F      0 4.250874 6.349488      Inf
       4            C         A B F C      0 4.250874 6.349488 9.986424
       5            E       A B F C E      0 4.250874 6.349488 9.986424
       6            D     A B F C E D      0 4.250874 6.349488 9.986424
       7            G   A B F C E D G      0 4.250874 6.349488 9.986424
       8            H A B F C E D G H      0 4.250874 6.349488 9.986424
   d_E_km   d_F_km   d_G_km   d_H_km
      Inf      Inf      Inf      Inf
      Inf 6.184996      Inf      Inf
      Inf 6.184996      Inf      Inf
 7.248354 6.184996 10.48377 11.06871
 7.248354 6.184996 10.48377 11.06871
 7.248354 6.184996 10.48377 11.06871
 7.248354 6.184996 10.48377 11.06871
 7.248354 6.184996 10.48377 11.06871
 7.248354 6.184996 10.48377 11.06871
```

![Output cell 7: peta_rute_terpendek.png](../Hasil/Shortest_Path/peta_rute_terpendek.png)

![Output cell 7: tabel_iterasi_dijkstra.png](../Hasil/Shortest_Path/tabel_iterasi_dijkstra.png)

## G.8 Rute alternatif, penutupan jalan, tabel, dan peta

Berkas: [Kode/08_alternatif_whatif_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [8]**

```r
# Bandingkan rute dan uji perubahan pada jaringan studi yang sama.
# Dua skenario hipotetis: koridor FH tidak tersedia, dan satu segmen fisik ditutup.
# Penutupan fisik memicu penghitungan ulang SEMUA bobot koridor dari arc jalan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
input <- "Data/Olahan/Cikarang"
out <- "Hasil/Shortest_Path/Alternatif_WhatIf"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
net <- readRDS(file.path(input, "jaringan_koridor.rds"))
nodes <- net$nodes; edges <- net$edges; traces <- net$trace
labels <- sort(nodes$label)

# Dijkstra dengan rekaman iterasi, berlaku juga jika H tidak terjangkau.
solve <- function(e, scenario) {
  d <- setNames(rep(Inf, length(labels)), labels); d["A"] <- 0
  p <- setNames(rep(NA_character_, length(labels)), labels)
  fixed <- setNames(rep(FALSE, length(labels)), labels)
  log <- list(); order <- character()
  snap <- function(k, u) {
    r <- data.frame(skenario = scenario, iterasi = k, dipilih = u)
    for (v in labels) r[[v]] <- unname(d[v])/1000
    log[[length(log)+1]] <<- r
  }
  snap(0, "awal")
  for (i in seq_along(labels)) {
    rem <- labels[!fixed]
    if (!length(rem)) break
    u <- rem[which.min(d[rem])]
    if (!is.finite(d[u])) break
    fixed[u] <- TRUE; order <- c(order, u)
    if (u != "H") for (j in which(e$dari == u)) {
      v <- e$ke[j]
      if (!fixed[v] && d[u]+e$jarak_m[j] < d[v]) {
        d[v] <- d[u]+e$jarak_m[j]; p[v] <- u
      }
    }
    snap(i, u)
    if (u == "H") break
  }
  path <- character()
  if (is.finite(d["H"])) {
    path <- "H"
    while (head(path, 1) != "A") {
      pred <- unname(p[head(path, 1)])
      stopifnot(!is.na(pred), !pred %in% path)
      path <- c(pred, path)
    }
  }
  g <- igraph::graph_from_data_frame(e[c("dari", "ke", "jarak_m")], directed = TRUE,
                                    vertices = data.frame(name = labels))
  ref <- as.numeric(igraph::distances(g, v = "A", to = "H", mode = "out",
                                    weights = igraph::E(g)$jarak_m, algorithm = "dijkstra"))
  stopifnot((is.infinite(ref) && is.infinite(d["H"])) || abs(ref-d["H"]) < 1e-6)
  list(path = path, distance_m = unname(d["H"]), log = do.call(rbind, log), ref_m = ref)
}
base <- solve(edges, "dasar")
stopifnot(abs(base$distance_m-readRDS("Hasil/Shortest_Path/hasil_dijkstra.rds")$distance_m) < 1e-6)

# Enumerasi seluruh lintasan sederhana, tanpa mengulang simpul, pada graf 8 titik.
g <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                  vertices = data.frame(name = labels))
simple <- igraph::all_simple_paths(g, from = "A", to = "H", mode = "out")
routes <- do.call(rbind, lapply(simple, function(p) {
  path <- igraph::as_ids(p)
  ids <- paste0(head(path, -1), tail(path, -1))
  ix <- match(ids, edges$edge_id)
  stopifnot(!anyNA(ix))
  data.frame(rute = paste(path, collapse = " -> "), edge_ids = paste(ids, collapse = " | "),
    jarak_m = sum(edges$jarak_m[ix]), jumlah_koridor = length(ids))
}))
routes <- routes[order(routes$jarak_m, routes$rute), ]; rownames(routes) <- NULL
stopifnot(nrow(routes) >= 2, abs(routes$jarak_m[1]-base$distance_m) < 1e-6)
routes$peringkat <- seq_len(nrow(routes))
routes$jarak_km <- routes$jarak_m/1000
routes$tambahan_km_vs_optimum <- (routes$jarak_m-base$distance_m)/1000
routes$tambahan_persen_vs_optimum <- (routes$jarak_m/base$distance_m-1)*100
write.csv(routes, file.path(out, "semua_rute_sederhana.csv"), row.names = FALSE)
write.csv(head(routes, 5), file.path(out, "lima_rute_terpendek.csv"), row.names = FALSE)
comparison <- routes[1:2, ]
comparison$peran <- c("optimum", "pembanding_terpendek_selain_optimum")
comparison$penghematan_optimum_km <- (routes$jarak_m[2]-base$distance_m)/1000
comparison$penghematan_optimum_persen_dari_pembanding <-
  (routes$jarak_m[2]-base$distance_m)/routes$jarak_m[2]*100
write.csv(comparison, file.path(out, "perbandingan_rute.csv"), row.names = FALSE)

# What-if 1: hanya edge abstrak F->H tidak tersedia; edge H->F tetap ada.
# Ini bukan penutupan seluruh jalan atau seluruh way OSM.
macro_edges <- edges[edges$edge_id != "FH", ]
macro <- solve(macro_edges, "koridor_FH_tidak_tersedia")
write.csv(macro_edges, file.path(out, "Edges_tanpa_FH.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# What-if 2: segmen tengah lintasan FH ditutup untuk kedua arah pada pasangan node.
# Penentuan tengah memakai setengah PANJANG lintasan, bukan memilih dampak terbesar.
fh <- traces[traces$edge_id == "FH", ]; fh <- fh[order(fh$urutan), ]
k <- which(cumsum(fh$panjang_m) >= sum(fh$panjang_m)/2)[1]
closed <- fh[k, ]
a <- as.character(closed$from); b <- as.character(closed$to)
arcs <- net$arcs
remove <- (arcs$from == a & arcs$to == b) | (arcs$from == b & arcs$to == a)
stopifnot(any(remove))
road_arcs <- arcs[!remove, ]
stopifnot(!any((road_arcs$from == a & road_arcs$to == b) | (road_arcs$from == b & road_arcs$to == a)))
write.csv(closed, file.path(out, "segmen_fisik_ditutup.csv"), row.names = FALSE, fileEncoding = "UTF-8")
affected <- sort(unique(traces$edge_id[(traces$from == a & traces$to == b) |
                                     (traces$from == b & traces$to == a)]))
write.csv(data.frame(edge_id = affected), file.path(out, "koridor_terdampak_segmen.csv"), row.names = FALSE)
rg <- igraph::graph_from_data_frame(road_arcs[c("from", "to", "panjang_m", "arc_id")], directed = TRUE)
pairs <- read.csv(file.path(input, "rancangan_koridor.csv"))$koridor
new_edges <- list(); new_traces <- list(); inaccessible <- list()
for (pair in pairs) for (dir in c(pair, paste0(substr(pair, 2, 2), substr(pair, 1, 1)))) {
  u <- substr(dir, 1, 1); v <- substr(dir, 2, 2)
  s <- nodes$node_osm[nodes$label == u]; t <- nodes$node_osm[nodes$label == v]
  forbidden <- nodes$node_osm[!nodes$label %in% c(u, v)]
  subg <- igraph::delete_vertices(rg, intersect(igraph::V(rg)$name, forbidden))
  if (!all(c(s, t) %in% igraph::V(subg)$name)) {
    inaccessible[[length(inaccessible)+1]] <- data.frame(edge_id = dir)
    next
  }
  ep <- suppressWarnings(igraph::shortest_paths(subg, from = s, to = t, mode = "out",
              weights = igraph::E(subg)$panjang_m, output = "epath")$epath[[1]])
  if (!length(ep)) {
    inaccessible[[length(inaccessible)+1]] <- data.frame(edge_id = dir)
    next
  }
  ids <- igraph::edge_attr(subg, "arc_id", index = ep)
  z <- road_arcs[match(ids, road_arcs$arc_id), ]
  stopifnot(z$from[1] == s, tail(z$to, 1) == t,
            all(head(z$to, -1) == tail(z$from, -1)),
            !any(c(z$from, z$to) %in% forbidden))
  distance <- sum(z$panjang_m)
  old <- edges$jarak_m[match(dir, edges$edge_id)]
  # Menghapus arc tidak boleh menciptakan jarak yang lebih pendek.
  if (!is.na(old)) stopifnot(distance >= old-1e-6)
  new_edges[[length(new_edges)+1]] <- data.frame(edge_id = dir, dari = u, ke = v,
    jarak_m = distance, jarak_km = distance/1000, jumlah_segmen = nrow(z))
  z$edge_id <- dir; z$urutan <- seq_len(nrow(z))
  z$latitude_awal <- net$coords[z$from, "latitude"]
  z$longitude_awal <- net$coords[z$from, "longitude"]
  z$latitude_akhir <- net$coords[z$to, "latitude"]
  z$longitude_akhir <- net$coords[z$to, "longitude"]
  new_traces[[length(new_traces)+1]] <- z
}
new_edges <- do.call(rbind, new_edges); new_trace <- do.call(rbind, new_traces)
stopifnot(!any((new_trace$from == a & new_trace$to == b) | (new_trace$from == b & new_trace$to == a)))
physical <- solve(new_edges, "satu_segmen_fisik_ditutup")
write.csv(new_edges, file.path(out, "Edges_setelah_penutupan_fisik.csv"), row.names = FALSE)
write.csv(new_trace, file.path(out, "jejak_koridor_setelah_penutupan_fisik.csv"), row.names = FALSE, fileEncoding = "UTF-8")
if (length(inaccessible)) write.csv(do.call(rbind, inaccessible), file.path(out, "koridor_tidak_tersedia_setelah_penutupan.csv"), row.names = FALSE)
changes <- merge(edges[c("edge_id", "jarak_m")], new_edges[c("edge_id", "jarak_m")], by = "edge_id", all = TRUE,
                 suffixes = c("_dasar", "_baru"))
changes$perubahan_m <- changes$jarak_m_baru-changes$jarak_m_dasar
write.csv(changes, file.path(out, "perubahan_bobot_koridor.csv"), row.names = FALSE)

results <- list(dasar = base, koridor_FH_tidak_tersedia = macro,
                satu_segmen_fisik_ditutup = physical)
scenario_summary <- do.call(rbind, lapply(names(results), function(name) {
  r <- results[[name]]
  data.frame(skenario = name, rute = paste(r$path, collapse = " -> "),
    jarak_km = r$distance_m/1000, tambahan_km = (r$distance_m-base$distance_m)/1000,
    tambahan_persen = (r$distance_m/base$distance_m-1)*100,
    verifikasi_igraph_km = r$ref_m/1000)
}))
stopifnot(macro$distance_m >= base$distance_m-1e-6, physical$distance_m >= base$distance_m-1e-6)
write.csv(scenario_summary, file.path(out, "ringkasan_whatif.csv"), row.names = FALSE)
write.csv(do.call(rbind, lapply(results, function(x) x$log)), file.path(out, "iterasi_dijkstra_skenario.csv"), row.names = FALSE)
saveRDS(list(routes = routes, comparison = comparison, scenarios = scenario_summary,
             closed = closed, affected = affected, results = results), file.path(out, "hasil_alternatif_whatif.rds"))

# Grafik jarak rute dasar dan alternatif, memakai km dari tabel presisi penuh.
png(file.path(out, "perbandingan_rute.png"), width = 1900, height = 1050, res = 150)
par(mar = c(6, 15, 4, 2))
top <- head(routes, 5)
pos <- barplot(rev(top$jarak_km), names.arg = rev(top$rute), horiz = TRUE,
  las = 1, col = rev(c("#2166ac", rep("#b9c9d5", nrow(top)-1))),
  xlim = c(0, max(top$jarak_km)*1.18), xlab = "Jarak (km)",
  main = "Rute optimum dan alternatif pada jaringan studi")
text(rev(top$jarak_km), pos, labels = sprintf(" %.3f km", rev(top$jarak_km)), pos = 4, cex = 0.85)
mtext("Lintasan tanpa pengulangan simpul A-H; bukan seluruh pilihan jalan Cikarang.", side = 1, line = 4.8, cex = 0.75)
dev.off()

png(file.path(out, "tabel_whatif.png"), width = 1800, height = 850, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 5))
title("What-if penutupan pada jaringan studi Cikarang")
xs <- c(0.19, 0.51, 0.73, 0.91)
rect(0, 3.9, 1, 4.7, col = "#16324f", border = NA)
text(xs, 4.3, c("Kondisi", "Rute optimum", "Jarak (km)", "Kenaikan (%)"), col = "white", font = 2)
titles <- c("Dasar", "Koridor F->H tidak tersedia", "Satu segmen fisik ditutup")
for (i in seq_len(nrow(scenario_summary))) {
  y <- 3.5-(i-1)*1.1
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xs, y, c(titles[i], scenario_summary$rute[i], sprintf("%.3f", scenario_summary$jarak_km[i]),
               sprintf("%.2f", scenario_summary$tambahan_persen[i])), cex = 1.05)
}
mtext("Kedua penutupan adalah skenario hipotetis, bukan informasi penutupan jalan aktual.", side = 1, line = 1, cex = 0.8)
mtext("Penutupan fisik: bobot seluruh koridor dihitung ulang. Persentase dibandingkan kondisi dasar.", side = 1, line = 2.6, cex = 0.8)
mtext("Sumber geometri: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.", side = 1, line = 4.2, cex = 0.75)
dev.off()
cat("Jumlah lintasan sederhana:", nrow(routes), "\n")
print(head(routes[c("peringkat", "rute", "jarak_km")], 5), row.names = FALSE)
cat("Penghematan terhadap pembanding (%):", comparison$penghematan_optimum_persen_dari_pembanding[1], "\n")
print(scenario_summary, row.names = FALSE)
cat("Segmen ditutup:", a, "<->", b, "; way", closed$way_osm, ";", closed$nama_jalan, "\n")
cat("Koridor awal yang memakai segmen itu:", paste(affected, collapse = ", "), "\n")
```

**Out [8]**

```text
null device 
          1 
null device 
          1 
Jumlah lintasan sederhana: 12 
 peringkat                       rute jarak_km
         1                A -> F -> H 11.06871
         2           A -> B -> F -> H 12.13905
         3           A -> F -> G -> H 12.89242
         4      A -> B -> F -> G -> H 13.96276
         5 A -> B -> C -> D -> G -> H 16.07512
Penghematan terhadap pembanding (%): 8.817328 
                  skenario             rute jarak_km tambahan_km
                     dasar      A -> F -> H 11.06871   0.0000000
 koridor_FH_tidak_tersedia A -> F -> G -> H 12.89242   1.8237114
 satu_segmen_fisik_ditutup      A -> F -> H 11.82164   0.7529293
 tambahan_persen verifikasi_igraph_km
        0.000000             11.06871
       16.476279             12.89242
        6.802323             11.82164
Segmen ditutup: 1994926463 <-> 1994926461 ; way 188855538 ; Jalan Cikarang Baru Raya 
Koridor awal yang memakai segmen itu: FH 
```

![Output cell 8: perbandingan_rute.png](../Hasil/Shortest_Path/Alternatif_WhatIf/perbandingan_rute.png)

![Output cell 8: tabel_whatif.png](../Hasil/Shortest_Path/Alternatif_WhatIf/tabel_whatif.png)

## G.9 Kapasitas armada dan diagram jaringan awal

Berkas: [Kode/15_siapkan_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R). Kode sumber asli ditampilkan berikut.

**In [9]**

```r
# Rancangan kapasitas untuk ditinjau, bukan observasi atau kapasitas jalan Cikarang.
# Pada tahap ini belum menjalankan Edmonds-Karp atau mengklaim maximum flow.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
input <- read.csv("Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv")
nodes <- read.csv("Data/Referensi/Maximum_Flow/nodes_usulan.csv")
stopifnot(!anyDuplicated(input$edge_id), all(input$kendaraan_dedicated > 0),
          all(input$siklus_pulang_pergi_menit > 0), all(input$unit_muatan_per_perjalanan > 0),
          all(c(input$dari, input$ke) %in% nodes$node))
input$menit_operasi_per_hari <- input$jam_operasi_per_hari*60
input$ritase_per_kendaraan_per_hari <- floor(input$menit_operasi_per_hari/input$siklus_pulang_pergi_menit)
input$kapasitas_unit_per_hari <- input$kendaraan_dedicated * input$ritase_per_kendaraan_per_hari * input$unit_muatan_per_perjalanan
input$satuan <- "unit_muatan_standar_per_hari"
stopifnot(all(input$kapasitas_unit_per_hari >= 0),
          all(input$ritase_per_kendaraan_per_hari*input$siklus_pulang_pergi_menit <= input$menit_operasi_per_hari))
dir.create("Data/Olahan/Maximum_Flow", recursive = TRUE, showWarnings = FALSE)
dir.create("Hasil/Maximum_Flow", recursive = TRUE, showWarnings = FALSE)
write.csv(input, "Data/Olahan/Maximum_Flow/kapasitas_usulan.csv", row.names = FALSE)
g <- igraph::graph_from_data_frame(input[c("dari", "ke", "kapasitas_unit_per_hari")],
                                  directed = TRUE, vertices = data.frame(name = nodes$node))
stopifnot(igraph::is_dag(g), length(igraph::subcomponent(g, "S", mode = "out")) == nrow(nodes))
layout <- matrix(c(0, 1.5, 1.5, 3.3, 3.3, 5, 1.5, 2.5, 0.5, 2.5, 0.5, 1.5), ncol = 2)
rownames(layout) <- c("S", "A", "B", "C", "D", "T")
png("Hasil/Maximum_Flow/diagram_jaringan_usulan.png", width = 1500, height = 1050, res = 150)
par(mar = c(4, 2, 4, 2))
plot(g, layout = layout[igraph::V(g)$name, ], vertex.size = 30,
     vertex.label.cex = 1.3, vertex.label.color = "#16324f", vertex.color = "#edf3f8",
     vertex.frame.color = "#16324f", edge.color = "#527d97", edge.arrow.size = 0.5,
     edge.label = igraph::E(g)$kapasitas_unit_per_hari, edge.label.cex = 1.1,
     main = "Usulan jaringan perencanaan distribusi - Maximum Flow")
mtext("Angka = unit muatan standar/hari, diturunkan dari asumsi armada dan siklus.", side = 1, line = 0.8, cex = 0.8)
mtext("Bukan jaringan jalan terukur atau kapasitas aktual perusahaan Cikarang.", side = 1, line = 2.3, cex = 0.75)
dev.off()
cat("Usulan kapasitas:\n")
print(input[c("edge_id", "kendaraan_dedicated", "ritase_per_kendaraan_per_hari", "kapasitas_unit_per_hari")], row.names = FALSE)
cat("Total kendaraan khusus pada seluruh link:", sum(input$kendaraan_dedicated), "\n")
cat("Belum menghitung maximum flow. Seluruh input kapasitas berstatus asumsi perencanaan.\n")
```

**Out [9]**

```text
null device 
          1 
Usulan kapasitas:
 edge_id kendaraan_dedicated ritase_per_kendaraan_per_hari
      SA                   2                             5
      SB                   2                             4
      AB                   1                             5
      AC                   1                             8
      BC                   1                             3
      BD                   3                             3
      CD                   1                             4
      CT                   2                             4
      DT                   3                             4
 kapasitas_unit_per_hari
                      10
                       8
                       5
                       8
                       3
                       9
                       4
                       8
                      12
Total kendaraan khusus pada seluruh link: 16 
Belum menghitung maximum flow. Seluruh input kapasitas berstatus asumsi perencanaan.
```

![Output cell 9: diagram_jaringan_usulan.png](../Hasil/Maximum_Flow/diagram_jaringan_usulan.png)

## G.10 Edmonds-Karp, residual, konservasi, dan enumerasi cut

Berkas: [Kode/lib/edmonds_karp.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/edmonds_karp.R). Kode sumber asli ditampilkan berikut.

**In [10]**

```r
# Edmonds-Karp: BFS pada graf residual, dengan jejak augmentasi.
# Implementasi ini untuk graf tanpa sisi paralel/antiparalel, seperti rancangan DAG tugas.
edmonds_karp <- function(edges, vertices, source = "S", sink = "T") {
  stopifnot(source != sink, all(c(source, sink) %in% vertices),
            all(c(edges$dari, edges$ke) %in% vertices),
            all(is.finite(edges$kapasitas_unit_per_hari)), all(edges$kapasitas_unit_per_hari >= 0),
            !any(edges$dari == edges$ke))
  vertices <- sort(vertices)
  keys <- paste(edges$dari, edges$ke)
  stopifnot(!anyDuplicated(keys), !any(paste(edges$ke, edges$dari) %in% keys))
  C <- matrix(0, length(vertices), length(vertices), dimnames = list(vertices, vertices))
  for (i in seq_len(nrow(edges))) C[edges$dari[i], edges$ke[i]] <- edges$kapasitas_unit_per_hari[i]
  F <- C*0 # F adalah aliran netto antisimetri; reverse dapat bernilai negatif.
  bfs <- function(R) {
    parent <- setNames(rep(NA_character_, length(vertices)), vertices)
    visited <- setNames(rep(FALSE, length(vertices)), vertices)
    visited[source] <- TRUE; queue <- source; front <- 1L
    while (front <= length(queue)) {
      u <- queue[front]; front <- front+1L
      for (v in vertices[R[u, ] > 1e-10 & !visited]) {
        visited[v] <- TRUE; parent[v] <- u; queue <- c(queue, v)
        if (v == sink) return(list(parent = parent, visited = visited))
      }
    }
    list(parent = parent, visited = visited)
  }
  snapshots <- list(); steps <- list(); value <- 0
  record <- function(k) {
    z <- edges[c("edge_id", "dari", "ke", "kapasitas_unit_per_hari")]
    z$iterasi <- k
    z$aliran_unit_per_hari <- vapply(seq_len(nrow(z)), function(i) F[z$dari[i], z$ke[i]], numeric(1))
    z$residual_maju <- z$kapasitas_unit_per_hari-z$aliran_unit_per_hari
    z$residual_balik <- z$aliran_unit_per_hari
    snapshots[[length(snapshots)+1]] <<- z
  }
  record(0)
  repeat {
    R <- C-F
    search <- bfs(R)
    if (is.na(search$parent[sink])) break
    path <- sink
    while (head(path, 1) != source) path <- c(unname(search$parent[head(path, 1)]), path)
    from <- head(path, -1); to <- tail(path, -1)
    residuals <- vapply(seq_along(from), function(i) R[from[i], to[i]], numeric(1))
    delta <- min(residuals)
    stopifnot(delta > 0)
    original <- paste(from, to) %in% keys
    for (i in seq_along(from)) {
      F[from[i], to[i]] <- F[from[i], to[i]]+delta
      F[to[i], from[i]] <- F[to[i], from[i]]-delta
    }
    value <- value+delta
    steps[[length(steps)+1]] <- data.frame(iterasi = length(steps)+1,
      jalur_augmentasi = paste(path, collapse = " -> "),
      residual_sebelum = paste(residuals, collapse = " | "),
      tambahan_aliran = delta, aliran_kumulatif = value,
      memakai_arc_balik = any(!original))
    # Pemeriksaan feasibility dilakukan setelah setiap augmentasi.
    stopifnot(all(C-F >= -1e-9), all(abs(F+t(F)) < 1e-9),
      abs(sum(F[source, ])-value) < 1e-9, abs(sum(F[sink, ])+value) < 1e-9,
      all(abs(rowSums(F)[setdiff(vertices, c(source, sink))]) < 1e-9))
    record(length(steps))
  }
  # BFS akhir tidak menemukan sink; visited menyatakan sisi source minimum cut.
  side <- names(search$visited)[search$visited]
  cut <- edges[edges$dari %in% side & !edges$ke %in% side, ]
  cut_value <- sum(cut$kapasitas_unit_per_hari)
  stopifnot(!sink %in% side, abs(value-cut_value) < 1e-9)
  final <- snapshots[[length(snapshots)]]
  final$utilisasi_link <- ifelse(final$kapasitas_unit_per_hari > 0,
                                final$aliran_unit_per_hari/final$kapasitas_unit_per_hari, NA_real_)
  final$jenuh <- abs(final$residual_maju) < 1e-9
  balance <- data.frame(node = vertices, aliran_netto_keluar = unname(rowSums(F)),
    peran = ifelse(vertices == source, "source", ifelse(vertices == sink, "sink", "intermediate")))
  list(value = value, iterations = if (length(steps)) do.call(rbind, steps) else data.frame(),
       snapshots = do.call(rbind, snapshots), final = final, balance = balance,
       source_side = side, sink_side = setdiff(vertices, side), cut = cut, cut_value = cut_value)
}

# Pemeriksaan independen: enumerasi seluruh source-sink cut pada graf kecil.
enumerasi_cut <- function(edges, vertices, source = "S", sink = "T") {
  middle <- setdiff(vertices, c(source, sink))
  stopifnot(length(middle) <= 15)
  masks <- expand.grid(rep(list(c(FALSE, TRUE)), length(middle)))
  do.call(rbind, lapply(seq_len(nrow(masks)), function(i) {
    side <- c(source, middle[as.logical(unlist(masks[i, ]))])
    cut <- edges[edges$dari %in% side & !edges$ke %in% side, ]
    data.frame(sisi_source = paste(sort(side), collapse = " | "),
      sisi_sink = paste(sort(setdiff(vertices, side)), collapse = " | "),
      edge_cut = paste(cut$edge_id, collapse = " | "),
      kapasitas_cut = sum(cut$kapasitas_unit_per_hari))
  }))
}
```

**Out [10]**

```text
Selesai tanpa output teks; fungsi/objek telah tersedia.
```

## G.11 Maximum Flow, verifikasi, what-if, tabel, dan diagram

Berkas: [Kode/16_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R). Kode sumber asli ditampilkan berikut.

**In [11]**

```r
# Maximum Flow pada skenario armada yang kapasitasnya seluruhnya asumsi perencanaan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
source("Kode/lib/edmonds_karp.R")
# Uji penting: contoh kecil ini memaksa augmentasi kedua memakai arc balik C->A.
# Semua kapasitas satu unit uji; jaringan ini hanya pemeriksaan solver.
test <- data.frame(edge_id = c("SA", "SB", "AC", "AD", "BC", "CT", "DT"),
  dari = c("S", "S", "A", "A", "B", "C", "D"),
  ke = c("A", "B", "C", "D", "C", "T", "T"), kapasitas_unit_per_hari = 1)
test_result <- edmonds_karp(test, c("S", "A", "B", "C", "D", "T"))
stopifnot(test_result$value == 2, any(test_result$iterations$memakai_arc_balik))
assumptions <- read.csv("Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv")
nodes <- read.csv("Data/Referensi/Maximum_Flow/nodes_usulan.csv")
out <- "Hasil/Maximum_Flow"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
capacity <- function(a) {
  a$ritase_per_kendaraan_per_hari <- floor(a$jam_operasi_per_hari*60/a$siklus_pulang_pergi_menit)
  a$kapasitas_unit_per_hari <- a$kendaraan_dedicated*a$ritase_per_kendaraan_per_hari*a$unit_muatan_per_perjalanan
  a
}
scenarios <- list(dasar = assumptions)
z <- assumptions; z$kendaraan_dedicated[z$edge_id == "DT"] <- z$kendaraan_dedicated[z$edge_id == "DT"]+1
scenarios$tambah_1_kendaraan_DT <- z
z <- assumptions; z$kendaraan_dedicated[z$edge_id == "SA"] <- z$kendaraan_dedicated[z$edge_id == "SA"]+1
scenarios$tambah_1_kendaraan_SA <- z
z <- assumptions; ix <- z$edge_id %in% c("SA", "SB", "BD", "CT"); z$kendaraan_dedicated[ix] <- z$kendaraan_dedicated[ix]+1
scenarios$tambah_4_kendaraan_terkoordinasi <- z
results <- list(); summary <- list()
for (name in names(scenarios)) {
  e <- capacity(scenarios[[name]])
  r <- edmonds_karp(e, nodes$node)
  g <- igraph::graph_from_data_frame(e[c("dari", "ke", "kapasitas_unit_per_hari")],
                                    directed = TRUE, vertices = data.frame(name = nodes$node))
  ref <- igraph::max_flow(g, source = "S", target = "T", capacity = igraph::E(g)$kapasitas_unit_per_hari)$value
  cuts <- enumerasi_cut(e, nodes$node)
  stopifnot(abs(r$value-ref) < 1e-9, abs(r$value-min(cuts$kapasitas_cut)) < 1e-9)
  # Bukan hanya nilai aliran: semua arc asli harus memenuhi 0<=f<=c.
  stopifnot(all(r$final$aliran_unit_per_hari >= -1e-9),
            all(r$final$aliran_unit_per_hari <= r$final$kapasitas_unit_per_hari+1e-9))
  r$edges <- e; r$all_cuts <- cuts; results[[name]] <- r
  folder <- if (name == "dasar") out else file.path(out, "WhatIf", name)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  write.csv(e, file.path(folder, "kapasitas_input.csv"), row.names = FALSE)
  write.csv(r$iterations, file.path(folder, "iterasi_edmonds_karp.csv"), row.names = FALSE)
  write.csv(r$final, file.path(folder, "aliran_dan_residual.csv"), row.names = FALSE, na = "")
  write.csv(r$snapshots, file.path(folder, "residual_semua_iterasi.csv"), row.names = FALSE)
  write.csv(r$balance, file.path(folder, "keseimbangan_aliran.csv"), row.names = FALSE)
  write.csv(cuts, file.path(folder, "semua_cut.csv"), row.names = FALSE)
  write.csv(cuts[cuts$kapasitas_cut == min(cuts$kapasitas_cut), ], file.path(folder, "minimum_cut.csv"), row.names = FALSE)
  summary[[length(summary)+1]] <- data.frame(skenario = name,
    total_kendaraan = sum(e$kendaraan_dedicated), tambahan_kendaraan = sum(e$kendaraan_dedicated-assumptions$kendaraan_dedicated),
    maximum_flow_unit_per_hari = r$value, verifikasi_igraph = ref,
    minimum_cut = min(cuts$kapasitas_cut), jumlah_minimum_cut = sum(cuts$kapasitas_cut == min(cuts$kapasitas_cut)))
}
summary <- do.call(rbind, summary)
summary$tambahan_unit_per_hari <- summary$maximum_flow_unit_per_hari-summary$maximum_flow_unit_per_hari[1]
summary$kenaikan_persen <- summary$tambahan_unit_per_hari/summary$maximum_flow_unit_per_hari[1]*100
write.csv(summary, file.path(out, "ringkasan_whatif.csv"), row.names = FALSE)
saveRDS(list(results = results, summary = summary), file.path(out, "hasil_maximum_flow.rds"))
write.csv(data.frame(pemeriksaan = "Uji pembatalan aliran melalui arc balik", hasil = test_result$value,
                     harapan = 2, arc_balik_dipakai = any(test_result$iterations$memakai_arc_balik)),
          file.path(out, "verifikasi_arc_balik.csv"), row.names = FALSE)

base <- results$dasar
g <- igraph::graph_from_data_frame(base$edges[c("dari", "ke", "kapasitas_unit_per_hari")], directed = TRUE,
                                  vertices = data.frame(name = nodes$node))
layout <- matrix(c(0, 1.5, 1.5, 3.3, 3.3, 5, 1.5, 2.5, 0.5, 2.5, 0.5, 1.5), ncol = 2)
rownames(layout) <- c("S", "A", "B", "C", "D", "T")
png(file.path(out, "diagram_aliran_maksimum.png"), width = 1500, height = 1050, res = 150)
par(mar = c(4, 2, 4, 2))
endpoints <- igraph::ends(g, igraph::E(g), names = TRUE)
ix <- match(paste0(endpoints[, 1], endpoints[, 2]), base$final$edge_id)
cut_ids <- base$cut$edge_id
plot(g, layout = layout[igraph::V(g)$name, ], vertex.size = 30,
  vertex.label.cex = 1.3, vertex.label.color = "#16324f", vertex.frame.color = "#16324f",
  vertex.color = ifelse(igraph::V(g)$name %in% base$source_side, "#f8d8d2", "#edf3f8"),
  edge.label = paste0(base$final$aliran_unit_per_hari[ix], "/", base$final$kapasitas_unit_per_hari[ix]),
  edge.label.cex = 1.1, edge.arrow.size = 0.5,
  edge.color = ifelse(base$final$edge_id[ix] %in% cut_ids, "#bd3425", "#527d97"),
  edge.width = ifelse(base$final$edge_id[ix] %in% cut_ids, 3, 1.5),
  main = sprintf("Maximum Flow skenario armada: %g unit muatan/hari", base$value))
mtext("Label = aliran/kapasitas; merah = sisi minimum cut. Seluruh kapasitas dari asumsi perencanaan.", side = 1, line = 0.8, cex = 0.75)
mtext("Bukan kapasitas aktual jaringan jalan atau perusahaan di Cikarang.", side = 1, line = 2.3, cex = 0.75)
dev.off()

png(file.path(out, "tabel_iterasi_edmonds_karp.png"), width = 1800, height = 900, res = 150)
par(mar = c(5, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, nrow(base$iterations)+3))
title("Edmonds-Karp: jalur augmentasi dan tambahan aliran")
x <- c(0.04, 0.28, 0.60, 0.79, 0.94); yhead <- nrow(base$iterations)+2
rect(0, yhead-0.45, 1, yhead+0.45, col = "#16324f", border = NA)
text(x, yhead, c("Iter.", "Jalur BFS", "Residual sebelum", "Tambahan", "Kumulatif"), col = "white", font = 2)
for (i in seq_len(nrow(base$iterations))) {
  y <- nrow(base$iterations)+1-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  row <- base$iterations[i, ]
  text(x, y, c(row$iterasi, row$jalur_augmentasi, row$residual_sebelum, row$tambahan_aliran, row$aliran_kumulatif), cex = 0.95)
}
mtext("Semua besaran aliran dalam unit muatan standar/hari. Tambahan = minimum residual sepanjang jalur.", side = 1, line = 1, cex = 0.8)
mtext("Setelah iterasi terakhir, BFS tidak lagi menemukan jalur S-T pada graf residual.", side = 1, line = 2.8, cex = 0.8)
dev.off()
png(file.path(out, "tabel_whatif.png"), width = 1800, height = 900, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 7))
title("What-if kapasitas armada dan aliran maksimum")
xx <- c(0.24, 0.57, 0.76, 0.93)
rect(0, 5.9, 1, 6.7, col = "#16324f", border = NA)
text(xx, 6.3, c("Skenario", "Total kendaraan", "Max flow/hari", "Kenaikan (%)"), col = "white", font = 2)
titles <- c("Dasar", "Tambah 1 kendaraan D-T", "Tambah 1 kendaraan S-A", "Tambah 1 di S-A, S-B, B-D, C-T")
for (i in seq_len(nrow(summary))) {
  y <- 5.3-(i-1)*1.1
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xx, y, c(titles[i], summary$total_kendaraan[i], summary$maximum_flow_unit_per_hari[i],
               sprintf("%.2f", summary$kenaikan_persen[i])), cex = 0.95)
}
mtext("Semua hasil merupakan skenario perencanaan. Muatan/hari bukan kapasitas aktual Cikarang.", side = 1, line = 1, cex = 0.8)
mtext("Kendaraan khusus tiap link; kapasitas dihitung ulang dari ritase dan muatan tetap.", side = 1, line = 2.7, cex = 0.8)
mtext("Verifikasi: Edmonds-Karp eksplisit, igraph max_flow, dan enumerasi seluruh cut.", side = 1, line = 4.3, cex = 0.75)
dev.off()
cat("Iterasi dasar:\n"); print(base$iterations, row.names = FALSE)
cat("Aliran dan residual:\n"); print(base$final[c("edge_id", "kapasitas_unit_per_hari", "aliran_unit_per_hari", "residual_maju", "residual_balik")], row.names = FALSE)
cat("Minimum cut:\n"); print(base$all_cuts[base$all_cuts$kapasitas_cut == base$value, ], row.names = FALSE)
cat("What-if:\n"); print(summary, row.names = FALSE)
```

**Out [11]**

```text
null device 
          1 
null device 
          1 
null device 
          1 
Iterasi dasar:
 iterasi           jalur_augmentasi  residual_sebelum tambahan_aliran
       1           S -> A -> C -> T        10 | 8 | 8               8
       2           S -> B -> D -> T        8 | 9 | 12               8
       3      S -> A -> B -> D -> T     2 | 5 | 1 | 4               1
       4 S -> A -> B -> C -> D -> T 1 | 4 | 3 | 4 | 3               1
 aliran_kumulatif memakai_arc_balik
                8             FALSE
               16             FALSE
               17             FALSE
               18             FALSE
Aliran dan residual:
 edge_id kapasitas_unit_per_hari aliran_unit_per_hari residual_maju
      SA                      10                   10             0
      SB                       8                    8             0
      AB                       5                    2             3
      AC                       8                    8             0
      BC                       3                    1             2
      BD                       9                    9             0
      CD                       4                    1             3
      CT                       8                    8             0
      DT                      12                   10             2
 residual_balik
             10
              8
              2
              8
              1
              9
              1
              8
             10
Minimum cut:
 sisi_source         sisi_sink edge_cut kapasitas_cut
           S A | B | C | D | T  SA | SB            18
What-if:
                         skenario total_kendaraan tambahan_kendaraan
                            dasar              16                  0
            tambah_1_kendaraan_DT              17                  1
            tambah_1_kendaraan_SA              17                  1
 tambah_4_kendaraan_terkoordinasi              20                  4
 maximum_flow_unit_per_hari verifikasi_igraph minimum_cut jumlah_minimum_cut
                         18                18          18                  1
                         18                18          18                  1
                         20                20          20                  2
                         23                23          23                  2
 tambahan_unit_per_hari kenaikan_persen
                      0         0.00000
                      0         0.00000
                      2        11.11111
                      5        27.77778
```

![Output cell 11: diagram_aliran_maksimum.png](../Hasil/Maximum_Flow/diagram_aliran_maksimum.png)

![Output cell 11: tabel_iterasi_edmonds_karp.png](../Hasil/Maximum_Flow/tabel_iterasi_edmonds_karp.png)

![Output cell 11: tabel_whatif.png](../Hasil/Maximum_Flow/tabel_whatif.png)

## G.12 Rendering persamaan matematika

Berkas: [Kode/17_rumus_laporan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/17_rumus_laporan.R). Kode sumber asli ditampilkan berikut.

**In [12]**

```r
# Render persamaan matematika untuk PDF; tidak mengubah hasil analisis.
stopifnot(file.exists("Operasi_Riset.Rproj"))
out <- "Laporan/assets/rumus"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
windowsFonts(TNR = windowsFont("Times New Roman"))
eqs <- list(
  mm1 = expression(rho == frac(lambda, mu) ~~ ";" ~~ P[0] == 1-rho ~~ ";" ~~ L[q] == frac(rho^2,1-rho)),
  little = expression(L[s] == lambda*W[s] ~~ ";" ~~ L[q] == lambda*W[q] ~~ ";" ~~ W[s] == W[q]+frac(1,mu)),
  mmc0 = expression(P[0] == bgroup("[", sum(frac(a^n, factorial(n)), n==0, c-1)+frac(a^c,factorial(c)*(1-rho)), "]")^{-1}),
  mmc = expression(a == frac(lambda,mu) ~~ ";" ~~ rho == frac(lambda,c*mu) ~~ ";" ~~ P[wait] == frac(a^c*P[0],factorial(c)*(1-rho))),
  mmcq = expression(L[q] == frac(P[wait]*rho,1-rho) ~~ ";" ~~ L[s] == L[q]+a ~~ ";" ~~ W[q] == frac(L[q],lambda)),
  hav1 = expression(a == sin(frac(Delta*phi,2))^2+cos(phi[1])*cos(phi[2])*sin(frac(Delta*lambda,2))^2),
  hav2 = expression(d == 2*R*atan2(sqrt(a),sqrt(1-a)) ~~ ";" ~~ R == 6371008.8~m),
  dijkstra = expression(d[v] %<-% plain("min")*bgroup("(",list(d[v],d[u]+w[uv]),")")),
  capacity = expression(c[uv] == n[uv]*floor(frac(60*H[uv],t[uv]))*q[uv]),
  flow = expression(max~Z == sum(f[Sj],j) ~~ ";" ~~ 0 <= f[uv] ~~ ";" ~~ f[uv] <= c[uv]),
  residual = expression(r[uv] == c[uv]-f[uv] ~~ ";" ~~ r[vu] == f[uv] ~~ ";" ~~ Delta == plain("min")*bgroup("(",r[uv],")"))
)
for (name in names(eqs)) {
  png(file.path(out,paste0(name,".png")), width=2400, height=430, res=300, bg="white")
  par(mar=c(0,0,0,0), family="TNR")
  plot.new(); plot.window(xlim=c(0,1),ylim=c(0,1))
  cex <- 1.5
  width <- strwidth(eqs[[name]],units="inches",cex=cex)
  cex <- min(cex,cex*7.2/width)
  text(0.5,0.5,eqs[[name]],cex=cex)
  dev.off()
}
cat("Persamaan laporan selesai dirender.\n")
```

**Out [12]**

```text
Persamaan laporan selesai dirender.
```

## G.13 Pemeriksaan lingkungan R

Berkas: [Kode/00_periksa_lingkungan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/00_periksa_lingkungan.R). Kode sumber asli ditampilkan berikut.

**In [13]**

```r
# Jalankan dari direktori utama proyek, misalnya setelah membuka .Rproj.
# Pemeriksaan ini tidak menghitung atau mengubah data tugas.
if (!file.exists("Operasi_Riset.Rproj")) {
  stop("Buka proyek Operasi_Riset.Rproj atau arahkan working directory ke folder utama.")
}

folder_hasil <- file.path("Hasil", "Pemeriksaan")
dir.create(folder_hasil, recursive = TRUE, showWarnings = FALSE)

# Catat versi R, sistem operasi, dan paket yang tersedia tanpa instalasi.
writeLines(capture.output(sessionInfo()),
           file.path(folder_hasil, "session_info.txt"))
paket <- c("jsonlite", "sf", "igraph", "ggplot2", "readr", "dplyr")
status <- data.frame(
  paket = paket,
  tersedia = vapply(paket, requireNamespace, logical(1), quietly = TRUE)
)
write.csv(status, file.path(folder_hasil, "status_paket.csv"), row.names = FALSE)

cat("Versi:", R.version.string, "\n")
cat("Working directory:", getwd(), "\n")
print(status, row.names = FALSE)
cat("Pemeriksaan selesai. Status paket dan informasi sesi tersimpan di",
    folder_hasil, "\n")
```

**Out [13]**

```text
Versi: R version 4.5.2 (2025-10-31 ucrt) 
Working directory: C:/Users/Hype/Desktop/OneDrive/Documents/Matakulia Semester 3/Riset Operasi/Week 13 
    paket tersedia
 jsonlite     TRUE
       sf    FALSE
   igraph     TRUE
  ggplot2     TRUE
    readr     TRUE
    dplyr     TRUE
Pemeriksaan selesai. Status paket dan informasi sesi tersimpan di Hasil/Pemeriksaan 
```

## G.14 Pengambilan snapshot OSM

Berkas: [Kode/02_ambil_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/02_ambil_data_cikarang.R). Kode sumber asli ditampilkan berikut.

```r
# Unduh data sekunder publik OpenStreetMap melalui Overpass.
# Input: dua kueri tersimpan; output: JSON mentah dan metadata pengambilan.
# Jalankan dari root proyek. Tidak memasang paket dan tidak menghitung rute.
stopifnot(file.exists("Operasi_Riset.Rproj"))
if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Paket jsonlite diperlukan.")
if (!requireNamespace("curl", quietly = TRUE)) stop("Paket curl diperlukan untuk POST.")
folder <- "Data/Referensi/Cikarang"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
options(timeout = 120)
endpoint <- Sys.getenv("OVERPASS_ENDPOINT", "https://overpass-api.de/api/interpreter")
jobs <- c("01_kandidat_lokasi", "02_jaringan_jalan")
for (job in jobs) {
  query_path <- file.path(folder, paste0(job, ".overpassql"))
  output <- file.path(folder, paste0(job, ".json"))
  if (file.exists(output)) {
    cat("File sudah tersedia; unduhan tidak diulang:", output, "\n")
    next
  }
  query <- paste(readLines(query_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  temp <- tempfile(fileext = ".json", tmpdir = folder)
  cat("Mengambil:", job, "\n")
  mulai <- format(Sys.time(), tz = "UTC", usetz = TRUE)
  tryCatch({
    diagnostic <- file.path(folder, paste0(job, "_respons_gagal.txt"))
    cached <- if (file.exists(diagnostic)) tryCatch(
      jsonlite::fromJSON(diagnostic, simplifyVector = FALSE), error = function(e) NULL
    ) else NULL
    recovered <- !is.null(cached$elements) && length(cached$elements) > 0 && is.null(cached$remark)
    if (recovered) {
      # Gunakan kembali respons UTF-8 yang utuh; tidak perlu unduhan ulang.
      file.copy(diagnostic, temp, overwrite = TRUE)
      mulai <- NA_character_
      retrieved <- format(file.info(diagnostic)$mtime, tz = "UTC", usetz = TRUE)
      cat("Menggunakan respons unduhan tersimpan yang berhasil diperiksa.\n")
    } else {
    handle <- curl::new_handle()
    curl::handle_setopt(handle, postfields = paste0("data=", curl::curl_escape(query)),
                        timeout = 120, connecttimeout = 20)
    curl::handle_setheaders(handle, "Content-Type" = "application/x-www-form-urlencoded")
    response <- curl::curl_fetch_disk(endpoint, temp, handle = handle)
    if (response$status_code != 200) stop(paste("HTTP", response$status_code))
    retrieved <- format(Sys.time(), tz = "UTC", usetz = TRUE)
    }
    # Baca langsung sebagai UTF-8 agar tidak mengikuti encoding Windows.
    raw <- tryCatch(jsonlite::fromJSON(temp, simplifyVector = FALSE), error = function(e) {
      file.copy(temp, diagnostic, overwrite = TRUE)
      stop(paste("Respons tidak dapat dibaca sebagai JSON; lihat", diagnostic))
    })
    if (!is.null(raw$remark)) stop(paste("Overpass:", raw$remark))
    if (is.null(raw$elements) || length(raw$elements) == 0) stop("Data kosong.")
    if (!file.rename(temp, output)) stop("Gagal menyimpan JSON mentah.")
    meta <- list(sumber = "OpenStreetMap contributors via Overpass API",
      lisensi = "ODbL 1.0", endpoint = endpoint, query_file = query_path,
      bbox_south_west_north_east = c(-6.34, 107.10, -6.26, 107.19),
      cakupan = "Kotak eksplorasi sekitar Jababeka; bukan batas administratif Cikarang",
      request_started_utc = mulai,
      retrieved_utc = retrieved, recovered_from_saved_response = recovered,
      osm_base = raw$osm3s$timestamp_osm_base,
      elements = length(raw$elements), query_md5 = unname(tools::md5sum(query_path)),
      data_md5 = unname(tools::md5sum(output)))
    jsonlite::write_json(meta, file.path(folder, paste0(job, "_metadata.json")),
                         pretty = TRUE, auto_unbox = TRUE)
    cat("Tersimpan:", output, "-", length(raw$elements), "elemen\n")
  }, error = function(e) {
    if (file.exists(temp)) unlink(temp)
    stop(paste("Gagal mengambil", job, ":", conditionMessage(e)), call. = FALSE)
  })
}
```

Cell pengambilan sumber ini tidak dijalankan ulang karena memakai arsip data yang sudah tersedia; tidak ada output eksekusi baru yang ditampilkan.

## G.15 Audit snapshot OSM

Berkas: [Kode/03_periksa_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/03_periksa_data_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [14]**

```r
# Inventaris hasil unduhan Cikarang; belum memilih Nodes final atau menghitung rute.
stopifnot(file.exists("Operasi_Riset.Rproj"))
if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Paket jsonlite diperlukan.")
folder <- "Data/Referensi/Cikarang"
jobs <- c("01_kandidat_lokasi", "02_jaringan_jalan")
files <- file.path(folder, paste0(jobs, ".json"))
if (!all(file.exists(files))) stop("JSON Cikarang belum lengkap. Jalankan skrip 02 atau ekspor raw data dari Overpass Turbo.")
read_osm <- function(f) {
  d <- jsonlite::fromJSON(f, simplifyVector = FALSE)
  if (!is.null(d$remark) || is.null(d$elements) || !length(d$elements)) stop("Respons Overpass gagal/kosong: ", f)
  d
}
poi <- read_osm(files[1])
roads <- read_osm(files[2])
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
candidates <- do.call(rbind, lapply(poi$elements, function(x) {
  lat <- if (x$type == "node") x$lat else x$center$lat
  lon <- if (x$type == "node") x$lon else x$center$lon
  data.frame(id_osm = paste(x$type, x$id, sep = "/"),
    nama = tag(x, "name"), operator = tag(x, "operator"),
    latitude = if (is.null(lat)) NA_real_ else lat,
    longitude = if (is.null(lon)) NA_real_ else lon,
    jenis_koordinat = if (x$type == "node") "node" else "bbox_center_bukan_pintu_masuk",
    building = tag(x, "building"), industrial = tag(x, "industrial"),
    landuse = tag(x, "landuse"), man_made = tag(x, "man_made"),
    office = tag(x, "office"), shop = tag(x, "shop"),
    sumber_url = paste0("https://www.openstreetmap.org/", x$type, "/", x$id),
    status = "kandidat_belum_diverifikasi", stringsAsFactors = FALSE)
}))
stopifnot(!anyDuplicated(candidates$id_osm), all(is.finite(candidates$latitude)),
          all(is.finite(candidates$longitude)))
roadways <- Filter(function(x) x$type == "way" && nzchar(tag(x, "highway")), roads$elements)
nodes <- Filter(function(x) x$type == "node", roads$elements)
node_ids <- vapply(nodes, function(x) as.character(x$id), character(1))
refs <- unique(unlist(lapply(roadways, function(x) as.character(unlist(x$nodes)))))
missing <- setdiff(refs, node_ids)
stopifnot(length(roadways) > 0, length(missing) == 0)
road_table <- do.call(rbind, lapply(roadways, function(x) {
  data.frame(id_osm = paste0("way/", x$id), nama = tag(x, "name"),
    highway = tag(x, "highway"), oneway = tag(x, "oneway"),
    junction = tag(x, "junction"), access = tag(x, "access"),
    motor_vehicle = tag(x, "motor_vehicle"), hgv = tag(x, "hgv"),
    jumlah_node = length(x$nodes), stringsAsFactors = FALSE)
}))
dir.create("Data/Olahan/Cikarang", recursive = TRUE, showWarnings = FALSE)
write.csv(candidates, "Data/Olahan/Cikarang/kandidat_lokasi.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
write.csv(road_table, "Data/Olahan/Cikarang/inventaris_jalan.csv", row.names = FALSE, fileEncoding = "UTF-8")
summary <- data.frame(pemeriksaan = c("Kandidat objek", "Kandidat bernama", "Way jalan", "Node geometri", "Referensi node hilang", "Relasi restriction"),
  jumlah = c(nrow(candidates), sum(nzchar(candidates$nama)), nrow(road_table),
    length(nodes), length(missing), sum(vapply(roads$elements,
      function(x) x$type == "relation" && tag(x, "type") == "restriction", logical(1)))))
write.csv(summary, "Hasil/Shortest_Path/audit_cikarang.csv", row.names = FALSE)
print(summary, row.names = FALSE)
cat("Nama kandidat (maksimum 20):\n")
print(head(candidates$nama[nzchar(candidates$nama)], 20))
cat("Kandidat belum merupakan 6-10 titik final. Jarak dan rute belum dihitung.\n")
```

**Out [14]**

```text
           pemeriksaan jumlah
        Kandidat objek    232
      Kandidat bernama     49
             Way jalan  11992
         Node geometri  62883
 Referensi node hilang      0
    Relasi restriction     13
Nama kandidat (maksimum 20):
 [1] "Dynaplast DP06 Cikarang"           "PT. PRASTIWAHYU TUNAS ENGINEERING"
 [3] "PT Nissin Foods Indonesia"         "Sat Cikarang"                     
 [5] "PT. Chemco Harapan Nusantara"      "PT Samsung Electronic Indonesia"  
 [7] "Kao Indonesia"                     "Pabrik"                           
 [9] "Pabrik"                            "Pabrik"                           
[11] "Pabrik"                            "Pabrik"                           
[13] "Pabrik"                            "Pabrik"                           
[15] "Pabrik"                            "Pabrik"                           
[17] "Kawasan Industri Jababeka 3"       "Kawasan Industri Jababeka 2"      
[19] "Kawasan Industri Jababeka 5"       "PLTGU Bekasi Power"               
Kandidat belum merupakan 6-10 titik final. Jarak dan rute belum dihitung.
```

## G.16 Pengambilan sumber antrean lokal

Berkas: [Kode/10_ambil_sumber_antrian_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/10_ambil_sumber_antrian_cikarang.R). Kode sumber asli ditampilkan berikut.

**In [15]**

```r
# Arsip sumber sekunder lokal; simpan URL yang benar-benar berhasil.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("curl", quietly = TRUE),
          requireNamespace("jsonlite", quietly = TRUE))
folder <- "Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
dest <- file.path(folder, "Hoerunisa_Sukanta_2021.pdf")
urls <- c("https://ejournal.unis.ac.id/index.php/UNISTEK/article/download/1202/921",
          "https://scispace.com/pdf/penerapan-model-antrian-multi-channel-single-phase-pada-spbu-4njtnaybf8.pdf")
if (!file.exists(dest)) {
  errors <- character()
  for (url in urls) {
    tmp <- tempfile(tmpdir = folder, fileext = ".pdf")
    ok <- tryCatch({
      handle <- curl::new_handle(timeout = 60, connecttimeout = 15, followlocation = TRUE)
      response <- curl::curl_fetch_disk(url, tmp, handle = handle)
      stopifnot(response$status_code == 200)
      con <- file(tmp, "rb"); signature <- rawToChar(readBin(con, "raw", n = 5)); close(con)
      stopifnot(signature == "%PDF-")
      stopifnot(file.rename(tmp, dest))
      jsonlite::write_json(list(judul = "Penerapan Model Antrian Multi Channel-Single Phase pada SPBU Sempu Jurong Cikarang Utara",
        penulis = c("Ica Hoerunisa", "Sukanta"), tahun = 2021,
        doi = "10.33592/unistek.v8i1.1202", url_download = url,
        retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
        md5 = unname(tools::md5sum(dest))),
        file.path(folder, "metadata_sumber.json"), pretty = TRUE, auto_unbox = TRUE)
      TRUE
    }, error = function(e) { errors <<- c(errors, paste(url, conditionMessage(e))); FALSE })
    if (file.exists(tmp)) unlink(tmp)
    if (ok) break
  }
  if (!file.exists(dest)) stop(paste(errors, collapse = "\n"))
}
cat("Sumber PDF tersedia:", dest, "\n")

# Validasi arsip lokal dan tampilkan bukti ketersediaan sumber.
con <- file(dest, "rb"); signature <- rawToChar(readBin(con, "raw", n=5)); close(con)
stopifnot(signature == "%PDF-")
cat("Validasi format PDF:", signature, "\n")
cat("Ukuran berkas (byte):", file.info(dest)$size, "\n")
cat("MD5:", unname(tools::md5sum(dest)), "\n")
```

**Out [15]**

```text
Sumber PDF tersedia: Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf 
Validasi format PDF: %PDF- 
Ukuran berkas (byte): 392572 
MD5: 02902d0f010f640f5d966c3d397bad9d 
```

## G.17 Pengambilan sumber pembanding bank

Berkas: [Kode/13_ambil_callcenter_pembanding.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/13_ambil_callcenter_pembanding.R). Kode sumber asli ditampilkan berikut.

**In [16]**

```r
# Log November 1999; sumber utama Technion, mirror publik bila server utama gagal.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("curl", quietly = TRUE), requireNamespace("jsonlite", quietly = TRUE))
folder <- "Data/Referensi/Teori_Antrian/Anonymous_Bank"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
jobs <- list(
  list(file = "november.txt", urls = c(
    "https://serveng.technion.ac.il/files/Homeworks/callcenterdata/november.txt",
    "https://raw.githubusercontent.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/main/data/november.txt")),
  list(file = "documentation.pdf", urls = c(
    "https://serveng.technion.ac.il/files/Homeworks/callcenterdata/documentation.pdf",
    "https://raw.githubusercontent.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/main/data/documentation.pdf")))
metadata <- list()
for (job in jobs) {
  dest <- file.path(folder, job$file)
  if (file.exists(dest)) next
  for (url in job$urls) {
    tmp <- tempfile(tmpdir = folder)
    ok <- tryCatch({
      res <- curl::curl_fetch_disk(url, tmp, handle = curl::new_handle(timeout = 60, connecttimeout = 15, followlocation = TRUE))
      stopifnot(res$status_code == 200)
      if (grepl("pdf$", job$file)) {
        con <- file(tmp, "rb"); sig <- rawToChar(readBin(con, "raw", 5)); close(con)
        stopifnot(sig == "%PDF-")
      } else {
        first <- readLines(tmp, n = 3, warn = FALSE)
        stopifnot(length(first) >= 2, !any(grepl("<html|<!DOCTYPE", first, ignore.case = TRUE)))
      }
      stopifnot(file.rename(tmp, dest))
      metadata[[length(metadata)+1]] <- list(file = job$file, url_download = url,
        retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE), md5 = unname(tools::md5sum(dest)))
      TRUE
    }, error = function(e) { cat("Sumber belum berhasil:", url, "\n"); FALSE })
    if (file.exists(tmp)) unlink(tmp)
    if (ok) break
  }
  if (!file.exists(dest)) stop("Belum berhasil mengunduh ", job$file)
}
if (length(metadata)) jsonlite::write_json(metadata, file.path(folder, "metadata_unduhan.json"), pretty = TRUE, auto_unbox = TRUE)
cat("Log dan dokumentasi tersedia.\n")
# Tampilkan ringkasan berkas tanpa ID pelanggan atau nama petugas.
files <- file.path(folder, c("november.txt", "documentation.pdf"))
stopifnot(all(file.exists(files)))
cat("Arsip lokal tersedia; unduhan hanya dilakukan jika berkas belum ada.\n")
print(data.frame(berkas=basename(files), ukuran_byte=file.info(files)$size,
  md5=unname(tools::md5sum(files))), row.names=FALSE)
cat("Isi log mentah tidak ditampilkan karena memuat kolom identitas.\n")
```

**Out [16]**

```text
Log dan dokumentasi tersedia.
Arsip lokal tersedia; unduhan hanya dilakukan jika berkas belum ada.
            berkas ukuran_byte                              md5
      november.txt     4240161 423bc941963e02e89232da82fde84d4b
 documentation.pdf       35223 97447cfe17363a13fd99a8de2b863893
Isi log mentah tidak ditampilkan karena memuat kolom identitas.
```

# LAMPIRAN H. TAUTAN GITHUB DATASET DAN SELURUH SKRIP R

[Buka repositori GitHub proyek](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS). Klik Lihat untuk membuka halaman berkas dan Unduh untuk berkas aslinya. Tautan mengikuti cabang main dan membutuhkan koneksi internet.

CSV kecil umumnya dapat dipratinjau pada GitHub. CSV/JSON berukuran besar mungkin perlu diunduh; RDS adalah berkas R yang dibuka dengan readRDS(), bukan tabel pratinjau browser. Data sekunder dan dokumen sumber tetap mengikuti atribusi serta batas penggunaan pada laporan. Log bank mentah beridentitas tidak dipublikasikan.

## H.1 Dataset dan dokumen pendukung

**Tabel H.1 Tautan dataset dan dokumen pendukung (1/3)**

| Berkas | GitHub | Berkas asli |
| --- | --- | --- |
| [Data/Olahan/Cikarang/Edges_koridor.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Edges_koridor.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Edges_koridor.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/Edges_koridor.csv) |
| [Data/Olahan/Cikarang/Nodes_8_titik.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Nodes_8_titik.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Nodes_8_titik.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/Nodes_8_titik.csv) |
| [Data/Olahan/Cikarang/audit_restriction.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_restriction.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_restriction.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/audit_restriction.csv) |
| [Data/Olahan/Cikarang/audit_saringan_jalan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_saringan_jalan.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_saringan_jalan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/audit_saringan_jalan.csv) |
| [Data/Olahan/Cikarang/inventaris_jalan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/inventaris_jalan.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/inventaris_jalan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/inventaris_jalan.csv) |
| [Data/Olahan/Cikarang/jaringan_koridor.rds](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jaringan_koridor.rds) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jaringan_koridor.rds) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/jaringan_koridor.rds) |
| [Data/Olahan/Cikarang/jejak_segmen_edges.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) |
| [Data/Olahan/Cikarang/kandidat_lokasi.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/kandidat_lokasi.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/kandidat_lokasi.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/kandidat_lokasi.csv) |
| [Data/Olahan/Cikarang/koridor_tidak_tersedia.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/koridor_tidak_tersedia.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/koridor_tidak_tersedia.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/koridor_tidak_tersedia.csv) |
| [Data/Olahan/Cikarang/rancangan_koridor.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/rancangan_koridor.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/rancangan_koridor.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/rancangan_koridor.csv) |
| [Data/Olahan/Maximum_Flow/kapasitas_usulan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Maximum_Flow/kapasitas_usulan.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Maximum_Flow/kapasitas_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Maximum_Flow/kapasitas_usulan.csv) |
| [Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv) |

**Tabel H.1 Tautan dataset dan dokumen pendukung (2/3)**

| Berkas | GitHub | Berkas asli |
| --- | --- | --- |
| [Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv) |
| [Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv) |
| [Data/Referensi/Cikarang/01_kandidat_lokasi.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi.json) |
| [Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql) |
| [Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json) |
| [Data/Referensi/Cikarang/02_jaringan_jalan.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan.json) |
| [Data/Referensi/Cikarang/02_jaringan_jalan.overpassql](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.overpassql) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.overpassql) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan.overpassql) |
| [Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json) |
| [Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md) |
| [Data/Referensi/Cikarang/sumber_verifikasi.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/sumber_verifikasi.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/sumber_verifikasi.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/sumber_verifikasi.csv) |
| [Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) |
| [Data/Referensi/Maximum_Flow/nodes_usulan.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/nodes_usulan.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/nodes_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Maximum_Flow/nodes_usulan.csv) |

**Tabel H.1 Tautan dataset dan dokumen pendukung (3/3)**

| Berkas | GitHub | Berkas asli |
| --- | --- | --- |
| [Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf) |
| [Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json) |
| [Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf) |
| [Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png) |
| [Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv) |
| [Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json) |
| [Data/Referensi/Teori_Antrian/SUMBER.md](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SUMBER.md) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SUMBER.md) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SUMBER.md) |
| [Data/Referensi/Teori_Antrian/parameter_skenario.csv](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/parameter_skenario.csv) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/parameter_skenario.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/parameter_skenario.csv) |

## H.2 Seluruh skrip R

**Tabel H.2 Tautan seluruh skrip r**

| Berkas | GitHub | Berkas asli |
| --- | --- | --- |
| [Kode/00_periksa_lingkungan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/00_periksa_lingkungan.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/00_periksa_lingkungan.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/00_periksa_lingkungan.R) |
| [Kode/02_ambil_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/02_ambil_data_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/02_ambil_data_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/02_ambil_data_cikarang.R) |
| [Kode/03_periksa_data_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/03_periksa_data_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/03_periksa_data_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/03_periksa_data_cikarang.R) |
| [Kode/04_pilih_titik_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/04_pilih_titik_cikarang.R) |
| [Kode/05_susun_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/05_susun_edges_cikarang.R) |
| [Kode/06_visualisasi_edges_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/06_visualisasi_edges_cikarang.R) |
| [Kode/07_dijkstra_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/07_dijkstra_cikarang.R) |
| [Kode/08_alternatif_whatif_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/08_alternatif_whatif_cikarang.R) |
| [Kode/09_teori_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/09_teori_antrian.R) |
| [Kode/10_ambil_sumber_antrian_cikarang.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/10_ambil_sumber_antrian_cikarang.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/10_ambil_sumber_antrian_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/10_ambil_sumber_antrian_cikarang.R) |
| [Kode/11_ambil_data_pembanding_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/11_ambil_data_pembanding_antrian.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/11_ambil_data_pembanding_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/11_ambil_data_pembanding_antrian.R) |
| [Kode/12_audit_data_sekunder_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/12_audit_data_sekunder_antrian.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/12_audit_data_sekunder_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/12_audit_data_sekunder_antrian.R) |
| [Kode/13_ambil_callcenter_pembanding.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/13_ambil_callcenter_pembanding.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/13_ambil_callcenter_pembanding.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/13_ambil_callcenter_pembanding.R) |
| [Kode/14_bandingkan_data_antrian.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/14_bandingkan_data_antrian.R) |
| [Kode/15_siapkan_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/15_siapkan_maximum_flow.R) |
| [Kode/16_maximum_flow.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/16_maximum_flow.R) |
| [Kode/17_rumus_laporan.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/17_rumus_laporan.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/17_rumus_laporan.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/17_rumus_laporan.R) |
| [Kode/19_jalankan_cells_R.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/19_jalankan_cells_R.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/19_jalankan_cells_R.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/19_jalankan_cells_R.R) |
| [Kode/lib/antrian_mmc.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/antrian_mmc.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/antrian_mmc.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/lib/antrian_mmc.R) |
| [Kode/lib/edmonds_karp.R](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/edmonds_karp.R) | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/edmonds_karp.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/lib/edmonds_karp.R) |

Skrip 11–12 merupakan audit kandidat Nigeria yang tidak dipakai pada analisis utama. Tautannya disertakan sebagai kelengkapan arsip kode, bukan rekomendasi menjalankannya dalam alur utama.
