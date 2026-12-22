# Data sekunder antrean: Cikarang dan pembanding luar Cikarang

## Keputusan penggunaan

Sesuai pilihan pengguna, dipakai dua sumber utama dengan fungsi berbeda: SPBU Sempu Jurong untuk konteks Cikarang dan log call center Anonymous Bank untuk perbandingan berbasis kejadian. Keduanya tidak digabung menjadi satu populasi. Data berasal dari penelitian historis, bukan pengukuran kondisi operasional saat ini.

| Aspek | Cikarang | Pembanding luar Cikarang |
|---|---|---|
| Lokasi/layanan | SPBU Sempu Jurong, kendaraan roda dua | Anonymous Bank, layanan call center tipe PS, Israel |
| Periode | 10-12 Desember 2020, tiga jam terpisah per hari | Kohor 9 November 1999, 12:00-13:00 waktu setempat |
| Bentuk data | 9 hitungan interval, total 434 kendaraan | Log kejadian; 77 permintaan agen pada kohor |
| Waktu layanan individu | Tidak tersedia di tabel publik | Tersedia bagi panggilan terlayani |
| Dasar pelayanan | SOP 45 detik, bukan rata-rata hasil observasi | Durasi layanan tercatat dalam log |
| Peran dalam tugas | Data lokal dan audit laju kedatangan | Contoh 30 kejadian dan pembahasan keterbatasan model |

### Sumber lokal

Hoerunisa, I., & Sukanta (2021). *Penerapan Model Antrian Multi Channel-Single Phase pada SPBU Sempu Jurong Cikarang Utara*. UNISTEK, 8(1), 11-17. DOI: https://doi.org/10.33592/unistek.v8i1.1202. PDF tersimpan dari penerbit: https://ejournal.unis.ac.id/index.php/UNISTEK/article/download/1202/921.

Tabel 1 ditranskripsi dari halaman PDF 4/halaman jurnal 14 dan diperiksa secara visual. Asal, tanggal, interval, serta nomor tabel dicatat dalam CSV. Hasil audit menemukan perbedaan normalisasi waktu pada Tabel 2: angka 138, 150, 146 sesuai jumlah tiga hari, sedangkan laju per jam dari Tabel 1 perlu membagi tiga jam pengamatan pada setiap periode.

### Sumber pembanding

Guedj, I., & Mandelbaum, A. (2000). *Anonymous Bank Call-Center Data*, dokumentasi 9 Februari 2000. Data November 1999 dan dokumentasi diambil melalui mirror publik yang mencantumkan asal Technion: https://github.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/tree/main/data. Server utama Technion tidak berhasil diakses saat pengambilan. URL aktual, waktu unduh, dan checksum dicatat dalam metadata; file tidak diklaim diunduh langsung dari Technion.

Rujukan ilmiah: Brown, L., Gans, N., Mandelbaum, A., Sakov, A., Shen, H., Zeltyn, S., & Zhao, L. (2005). *Statistical Analysis of a Telephone Call Center: A Queueing-Science Perspective*. JASA, 100(469), 36-50. DOI: 10.1198/016214504000001808. https://faculty.wharton.upenn.edu/wp-content/uploads/2012/04/Brown-etal-CCdata.pdf.

Dokumentasi membedakan tahap VRU, antrean agen, dan pelayanan. Log juga mencatat prioritas serta abandonment, sehingga bukan sistem FCFS tanpa pembatalan dengan satu/dua server yang otomatis cocok dengan model dasar tugas. Dokumentasi meminta atribusi dan pemberitahuan kepada pengelola ketika data dipakai. Atribusi dicatat; tidak ada pesan kepada pengelola yang dikirim oleh asisten. Tindak lanjut pemberitahuan perlu diperhatikan penulis saat menggunakan sumber pada laporan akhir.

## 1. Audit data lokal Cikarang

Transkripsi hitungan satu jam:

| Tanggal | 07:00-08:00 | 16:00-17:00 | 19:00-20:00 |
|---|---:|---:|---:|
| 10-12-2020 | 31 | 54 | 27 |
| 11-12-2020 | 63 | 38 | 58 |
| 12-12-2020 | 44 | 58 | 61 |

Jumlah seluruh kendaraan adalah 434 selama sembilan interval satu jam. Laju gabungan berbobot lama pengamatan:

`lambda = 434/9 = 48,222222 kendaraan/jam`.

Per periode, normalisasi yang dapat diperiksa ulang adalah:

- Pagi: `(31+63+44)/3 = 46 kendaraan/jam`.
- Sore: `(54+38+58)/3 = 50 kendaraan/jam`.
- Malam: `(27+58+61)/3 = 48,666667 kendaraan/jam`.

Angka Tabel 2 dipertahankan sebagai angka sumber pada kolom terpisah, tidak dipakai langsung sebagai laju per jam. Rasio angka sumber terhadap laju hasil normalisasi adalah 3. Ini temuan audit unit berdasarkan tabel yang dipublikasikan, bukan perubahan diam-diam pada naskah sumber.

Pelayanan 45 detik adalah standar SOP. Jika secara hipotetis diperlakukan sebagai **rata-rata** pelayanan eksponensial, `mu=3600/45=80 kendaraan/jam per server`. Hasil model gabungan:

| Model proyeksi | rho | Wq (menit) | Ws (menit) |
|---|---:|---:|---:|
| M/M/1 | 0,602778 | 1,138112 | 1,888112 |
| M/M/2 | 0,301389 | 0,074933 | 0,824933 |

Ini proyeksi **bersyarat pada SOP dan asumsi M/M/c**, bukan waktu tunggu yang diamati. Standar SOP tidak membuktikan bahwa rata-rata aktual 45 detik atau distribusinya eksponensial. Pencampuran tiga periode menjadi satu lambda juga menyederhanakan variasi menurut waktu. Untuk model per periode, gunakan masing-masing 46, 50, dan 48,666667/jam, bukan 48,222222 untuk semua jam.

Tabel publik lokal tidak menyediakan 30 timestamp individu. Catatan hitungan 434 kendaraan tidak dapat diubah menjadi 434 baris kedatangan buatan. Sumber ini bermanfaat sebagai konteks empiris agregat, dengan keterbatasan yang dinyatakan.

## 2. Audit log pembanding dan pemilihan kohor

Snapshot November berisi 41.019 baris log. Setelah definisi tahap agen diterapkan, 38.891 baris merupakan panggilan yang dilayani atau HANG setelah masuk antrean. PHANTOM diabaikan. Pemilihan kohor ditetapkan eksplisit: tanggal 9 November, jam 12:00-13:00, tipe PS. Ini kohor ilustrasi satu jam, bukan sampel representatif seluruh bulan atau seluruh layanan bank.

Hasil kohor:

- 77 kedatangan yang meminta layanan agen: 75 dilayani dan 2 meninggalkan antrean.
- Lambda dihitung dari **77/1 jam**, termasuk 2 yang meninggalkan antrean. Tidak dihitung hanya dari 30 contoh terpilih atau hanya yang terlayani.
- Durasi 75 panggilan terlayani sesuai dengan selisih timestamp mulai-selesai dalam toleransi satu detik.
- Rata-rata layanan terlayani: 2,651778 menit; estimasi `mu=60/2,651778=22,626330 panggilan/jam` per server hipotetis.
- Rata-rata waktu tunggu dari kolom sistem bagi panggilan terlayani: 0,34 menit (20,4 detik). Ini rata-rata bersyarat pada terlayani, bukan seluruh panggilan.
- Koefisien variasi layanan 0,838092. Angka ini saja tidak membuktikan kecocokan eksponensial.

Ada ketidaksinkronan pencatatan: pada sebagian panggilan AGENT, ser_start tercatat sebelum vru_exit. Nilai asli tidak diubah menjadi nol atau dikoreksi tanpa bukti. Rata-rata tunggu menggunakan kolom `q_time` sistem yang diberi label jelas; perbedaan dari selisih timestamp tetap tersedia pada data olahan.

Dari kohor, 43 baris memenuhi urutan ketat kedatangan <= mulai pelayanan <= selesai pelayanan. **30 baris kronologis pertama** dari kelompok ini disimpan sebagai contoh lampiran dengan tiga timestamp asli. Pemilihan tersebut bukan acak dan dapat memengaruhi distribusi waktu tunggu; 30 contoh tidak dipakai untuk mengestimasi lambda atau menyatakan kinerja seluruh kohor.

Titik kedatangan untuk antrean agen adalah keluar VRU, bukan awal panggilan masuk ke VRU. Waktu tunggu dari q_time dan dari selisih ser_start-vru_exit dapat berbeda beberapa detik karena pencatatan tahap berbeda. Kedua ukuran disimpan dan tidak dianggap sama secara paksa.

## 3. Mengapa M/M/1 dan M/M/2 tidak dipaksakan pada bank

Jika memakai lambda=77 dan mu=22,626330/jam pada skenario tanpa abandonment dan server identik:

| Jumlah server hipotetis | Rasio beban rho | Distribusi stasioner M/M/c |
|---|---:|---|
| 1 | 3,403115 | Tidak tersedia |
| 2 | 1,701557 | Tidak tersedia |

Kondisi `lambda<c*mu` tidak terpenuhi. Wq/Lq/P0 stasioner tidak diberikan angka. Model skenario itu memerlukan paling sedikit 4 server untuk **sekadar memenuhi syarat beban**, bukan bukti bahwa 4 server merupakan jumlah optimal atau cukup untuk operasi bank sebenarnya.

Bank nyata memakai beberapa petugas, melayani jenis panggilan lain dalam pool terkait, memiliki prioritas, dan mengalami abandonment. Jumlah petugas aktif pada kohor tidak ditetapkan sebagai satu/dua hanya demi mencocokkan tugas. Waktu tunggu empiris yang finite pada bank tidak membantah ketidakstabilan skenario M/M/1 atau M/M/2; sistem aktualnya berbeda.

## 4. Perbandingan yang dapat dipertanggungjawabkan

Sumber lokal menunjukkan cara menormalkan hitungan menjadi laju dan keterbatasan memakai SOP sebagai mu. Pembanding luar Cikarang menunjukkan bagaimana timestamp, duration, missing stage, abandonment, dan ketidaksinkronan harus diperiksa sebelum kalibrasi model.

Tidak dibuat peringkat kualitas layanan SPBU versus call center berdasarkan angka tunggu mentah. Satuan pelanggannya berbeda, pelayanan berbeda, staffing berbeda, dan satu angka adalah proyeksi sedangkan angka lain rata-rata tercatat. Kedua sumber juga tidak menjadi bukti bahwa gudang/pusat distribusi di Cikarang mempunyai parameter yang sama.

Analisis parameter tugas lambda=12 dan mu=15 tetap menjadi perbandingan M/M/1-M/M/2 terpisah. Hasil dua sumber sekunder ini memperkaya pembahasan penerapan dan validitas asumsi, bukan mengganti label parameter tugas atau diklaim sebagai observasi mandiri.

## 5. Berkas dan reproduksi

Sumber:

- `Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/`: PDF asli, metadata, bukti halaman tabel, dan transkripsi 9 interval.
- `Data/Referensi/Teori_Antrian/Anonymous_Bank/`: log sumber, dokumentasi, dan metadata URL aktual/checksum.

Data untuk lampiran berada di `Data/Olahan/Teori_Antrian/`:

- `contoh_30_kejadian_bank.csv`: tiga timestamp asli, dua definisi durasi, dan nomor baris sumber.
- `kohor_bank_1999_11_09_12_13_PS.csv`: seluruh 77 kedatangan kohor, termasuk yang meninggalkan antrean.
- `anonymous_bank_november_tanpa_identitas.csv`: data tahap agen bulan November tanpa ID pelanggan/nama petugas.

Jangan melampirkan log asli yang masih memuat kolom customer_id atau nama petugas; gunakan ekstrak tanpa identitas. File asli disimpan hanya untuk keterlacakan lokal. Nomor baris sumber mempertahankan kemampuan pemeriksaan ke data asal.

Untuk menjalankan ulang analisis utama setelah sumber tersedia:

```r
source("Kode/14_bandingkan_data_antrian.R")
```

Unduhan dapat diulang dengan skrip 10 dan 13. Skrip 11-12 adalah audit kandidat Nigeria yang tidak dipilih sebagai pembanding utama; lihat `catatan_kandidat_nigeria.md`. Seluruh hasil audit lokal/bank, parameter proyeksi, perbandingan sumber, dan grafik disimpan di folder hasil ini.

Kelengkapan yang sudah dicapai: sumber sekunder lokal, sumber kejadian pembanding, contoh 30 timestamp konsisten, transkripsi data, metadata, audit, serta analisis R. Keterbatasan yang tetap ada: tidak tersedia 30 timestamp **lokal Cikarang**, tidak dilakukan observasi mandiri, dan kecocokan asumsi M/M/c terhadap dua sistem nyata belum terbukti. Penerimaan data sekunder dan perbandingan lintas objek perlu dijelaskan sebagai penyesuaian tugas, sesuai arahan dosen yang disampaikan pengguna.
