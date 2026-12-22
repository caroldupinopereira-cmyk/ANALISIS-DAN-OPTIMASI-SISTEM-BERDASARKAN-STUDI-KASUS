# Tugas Individu Operasi Riset

Proyek analisis Teori Antrian, Shortest Path, dan Maximum Flow menggunakan R.


## Laporan dan notebook

Identitas: **Carol Dupino Pereira**, NIM **52250051**, Program Studi Sains Data, **Institut Teknologi Sains Bandung**. Dosen: **Bakti Siregar, M.Sc., CDS.**

- [Laporan PDF](Laporan/Laporan_Operasi_Riset_Carol_Dupino_Pereira_Revisi.pdf): 90 halaman, termasuk cell kode R dan output pada Lampiran G.
- [Notebook HTML](Laporan/Notebook_Operasi_Riset.html): unduh lalu buka di browser; kode dapat dilipat, output teks dan gambar sudah tertanam.
- [Notebook IPYNB](Laporan/Notebook_Operasi_Riset.ipynb): 16 cell R dengan output aktual; eksekusi ulang melalui Jupyter membutuhkan kernel R/IRkernel.
- [Naskah Markdown](Laporan/Laporan_Operasi_Riset_Carol_Dupino_Pereira.md): versi yang dapat diedit.

Output direkam dengan `Kode/19_jalankan_cells_R.R`; HTML/IPYNB dibangun dengan `Kode/20_buat_notebook.py`, dan PDF melalui `Kode/18_susun_laporan.py`. Eksekusi R menghasilkan ulang angka utama yang sama: Wq 16 dan 0,761905 menit; rute A-F-H 11,068709 km; maximum flow skenario armada 18 unit/hari.

Log bank mentah dengan kolom identitas tidak dimasukkan ke Git. Ekstrak tanpa identitas dan contoh 30 kejadian tersedia di `Data/Olahan/Teori_Antrian/`. Untuk mengulang tahap yang membutuhkan log mentah, jalankan skrip pengambilan `Kode/13_ambil_callcenter_pembanding.R` terlebih dahulu; hasil unduhan tetap diabaikan Git. Sumber, atribusi, dan batas penggunaan tercatat pada metadata/laporan. Kandidat Nigeria yang tidak dipakai dan gambar pemeriksaan internal tidak dipublikasikan.

Status: draf untuk tinjauan penulis; tanda tangan deklarasi dan presentasi belum diselesaikan.

## Struktur folder

- `Data/`: data penelitian Cikarang, sumber, dan hasil pengolahan.
- `Data/Referensi/`: unduhan tambahan, catatan sumber, dan bukti verifikasi.
- `Data/Olahan/`: tabel Nodes, Edges, dan data lain hasil pengolahan.
- `Kode/`: skrip R dengan urutan nomor pengerjaan.
- `Hasil/Pemeriksaan/`: hasil pemeriksaan lingkungan; bukan hasil analisis tugas.
- `Hasil/Teori_Antrian/`, `Hasil/Shortest_Path/`, `Hasil/Maximum_Flow/`: tabel dan grafik analisis.
- `Laporan/`: draf dan laporan akhir.
- `Presentasi/`: bahan dan slide presentasi.

## Menjalankan proyek

1. Buka `Operasi_Riset.Rproj` melalui RStudio.
2. Jalankan `source("Kode/00_periksa_lingkungan.R")` pada Console.
3. Periksa keluaran di `Hasil/Pemeriksaan/`.

Alternatif dari PowerShell pada folder utama:

```powershell
& 'C:/Program Files/R/R-4.5.2/bin/Rscript.exe' --vanilla Kode/00_periksa_lingkungan.R
```

Skrip pemeriksaan tidak memasang paket. Status paket dan informasi sesi dicatat untuk menentukan kebutuhan pada tahap analisis berikutnya.

## Status pengerjaan

Tahap 1 selesai: lingkungan R dan struktur proyek tersedia.

Wilayah penelitian adalah Cikarang, Jawa Barat. Pengambilan awal difokuskan pada kotak sekitar Jababeka (bukan batas administratif atau pilihan titik final). Data Roma dan hasil audit yang tidak digunakan telah dihapus sesuai keputusan pengguna.

Kueri dan panduan tersedia di `Data/Referensi/Cikarang/`. Jalankan `source("Kode/02_ambil_data_cikarang.R")` untuk mengunduh snapshot data, lalu `source("Kode/03_periksa_data_cikarang.R")` untuk memeriksa kandidat dan jaringan jalan. Tabel olahan Cikarang berada di `Data/Olahan/Cikarang/`.

Pengambilan dan audit Cikarang berhasil: 232 kandidat objek (49 bernama), 11.992 way jalan, 62.883 node, dan 13 relasi pembatasan belok. Tidak ada referensi node jalan yang hilang. Catatan lengkap: `Hasil/Shortest_Path/pengambilan_data_cikarang.md`.

Delapan titik studi jalan A-H telah dipilih sebagai rancangan dengan `Kode/04_pilih_titik_cikarang.R`; tabel tersedia di `Data/Olahan/Cikarang/Nodes_8_titik.csv` dan peta di `Hasil/Shortest_Path/peta_8_titik.png`. Audit topologi awal menunjukkan satu komponen berarah yang sama. Asal/tujuan adalah titik jalan sekitar fasilitas, bukan gerbang yang telah diverifikasi. Dasar dan keterbatasan: `Hasil/Shortest_Path/pemilihan_8_titik.md`.

Tabel Edges telah disusun menggunakan `Kode/05_susun_edges_cikarang.R`, dengan 23 koridor berarah dari 13 pasangan rancangan. Panjang dihitung sepanjang segmen geometri OSM. Pembatasan akses disaring secara konservatif, termasuk mengecualikan seluruh way terkait relasi restriction. Skenario memakai kendaraan roda empat ringan; hasil tidak mewakili semua jalan atau jarak optimum operasional Cikarang. Dasar, rumus, dan keterbatasan: `Hasil/Shortest_Path/penyusunan_edges.md`.

Jalankan `Kode/06_visualisasi_edges_cikarang.R` untuk tabel ringkasan dan peta koridor. Edges, jejak segmen, audit akses, dan objek RDS tersedia di `Data/Olahan/Cikarang/`.

Dijkstra A-H selesai dengan `Kode/07_dijkstra_cikarang.R`: rute A-F-H sepanjang 11,068709042 km pada jaringan studi. Implementasi eksplisit cocok dengan igraph Dijkstra dan pemeriksaan tambahan Bellman-Ford. Tabel iterasi, pendahulu, relaksasi, jejak rute, dan peta berada di `Hasil/Shortest_Path/`. Penjelasan langkah manual: `Hasil/Shortest_Path/panduan_manual_dijkstra.md`.

Perbandingan alternatif dan dua skenario what-if selesai melalui `Kode/08_alternatif_whatif_cikarang.R`. Rute pembanding terpendek berikutnya A-B-F-H adalah 12,139048815 km; rute dasar menghemat 8,817328% terhadapnya. Tanpa edge FH, rute berubah menjadi A-F-G-H (12,892420430 km). Penutupan hipotetis satu segmen fisik dengan penghitungan ulang semua koridor menghasilkan A-F-H dengan lintasan berbeda (11,821638362 km). Hasil dan rekomendasi: `Hasil/Shortest_Path/Alternatif_WhatIf/analisis_alternatif_whatif.md`.


Sesuai keputusan pengguna, bagian Shortest Path hanya menggunakan studi Cikarang; analisis terpisah jaringan contoh dosen telah dihapus.

Teori Antrian berbasis parameter yang telah disepakati (lambda=12/jam, mu=15/jam per server) selesai melalui `Kode/09_teori_antrian.R`. M/M/1 memberi Wq=16 menit, M/M/2 memberi Wq=0,761905 menit. Skenario kenaikan kedatangan 20% dan 50% serta verifikasi birth-death tersedia di `Hasil/Teori_Antrian/`. Panduan rumus, perhitungan manual, interpretasi, dan rekomendasi: `Hasil/Teori_Antrian/analisis_dan_perhitungan_manual.md`.

Data sekunder antrean dilengkapi dengan dua sumber terpisah sesuai pilihan pengguna: SPBU Sempu Jurong Cikarang (434 kendaraan pada 9 interval satu jam; laju hasil audit 48,222222/jam) dan log call center Anonymous Bank (kohor 77 kedatangan, dengan contoh 30 kejadian bertimestamp konsisten). Sumber lokal masih agregat, bukan 30 catatan individu. Pada pembanding ada prioritas/abandonment dan beberapa petugas; satu/dua server hipotetis tidak stabil. Data tidak dipaksakan cocok dengan M/M/1 atau M/M/2.

Jalankan `Kode/14_bandingkan_data_antrian.R` untuk analisis kedua sumber. Metadata, PDF/dokumentasi, dan data sumber tersedia di `Data/Referensi/Teori_Antrian/`; ekstrak tanpa identitas di `Data/Olahan/Teori_Antrian/`. Analisis, keterbatasan, dan perbandingan lengkap: `Hasil/Teori_Antrian/Data_Sekunder/perbandingan_dan_kelayakan.md`. Audit kandidat Nigeria (skrip 11-12) tidak digunakan sebagai pembanding utama.

Persiapan Maximum Flow tersedia melalui `Kode/15_siapkan_maximum_flow.R`: usulan jaringan proses 6 simpul/9 link dengan kapasitas diturunkan dari asumsi armada khusus, siklus pulang-pergi, dan satuan muatan standar. Input sepenuhnya asumsi perencanaan, bukan kapasitas aktual Cikarang. Pendekatan kapasitas jalan PKJI dibahas sebagai pendukung karena input geometri/lalu lintas dan konversi barang belum lengkap. Perbedaan metode, audit segmen bersama, serta tabel asumsi: `Hasil/Maximum_Flow/perbandingan_pendekatan_dan_rancangan.md`.

Maximum Flow skenario armada selesai menggunakan `Kode/16_maximum_flow.R`: 18 unit muatan standar/hari; minimum cut adalah SA+SB=18. Penambahan satu kendaraan di DT tetap menghasilkan 18; satu kendaraan di SA menghasilkan 20; penambahan terkoordinasi di SA/SB/BD/CT menghasilkan 23. Semua skenario diverifikasi dengan igraph dan enumerasi cut. Detail hitung manual, residual, bottleneck, dan rekomendasi: `Hasil/Maximum_Flow/analisis_dan_perhitungan_manual.md`.

Hasil parameter tugas dan skenario armada tidak diklaim sebagai pengamatan atau kapasitas aktual Cikarang. Draf laporan BAB I-VI, jawaban reflektif, referensi, lampiran, dan deklarasi AI telah disusun. Presentasi belum dibuat; tinjauan pribadi dan tanda tangan penulis masih diperlukan.


Draf laporan individu (90 halaman) tersedia di `Laporan/Laporan_Operasi_Riset_Carol_Dupino_Pereira_Revisi.pdf`; naskah yang dapat diedit memiliki nama sama dengan ekstensi `.md`. Identitas tersimpan di `Laporan/identitas.json`. Susun ulang persamaan dengan `Kode/17_rumus_laporan.R`, lalu bangun PDF/Markdown dengan `Kode/18_susun_laporan.py` (Python dengan reportlab dan Pillow). Pemeriksaan angka utama dan catatan tinjauan tersedia di `Laporan/manifest_laporan.json` dan `Laporan/Catatan_tinjauan.md`.

Lampiran G menampilkan kode R lengkap dari 17 berkas yang dipakai untuk perhitungan, verifikasi, visualisasi, dan penyiapan sumber. Rujukan kode ditambahkan pada tabel dan gambar analisis. Blok kode pada Markdown sama dengan berkas .R asli; baris panjang dalam PDF dipenggal untuk tampilan.

Revisi cover: tulisan draf dihapus dari cover dan nama kampus ditulis kapital. G.16 dan G.17 kini memuat cell kode serta output validasi sumber yang benar-benar dijalankan. PDF dengan akhiran `_Revisi.pdf` adalah satu-satunya PDF laporan yang dipertahankan; versi sebelumnya telah dihapus.


<!-- BEGIN GITHUB LINKS -->
## Tautan GitHub dataset dan skrip R

[Buka repositori GitHub](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS)

Klik **Lihat** untuk halaman berkas di GitHub atau **Unduh** untuk berkas asli. CSV kecil dapat dipratinjau; JSON/CSV besar dan RDS mungkin harus diunduh. RDS dibuka di R dengan `readRDS()`. Log bank mentah yang memuat identitas tidak dipublikasikan.

## Dataset dan dokumen pendukung

| Berkas | Lihat | Unduh |
| --- | --- | --- |
| Data/Olahan/Cikarang/Edges_koridor.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Edges_koridor.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/Edges_koridor.csv) |
| Data/Olahan/Cikarang/Nodes_8_titik.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/Nodes_8_titik.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/Nodes_8_titik.csv) |
| Data/Olahan/Cikarang/audit_restriction.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_restriction.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/audit_restriction.csv) |
| Data/Olahan/Cikarang/audit_saringan_jalan.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/audit_saringan_jalan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/audit_saringan_jalan.csv) |
| Data/Olahan/Cikarang/inventaris_jalan.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/inventaris_jalan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/inventaris_jalan.csv) |
| Data/Olahan/Cikarang/jaringan_koridor.rds | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jaringan_koridor.rds) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/jaringan_koridor.rds) |
| Data/Olahan/Cikarang/jejak_segmen_edges.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/jejak_segmen_edges.csv) |
| Data/Olahan/Cikarang/kandidat_lokasi.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/kandidat_lokasi.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/kandidat_lokasi.csv) |
| Data/Olahan/Cikarang/koridor_tidak_tersedia.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/koridor_tidak_tersedia.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/koridor_tidak_tersedia.csv) |
| Data/Olahan/Cikarang/rancangan_koridor.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Cikarang/rancangan_koridor.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Cikarang/rancangan_koridor.csv) |
| Data/Olahan/Maximum_Flow/kapasitas_usulan.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Maximum_Flow/kapasitas_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Maximum_Flow/kapasitas_usulan.csv) |
| Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/anonymous_bank_november_tanpa_identitas.csv) |
| Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv) |
| Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Olahan/Teori_Antrian/kohor_bank_1999_11_09_12_13_PS.csv) |
| Data/Referensi/Cikarang/01_kandidat_lokasi.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi.json) |
| Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi.overpassql) |
| Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/01_kandidat_lokasi_metadata.json) |
| Data/Referensi/Cikarang/02_jaringan_jalan.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan.json) |
| Data/Referensi/Cikarang/02_jaringan_jalan.overpassql | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan.overpassql) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan.overpassql) |
| Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json) |
| Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/PANDUAN_PENGAMBILAN.md) |
| Data/Referensi/Cikarang/sumber_verifikasi.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Cikarang/sumber_verifikasi.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Cikarang/sumber_verifikasi.csv) |
| Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv) |
| Data/Referensi/Maximum_Flow/nodes_usulan.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Maximum_Flow/nodes_usulan.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Maximum_Flow/nodes_usulan.csv) |
| Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/documentation.pdf) |
| Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/Anonymous_Bank/metadata_unduhan.json) |
| Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/Hoerunisa_Sukanta_2021.pdf) |
| Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/bukti_halaman_14.png) |
| Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv) |
| Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/metadata_sumber.json) |
| Data/Referensi/Teori_Antrian/SUMBER.md | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/SUMBER.md) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/SUMBER.md) |
| Data/Referensi/Teori_Antrian/parameter_skenario.csv | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Data/Referensi/Teori_Antrian/parameter_skenario.csv) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Data/Referensi/Teori_Antrian/parameter_skenario.csv) |

## Seluruh skrip R

| Berkas | Lihat | Unduh |
| --- | --- | --- |
| Kode/00_periksa_lingkungan.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/00_periksa_lingkungan.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/00_periksa_lingkungan.R) |
| Kode/02_ambil_data_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/02_ambil_data_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/02_ambil_data_cikarang.R) |
| Kode/03_periksa_data_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/03_periksa_data_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/03_periksa_data_cikarang.R) |
| Kode/04_pilih_titik_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/04_pilih_titik_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/04_pilih_titik_cikarang.R) |
| Kode/05_susun_edges_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/05_susun_edges_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/05_susun_edges_cikarang.R) |
| Kode/06_visualisasi_edges_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/06_visualisasi_edges_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/06_visualisasi_edges_cikarang.R) |
| Kode/07_dijkstra_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/07_dijkstra_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/07_dijkstra_cikarang.R) |
| Kode/08_alternatif_whatif_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/08_alternatif_whatif_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/08_alternatif_whatif_cikarang.R) |
| Kode/09_teori_antrian.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/09_teori_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/09_teori_antrian.R) |
| Kode/10_ambil_sumber_antrian_cikarang.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/10_ambil_sumber_antrian_cikarang.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/10_ambil_sumber_antrian_cikarang.R) |
| Kode/11_ambil_data_pembanding_antrian.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/11_ambil_data_pembanding_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/11_ambil_data_pembanding_antrian.R) |
| Kode/12_audit_data_sekunder_antrian.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/12_audit_data_sekunder_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/12_audit_data_sekunder_antrian.R) |
| Kode/13_ambil_callcenter_pembanding.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/13_ambil_callcenter_pembanding.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/13_ambil_callcenter_pembanding.R) |
| Kode/14_bandingkan_data_antrian.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/14_bandingkan_data_antrian.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/14_bandingkan_data_antrian.R) |
| Kode/15_siapkan_maximum_flow.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/15_siapkan_maximum_flow.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/15_siapkan_maximum_flow.R) |
| Kode/16_maximum_flow.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/16_maximum_flow.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/16_maximum_flow.R) |
| Kode/17_rumus_laporan.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/17_rumus_laporan.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/17_rumus_laporan.R) |
| Kode/19_jalankan_cells_R.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/19_jalankan_cells_R.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/19_jalankan_cells_R.R) |
| Kode/lib/antrian_mmc.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/antrian_mmc.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/lib/antrian_mmc.R) |
| Kode/lib/edmonds_karp.R | [Lihat](https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/blob/main/Kode/lib/edmonds_karp.R) | [Unduh](https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/Kode/lib/edmonds_karp.R) |

<!-- END GITHUB LINKS -->

File render/screenshot pemeriksaan PDF dan folder sementara telah dibersihkan. Gambar pada `Hasil/` serta `Laporan/assets/` tetap dipertahankan karena dipakai oleh laporan dan kode pembangunnya.
