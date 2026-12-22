# Dijkstra A-H: panduan perhitungan manual dan verifikasi R

## Model dan hasil

Input adalah graf studi Cikarang: 8 simpul, 23 koridor berarah, dan bobot nonnegatif berupa panjang jalan. Tujuan adalah meminimalkan jumlah bobot dari A menuju H. Simpul antara tidak wajib dikunjungi semuanya. Analisis ini menggunakan jaringan sekunder Cikarang sesuai ruang lingkup yang dipilih pengguna.

Hasil: **A -> F -> H**, jarak **11,068709042 km** (sekitar **11,069 km**).

| Koridor | Jarak (km) |
|---|---:|
| A -> F | 6,184996401 |
| F -> H | 4,883712641 |
| Total | 11,068709042 |

Rute mengikuti dua lintasan koridor yang tersimpan pada jejak segmen, bukan garis lurus A-F-H. Jarak ini optimum pada graf studi hasil saringan konservatif. Tidak diklaim sebagai jarak minimum seluruh jalan Cikarang atau rekomendasi rute operasional yang aksesnya sudah diverifikasi.

Dokumen ini merupakan panduan untuk dipelajari dan dihitung ulang oleh penulis tugas, bukan bukti bahwa penulis telah mengerjakan perhitungan sendiri. Bantuan penyusunan kode dan penjelasan dicatat pada deklarasi AI laporan akhir.

## Aturan algoritma

Gunakan `d(v)` untuk jarak terbaik yang telah ditemukan dari A ke v, `p(v)` untuk pendahulunya, dan himpunan S untuk simpul permanen.

1. Tetapkan d(A)=0, jarak lainnya tak hingga, pendahulu kosong, S kosong.
2. Pilih simpul u di luar S dengan d(u) terkecil. Jika jaraknya tak hingga, tujuan tidak terjangkau.
3. Masukkan u ke S. Untuk setiap sisi u -> v dengan v belum permanen, hitung kandidat `d(u)+w(u,v)`.
4. Jika kandidat lebih kecil daripada d(v), perbarui d(v) dan p(v)=u. Bobot arah sebaliknya tidak digunakan kecuali sisi balik tersedia.
5. Ulangi sampai H menjadi permanen. H yang baru ditemukan belum menjadi alasan untuk berhenti.

Bobot disimpan dalam meter presisi penuh. Angka km di bawah dibulatkan hanya untuk penjelasan. Bila terjadi seri, skrip memilih simpul menurut urutan alfabet; pada hasil ini tidak ada seri yang menentukan rute.

## Langkah hitung yang dapat ditelusuri

### Awal

`d(A)=0`; `d(B)=...=d(H)=Inf`. Semua pendahulu kosong.

### Iterasi 1: pilih A

- A -> B: `0 + 4,250874 = 4,250874 km`. Perbarui d(B); p(B)=A.
- A -> F: `0 + 6,184996 = 6,184996 km`. Perbarui d(F); p(F)=A.

Pilih B berikutnya karena 4,250874 < 6,184996.

### Iterasi 2: pilih B

- B -> C: `4,250874 + 2,098614 ≈ 6,349488 km`. Perbarui d(C); p(C)=B.
- B -> F: kandidat `4,250874 + 3,004462 ≈ 7,255336 km`, lebih besar daripada d(F)=6,184996. Tidak diperbarui; p(F) tetap A.
- B -> A diabaikan karena A sudah permanen.

Pilih F sebelum C karena 6,184996 < 6,349488.

### Iterasi 3: pilih F

- F -> E: `6,184996 + 1,063358 ≈ 7,248354 km`. Perbarui d(E); p(E)=F.
- F -> G: `6,184996 + 4,298774 ≈ 10,483770 km`. Perbarui d(G); p(G)=F.
- F -> H: `6,184996 + 4,883713 ≈ 11,068709 km`. Perbarui d(H); p(H)=F.
- F -> A dan F -> B tidak diproses karena keduanya permanen.

H belum permanen. Algoritma tetap memproses C, E, D, dan G yang label jaraknya lebih kecil daripada H.

### Iterasi 4: pilih C

- C -> D: `6,349488 + 3,636936 ≈ 9,986424 km`. Perbarui d(D); p(D)=C.
- C -> B tidak diproses karena B permanen.

### Iterasi 5: pilih E

- E -> D: kandidat `7,248354 + 8,958686 ≈ 16,207040 km`, lebih besar daripada d(D)=9,986424. Tidak diperbarui.
- E -> B, E -> C, dan E -> F tidak diproses karena permanen.

### Iterasi 6: pilih D

- D -> G: kandidat `9,986424 + 3,680048 ≈ 13,666472 km`, lebih besar daripada d(G)=10,483770. Tidak diperbarui.
- D -> C tidak diproses karena permanen.

### Iterasi 7: pilih G

- G -> H: kandidat `10,483770 + 2,408650 ≈ 12,892420 km`, lebih besar daripada d(H)=11,068709. Tidak diperbarui; p(H) tetap F.
- G -> D dan G -> F tidak diproses karena permanen.

### Iterasi 8: pilih H

H memiliki label terkecil di antara simpul yang belum permanen. Tetapkan H permanen dan berhenti. Sisi keluar H tidak perlu diperiksa untuk tujuan A-H.

Urutan simpul permanen adalah **A, B, F, C, E, D, G, H**. Ini urutan pemeriksaan algoritma, bukan urutan perjalanan kendaraan.

## Menelusuri rute dari pendahulu

Pendahulu H adalah F dan pendahulu F adalah A. Telusuri mundur `H <- F <- A`, lalu balik urutannya menjadi `A -> F -> H`.

Dengan bobot penuh:

`6.184,99640142351 m + 4.883,71264064457 m = 11.068,70904206808 m`.

## Pemeriksaan silang

| Metode | Jarak (km) |
|---|---:|
| Dijkstra eksplisit dengan tabel iterasi | 11,068709042 |
| Dijkstra dari igraph | 11,068709042 |
| Bellman-Ford dari igraph sebagai pemeriksaan tambahan | 11,068709042 |

Skrip memeriksa selisih jarak kurang dari 0,000001 meter. Rute igraph juga A-F-H. Metode utama tugas tetap Dijkstra; Bellman-Ford hanya pemeriksaan tambahan, bukan penggantinya.

Jejak dua koridor digabungkan dan diperiksa: akhir setiap segmen sama dengan awal segmen berikutnya, jumlah panjang segmen sama dengan hasil Dijkstra, serta koridor benar-benar tersedia dalam Edges.

## Cara menjalankan dan membaca hasil

```r
source("Kode/07_dijkstra_cikarang.R")
```

Keluaran berada di `Hasil/Shortest_Path/`:

- `iterasi_dijkstra.csv` dan `tabel_iterasi_dijkstra.png`: label jarak setelah setiap simpul diproses. Nilai Inf berarti belum ditemukan lintasan hingga tahap tersebut, bukan bukti bahwa simpul tidak dapat dicapai.
- `status_pendahulu_dijkstra.csv`: pendahulu, jarak, dan status permanen setiap simpul pada setiap iterasi.
- `langkah_relaksasi_dijkstra.csv`: kandidat penjumlahan, jarak sebelumnya, keputusan pembaruan, dan jarak sesudahnya.
- `edges_rute_terpendek.csv`: dua koridor penyusun rute.
- `jejak_rute_terpendek.csv`: node, way, koordinat, dan panjang semua segmen perjalanan.
- `verifikasi_dijkstra.csv`: hasil pemeriksaan silang.
- `peta_rute_terpendek.png`: rute pada geometri jalan OSM.
- `hasil_dijkstra.rds`: objek hasil untuk tahap perbandingan berikutnya.

Perbandingan rute alternatif dan what-if belum diselesaikan pada tahap ini. Tahap berikutnya harus memakai asumsi jaringan yang sama dan menjelaskan perubahan yang diterapkan. Kapasitas distribusi serta waktu tempuh tidak dapat disimpulkan dari jarak ini saja.
