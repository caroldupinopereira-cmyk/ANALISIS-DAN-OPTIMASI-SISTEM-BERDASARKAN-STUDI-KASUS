# Sumber parameter dan teori antrian

Parameter dasar lambda=12 kendaraan/jam dan mu=15 kendaraan/jam per server berasal dari instruksi tugas pada halaman 2 PDF di folder utama. Poisson untuk kedatangan dan eksponensial untuk waktu pelayanan merupakan asumsi yang diberikan. Parameter ini bukan hasil observasi fasilitas di Cikarang.

Skenario tambahan server memakai dua server identik. Skenario kenaikan kedatangan 20% dan 50% adalah rancangan hipotetis untuk menilai sensitivitas terhadap beban, bukan proyeksi atau pengamatan permintaan nyata.

Referensi teori: Cathy Wu, *Queuing models: Stochastic throughput*, MIT 1.041/1.200 Transportation: Foundations and Methods, Spring 2026. Materi membahas Kendall, distribusi stasioner, Little, M/M/1, dan M/M/c; lihat bagian M/M/1 serta M/M/2-M/M/c (halaman PDF 26 dan 28-31):

https://web.mit.edu/1.041/www/lectures/L8-queuing-models-2026sp.pdf

Satu antrean bersama, FCFS, populasi dan ruang antrean tak terbatas, independensi, parameter konstan, serta tanpa pembatalan antrean merupakan asumsi pemodelan tambahan yang harus dipahami dan ditinjau penulis tugas. Belum dilakukan uji kecocokan distribusi terhadap data empiris.

Data sekunder kemudian dilengkapi secara terpisah: SPBU Sempu Jurong (Cikarang, 2020, hitungan agregat) dan Anonymous Bank (Israel, 1999, log kejadian). Keduanya bukan sumber lambda=12/mu=15. Metadata masing-masing berada di subfolder sumber. Dasar pemilihan, audit, dan batas penggunaan dijelaskan di `Hasil/Teori_Antrian/Data_Sekunder/perbandingan_dan_kelayakan.md`.
