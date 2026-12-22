# Hasil perbaikan pengambilan data Cikarang

## Cakupan dan sumber

Wilayah penelitian: Cikarang, Jawa Barat. Kotak eksplorasi awal sekitar Jababeka: (-6.34, 107.10, -6.26, 107.19), urutan selatan-barat-utara-timur. Kotak ini bukan batas administratif atau pilihan lokasi final. Objek poligon yang beririsan dengan kotak dapat memiliki pusat atau bagian geometri di luar kotak. Rekursi node/relasi jalan dapat turut mengambil geometri di luar kotak.

Data sekunder OpenStreetMap diambil melalui Overpass API pada 22 Desember 2026. Waktu tepat pengambilan dan timestamp basis data tersimpan dalam metadata setiap JSON. Kueri dan checksum data disertakan agar proses dapat ditelusuri. Snapshot berikutnya dapat berbeda karena OpenStreetMap diperbarui.

## Hasil audit R

| Pemeriksaan | Jumlah |
|---|---:|
| Objek kandidat industri/logistik | 232 |
| Kandidat memiliki tag nama | 49 |
| Objek way bertag highway | 11.992 |
| Node dalam snapshot jaringan | 62.883 |
| Referensi node jalan yang hilang | 0 |
| Relasi restriction | 13 |

Jumlah way bukan jumlah rute atau jumlah sisi final pada graf analisis. Kandidat juga dapat mencakup area industri, bangunan, fasilitas dengan label generik Pabrik, dan representasi yang tumpang tindih. Angka 232 bukan jumlah gudang unik yang terverifikasi. Kandidat bernama belum otomatis memenuhi syarat lokasi penelitian.

## Verifikasi konteks awal

Cikarang Dry Port muncul dalam OSM dan situs resminya menjelaskan fasilitas pergudangan/logistik di Kota Jababeka: https://cikarangdryport.com/?id=8.

Kao Indonesia muncul dalam OSM. Profil resmi perusahaan mencantumkan fasilitas produksi dan pusat logistik di Cikarang: https://www.kao.com/id/id/corporate/outline/profile/. Ini belum membuktikan bahwa poligon OSM tertentu merupakan fasilitas yang tepat; diperlukan pencocokan lokasi sebelum memilih titik.

Tidak ada klaim bahwa perusahaan-perusahaan tersebut saling melakukan pengiriman. Hubungan pengiriman, peran asal/tujuan, dan asumsi skenario harus dinyatakan tersendiri.

## File dan reproduksi

- JSON mentah, kueri, metadata, sumber verifikasi, dan panduan: `Data/Referensi/Cikarang/`.
- Inventaris kandidat: `Data/Olahan/Cikarang/kandidat_lokasi.csv`.
- Inventaris jalan: `Data/Olahan/Cikarang/inventaris_jalan.csv`.
- Ringkasan audit: `Hasil/Shortest_Path/audit_cikarang.csv`.
- Jalankan `source("Kode/02_ambil_data_cikarang.R")`, kemudian `source("Kode/03_periksa_data_cikarang.R")` dari root proyek.

Server alternatif sempat mengembalikan halaman kesalahan basis data. Pengambilan berhasil memakai server utama. Respons jalan yang valid sempat ditolak oleh pemeriksaan teks dengan encoding bawaan Windows; pembacaan diperbaiki menjadi parsing file UTF-8 langsung dan respons lengkap dipulihkan tanpa unduh ulang. Metadata jalan menandai pemulihan respons; waktu mulai permintaan tidak diisi ulang dengan waktu fiktif.

## Tahap selanjutnya

Pilih 6-10 lokasi/simpang yang relevan dan dapat dihubungkan. Cocokkan identitas fasilitas, tentukan pintu masuk/akses jalan, tentukan moda kendaraan, periksa arah dan pembatasan, bentuk Nodes dan Edges, kemudian hitung jarak sepanjang geometri jalan. Belum dilakukan perhitungan jarak, Dijkstra, atau penetapan 6-10 titik final.

Data baru ini mendukung persiapan Shortest Path; data antrean serta kapasitas distribusi untuk Maximum Flow masih harus disiapkan terpisah.
