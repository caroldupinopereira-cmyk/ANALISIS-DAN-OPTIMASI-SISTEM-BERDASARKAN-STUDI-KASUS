# Pemilihan delapan titik studi jalan Cikarang

## Tujuan dan ruang lingkup

Menyiapkan studi rute dari titik jalan sekitar Cikarang Dry Port menuju titik Jalan Cikarang Baru Raya sekitar objek OSM warehouse Kao Indonesia, dengan enam simpang pembanding/transit. Asal dan tujuan adalah skenario akademik, bukan bukti transaksi atau rute pengiriman nyata antarperusahaan. Tidak semua titik transit harus dilewati rute terpendek.

Cikarang Dry Port relevan sebagai acuan area logistik berdasarkan situs resmi: https://cikarangdryport.com/?id=8. Profil resmi Kao mencantumkan fasilitas Cikarang dan pusat logistik: https://www.kao.com/id/id/corporate/outline/profile/. Profil tersebut tidak membuktikan bahwa objek OSM warehouse yang dipakai sebagai acuan sama dengan alamat pusat logistik resminya.

Dataset memenuhi jumlah minimum lima lokasi melalui delapan titik jalan nyata ber-ID OSM. Label A-H dan nama simpang merupakan label analisis berdasarkan nama jalan yang bertemu, bukan klaim nama simpang resmi. Dataset lapangan sekunder ini terpisah dari contoh dosen yang tetap menggunakan enam simpul A-F.

## Titik terpilih

| Label | Peran | Titik | ID node OSM |
|---|---|---|---|
| A | Asal skenario | Jalan sekitar Cikarang Dry Port | 4987743803 |
| B | Transit | Raya Cibarusah - Industri Pasir Gombong | 1285642696 |
| C | Transit | Jababeka Raya - Jababeka IV | 1995413272 |
| D | Transit | Inspeksi Kalimalang - Jababeka IV | 1995532414 |
| E | Transit | Industri Utara 1 - Industri Utara 2 | 1766017868 |
| F | Transit | Industri Selatan - Niaga Raya | 1994925860 |
| G | Transit | Kali Malang Jababeka - Tarum Barat 1 | 6310218508 |
| H | Tujuan skenario | Cikarang Baru Raya sekitar objek Kao | 4881067022 |

Pemilihan mencakup titik utara dan selatan serta percabangan di sisi barat dan tengah, sehingga dapat digunakan untuk menilai alternatif koridor. Ini bukan pemilihan acak atau sampel representatif seluruh Cikarang. Jalan tanpa nama di A tidak diberi nama rekaan. Titik A dan H adalah representasi titik jalan; kedekatan geografis tidak membuktikan gerbang ataupun hak akses fasilitas.

## Pemeriksaan komputasi

Skrip R `Kode/04_pilih_titik_cikarang.R` memeriksa bahwa delapan ID unik ditemukan dalam snapshot, dipakai oleh jalan hasil saringan, dan berada pada satu komponen terhubung kuat pada graf berarah awal. Arah `oneway`, `oneway=-1`, dan arah bawaan roundabout digunakan. Jalan service/tol serta akses eksplisit no/private dikeluarkan pada saringan awal.

Hasil: kedelapan titik saling terjangkau dalam audit topologi awal. Ini belum membuktikan rute operasional legal: relasi larangan belok, batas kendaraan, akses bersyarat, barrier dan izin lapangan belum diterapkan. Jenis kendaraan dan asumsi model harus ditetapkan secara eksplisit sebelum membuat hasil rute final. Audit bukan Dijkstra berbobot dan belum mengukur jarak.

Peta `peta_8_titik.png` memperlihatkan posisi titik pada geometri jalan OSM. Garis latar tidak berarti semua jalan boleh dilalui atau termasuk Edges final. Tidak ada garis lurus antarfasilitas yang digunakan sebagai jarak jalan.

## Hasil dan tahap selanjutnya

- `Data/Olahan/Cikarang/Nodes_8_titik.csv`: koordinat, ID OSM, nama jalan, peran, alasan pemilihan, dan status verifikasi.
- `Hasil/Shortest_Path/peta_8_titik.png`: peta posisi.
- Jalankan ulang dengan `source("Kode/04_pilih_titik_cikarang.R")` dari root proyek.

Berikutnya: tetapkan moda dan asumsi akses, susun graf jalan dengan penanganan pembatasan yang relevan, hitung panjang mengikuti geometri, lalu bangun tabel Edges yang dapat ditelusuri ke way/node OSM. Jaringan delapan titik adalah abstraksi; simpang jalan di antara titik-titik ini tidak boleh dihilangkan tanpa mempertahankan konektivitas, panjang, serta pembatasan gerak.
