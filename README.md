# Tugas Individu Operasi Riset

Proyek analisis Teori Antrian, Shortest Path, dan Maximum Flow menggunakan R.


## Laporan dan notebook

Identitas: **Carol Dupino Pereira**, NIM **52250051**, Program Studi Sains Data, **Institut Teknologi Sains Bandung**. Dosen: **Bakti Siregar, M.Sc., CDS.**

- [Laporan PDF](Laporan/Laporan_Operasi_Riset_Carol_Dupino_Pereira_Revisi.pdf): 87 halaman, termasuk cell kode R dan output pada Lampiran G.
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


Draf laporan individu (87 halaman) tersedia di `Laporan/Laporan_Operasi_Riset_Carol_Dupino_Pereira_Revisi.pdf`; naskah yang dapat diedit memiliki nama sama dengan ekstensi `.md`. Identitas tersimpan di `Laporan/identitas.json`. Susun ulang persamaan dengan `Kode/17_rumus_laporan.R`, lalu bangun PDF/Markdown dengan `Kode/18_susun_laporan.py` (Python dengan reportlab dan Pillow). Pemeriksaan angka utama dan catatan tinjauan tersedia di `Laporan/manifest_laporan.json` dan `Laporan/Catatan_tinjauan.md`.

Lampiran G menampilkan kode R lengkap dari 17 berkas yang dipakai untuk perhitungan, verifikasi, visualisasi, dan penyiapan sumber. Rujukan kode ditambahkan pada tabel dan gambar analisis. Blok kode pada Markdown sama dengan berkas .R asli; baris panjang dalam PDF dipenggal untuk tampilan.

Revisi cover: tulisan draf dihapus dari cover dan nama kampus ditulis kapital. G.16 dan G.17 kini memuat cell kode serta output validasi sumber yang benar-benar dijalankan. PDF dengan akhiran `_Revisi.pdf` adalah versi terkini; PDF tanpa akhiran tersebut merupakan versi sebelumnya.
