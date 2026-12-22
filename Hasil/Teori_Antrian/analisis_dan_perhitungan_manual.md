# Teori Antrian: M/M/1, M/M/2, dan sensitivitas kedatangan

## Ruang lingkup dan sumber

Analisis tahap ini memakai parameter dasar tugas: lambda=12 kendaraan/jam, mu=15 kendaraan/jam untuk setiap server, dan awalnya satu server. Parameter berasal dari instruksi PDF halaman 2, bukan pengamatan fasilitas Cikarang. Penghapusan analisis Shortest Path contoh dosen tidak mengubah parameter antrean yang telah disepakati.

Model M/M/c dan hubungan Little merujuk materi Cathy Wu, *Queuing models: Stochastic throughput*, MIT 1.041/1.200, Spring 2026: https://web.mit.edu/1.041/www/lectures/L8-queuing-models-2026sp.pdf. Landasan ini digunakan untuk model teoretis; perhitungan angka di bawah dihasilkan dari input tugas.

Pengumpulan data sekunder empiris beserta bukti sumber masih perlu dilengkapi. Belum tersedia 30 catatan kejadian kedatangan dan mulai/selesai pelayanan. Tidak ada data observasi sintetis yang diperlakukan sebagai kejadian nyata.

## Karakteristik, model, dan asumsi

- Pelanggan sistem: kendaraan yang membutuhkan pemeriksaan/penerimaan barang.
- Kedatangan mengikuti proses Poisson homogen dengan lambda konstan; waktu antarkedatangan eksponensial dengan rata-rata 1/lambda=5 menit.
- Waktu pelayanan eksponensial dengan rata-rata 1/mu=4 menit per kendaraan. Untuk M/M/2, masing-masing server tetap melayani 15 kendaraan/jam.
- Satu tahap pelayanan; M/M/1 memiliki satu saluran, M/M/2 memiliki dua server identik paralel dengan satu antrean bersama.
- FCFS, sumber pelanggan dan ruang antrean tidak terbatas, semua kendaraan tetap mengantre hingga dilayani; kedatangan serta waktu pelayanan saling independen.
- Model dianalisis pada keadaan stasioner. Tidak ada prioritas, perubahan shift, server rusak, atau variasi parameter menurut waktu dalam skenario dasar.

Poisson dan eksponensial diberikan oleh soal. Asumsi tambahan merupakan penyederhanaan model yang perlu ditinjau penulis saat memperoleh data empiris. Notasi lengkap: M/M/c/Inf/Inf/FCFS. Dua server pada satu antrean bersama tidak sama dengan dua antrean M/M/1 yang terpisah.

## Rumus

Gunakan c untuk jumlah server dan a=lambda/mu untuk beban yang ditawarkan. Intensitas beban `rho=lambda/(c*mu)`. Distribusi stasioner ada jika **lambda<c*mu**, yaitu rho<1.

### M/M/1

`rho=lambda/mu`; `P0=1-rho`.

`Lq=rho^2/(1-rho)`; `Ls=rho/(1-rho)`.

`Wq=Lq/lambda`; `Ws=Ls/lambda=Wq+1/mu`.

### M/M/c, dipakai untuk c=2

`P0 = 1 / [sum_(n=0)^(c-1) a^n/n! + a^c/(c!*(1-rho))]`.

`P(tunggu) = [a^c/(c!*(1-rho))]*P0` (Erlang C).

`Lq=P(tunggu)*rho/(1-rho)`; `Ls=Lq+a`.

`Wq=Lq/lambda`; `Ws=Wq+1/mu`.

Wq/Ws dari rumus bersatuan jam karena lambda/mu bersatuan per jam. Kalikan 60 untuk menit. Lq/Ls adalah nilai harapan kendaraan sehingga dapat berupa pecahan.

## Perhitungan manual lengkap: M/M/1

1. Stabilitas: 12<15, sehingga stasioner.
2. `rho=12/15=0,8` atau **80%**.
3. `P0=1-0,8=0,2` atau **20%**.
4. `Lq=0,8^2/(1-0,8)=0,64/0,2=3,2 kendaraan`.
5. `Ls=0,8/(1-0,8)=4 kendaraan`.
6. `Wq=3,2/12=0,266666667 jam=16 menit`.
7. `Ws=4/12=0,333333333 jam=20 menit`.

Pemeriksaan: Ws-Wq=4 menit, sama dengan rata-rata waktu pelayanan. Little: lambda*Wq=12*(16/60)=3,2 dan lambda*Ws=12*(20/60)=4.

## Perhitungan manual lengkap: M/M/2

1. Kapasitas gabungan 2*15=30 kendaraan/jam, dan 12<30 sehingga stasioner.
2. `a=12/15=0,8`; `rho=12/(2*15)=0,4` atau **40% per server**.
3. Jumlah bagian pertama penyebut P0: `a^0/0!+a^1/1!=1+0,8=1,8`.
4. Bagian ekor: `a^2/[2!*(1-rho)]=0,64/(2*0,6)=0,533333333`.
5. `P0=1/(1,8+0,533333333)=0,428571429`, sekitar **42,86%**.
6. `P(tunggu)=0,533333333*0,428571429=0,228571429`, sekitar **22,86%**.
7. `Lq=0,228571429*0,4/0,6=0,152380952 kendaraan`.
8. `Ls=0,152380952+0,8=0,952380952 kendaraan`.
9. `Wq=0,152380952/12=0,012698413 jam=0,761904762 menit`, sekitar **45,71 detik**.
10. `Ws=0,012698413+1/15=0,079365079 jam=4,761904762 menit`.

P0 adalah peluang tidak ada kendaraan sama sekali dalam sistem (kedua server kosong), berbeda dari peluang satu server tertentu menganggur. Pada M/M/2 P0 tidak dihitung sebagai 1-rho. Rata-rata server sibuk tetap a=0,8; kapasitas tambahan menurunkan utilisasi per server dan waktu tunggu, sedangkan rata-rata durasi pelayanan tetap 4 menit.

## Perbandingan dan efektivitas

| Indikator | M/M/1 | M/M/2 |
|---|---:|---:|
| Utilisasi per server | 80% | 40% |
| P0 sistem kosong | 20% | 42,8571% |
| Lq (kendaraan) | 3,2 | 0,152381 |
| Ls (kendaraan) | 4 | 0,952381 |
| Wq (menit) | 16 | 0,761905 |
| Ws (menit) | 20 | 4,761905 |
| P(tunggu), indikator tambahan | 80% | 22,8571% |

Penurunan waktu tunggu: `(16-0,761904762)/16*100%=95,238095%`. Penurunan waktu total sistem: `(20-4,761904762)/20*100%=76,190476%`.

Satu server memenuhi kestabilan, tetapi rata-rata tunggunya empat kali durasi pelayanan. Efektivitas terhadap target perusahaan belum dapat diputuskan karena target waktu tunggu belum diberikan. Dua server meningkatkan kinerja layanan secara kuat, dengan utilisasi rata-rata masing-masing lebih rendah.

## What-if: kenaikan kedatangan

Skenario hipotetis dipilih untuk menguji kedekatan beban terhadap kapasitas. Mu tetap 15 kendaraan/jam per server. Kenaikan 20% adalah uji mendekati kapasitas satu server; kenaikan 50% menguji permintaan di atas kapasitas satu server. Keduanya bukan perkiraan permintaan aktual.

| Kedatangan | Model | rho | Status | Wq (menit) | Ws (menit) |
|---|---|---:|---|---:|---:|
| 12/jam, dasar | M/M/1 | 0,80 | Stabil | 16 | 20 |
| 12/jam, dasar | M/M/2 | 0,40 | Stabil | 0,761905 | 4,761905 |
| 14,4/jam, naik 20% | M/M/1 | 0,96 | Stabil | 96 | 100 |
| 14,4/jam, naik 20% | M/M/2 | 0,48 | Stabil | 1,197505 | 5,197505 |
| 18/jam, naik 50% | M/M/1 | 1,20 | Tidak stabil | Tidak tersedia | Tidak tersedia |
| 18/jam, naik 50% | M/M/2 | 0,60 | Stabil | 2,25 | 6,25 |

Contoh manual lambda=14,4 untuk satu server: `rho=14,4/15=0,96`; `Lq=0,96^2/(1-0,96)=23,04`; `Wq=23,04/14,4=1,6 jam=96 menit`; `Ws=96+4=100 menit`.

Contoh lambda=18 untuk dua server: `a=1,2`; `rho=0,6`; `P0=[1+1,2+1,2^2/(2*0,4)]^-1=0,25`; `P(tunggu)=1,8*0,25=0,45`; `Lq=0,45*0,6/0,4=0,675`; `Wq=0,675/18*60=2,25 menit`; `Ws=6,25 menit`.

Saat lambda=18 untuk satu server, rho=1,2 adalah rasio beban terhadap kapasitas, bukan utilisasi fisik 120%. Tidak ada distribusi stasioner yang dapat dinormalisasi; P0/Lq/Ls/Wq/Ws tidak diberi angka stasioner. Ini bukan pernyataan bahwa setiap kendaraan menunggu selamanya dalam observasi berdurasi terbatas. Pada lambda=c*mu pun syarat kestabilan gagal.

## Rekomendasi dan batas keputusan

Untuk peningkatan layanan, dua server identik dengan satu antrean bersama layak menjadi opsi yang direkomendasikan berdasarkan waktu tunggu dan ketahanan terhadap kenaikan kedatangan pada skenario ini. Satu server beroperasi stabil pada dasar, tetapi sangat sensitif saat lambda mendekati 15/jam.

Jumlah server paling ekonomis belum ditentukan: biaya server, biaya menunggu, jam operasi, dan target layanan belum tersedia. Rekomendasi dua server dari sisi layanan perlu diuji terhadap biaya dan data empiris sebelum dijadikan keputusan operasional. Hasil belum membuktikan bahwa fasilitas nyata di Cikarang mempunyai parameter atau distribusi yang sama.

## Verifikasi R dan reproduksi

Jalankan dari root proyek:

```r
source("Kode/09_teori_antrian.R")
```

Fungsi umum berada di `Kode/lib/antrian_mmc.R`. Input dapat ditinjau pada `Data/Referensi/Teori_Antrian/parameter_skenario.csv`.

Verifikasi independen menghitung probabilitas stasioner dari keseimbangan birth-death: mulai q0=1, lalu `qn=q(n-1)*lambda/[min(n,c)*mu]`, normalisasi menjadi pn, dan jumlahkan harapan jumlah kendaraan dari pn. Hasil untuk semua skenario stabil cocok dengan rumus hingga toleransi absolut 1e-10. Probabilitas dinormalisasi, hukum Little diperiksa, dan rata-rata server sibuk diperiksa terhadap lambda/mu. Verifikasi ini numerik-matematis, bukan validasi terhadap kejadian empiris.

File keluaran meliputi tabel dasar, seluruh indikator skenario, persentase perubahan, verifikasi birth-death, gambar tabel, grafik sensitivitas, tabel kurva, dan objek RDS. Grafik sensitivitas menampilkan Wq pada daerah stabil; sumbu vertikal dibatasi 120 menit sehingga nilai yang lebih tinggi tidak ditampilkan penuh.

Panduan dan kode ini dibantu AI. Penulis perlu menghitung ulang contoh manual, menjelaskan asumsi dan satuannya, serta mencantumkan bantuan pada deklarasi AI. Tahap berikutnya adalah melengkapi sumber data sekunder empiris beserta batas kecocokannya sebelum menyatakan analisis antrean nyata selesai.
