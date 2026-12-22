"""Bangun PDF dan naskah Markdown dari blok isi yang sama.
Jalankan dengan Python bundled runtime dari folder utama proyek.
Angka inti dibaca dari hasil R; berkas sumber penelitian tidak diubah.
"""
from pathlib import Path
import csv, json, math, re, html, textwrap
from reportlab.pdfgen import canvas
from reportlab.platypus import (BaseDocTemplate, PageTemplate, Frame, Paragraph,
    Spacer, PageBreak, Table, TableStyle, Image, KeepTogether, Preformatted)
from reportlab.platypus.tableofcontents import TableOfContents
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY, TA_LEFT, TA_RIGHT
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from PIL import Image as PILImage

ROOT = Path.cwd()
assert (ROOT/'Operasi_Riset.Rproj').exists(), 'Jalankan dari folder utama proyek.'
OUT = ROOT/'Laporan'; OUT.mkdir(exist_ok=True)
ID = json.loads((OUT/'identitas.json').read_text(encoding='utf-8'))
LINKS=json.loads((OUT/'tautan_github.json').read_text(encoding='utf-8'))
REPO=LINKS['repositori']
def read(path):
    with (ROOT/path).open(encoding='utf-8-sig', newline='') as f: return list(csv.DictReader(f))
def f(value, n=3):
    if value in ('',None): return 'Tidak tersedia'
    x=float(value)
    if math.isinf(x): return '∞'
    return f'{x:.{n}f}'.replace('.', ',')

queue=read('Hasil/Teori_Antrian/perbandingan_dasar.csv')
qsc=read('Hasil/Teori_Antrian/hasil_semua_skenario.csv')
qverify=read('Hasil/Teori_Antrian/verifikasi_birth_death.csv')
nodes=read('Data/Olahan/Cikarang/Nodes_8_titik.csv')
spiter=read('Hasil/Shortest_Path/iterasi_dijkstra.csv')
spedges=read('Data/Olahan/Cikarang/Edges_koridor.csv')
spverify=read('Hasil/Shortest_Path/verifikasi_dijkstra.csv')
spalt=read('Hasil/Shortest_Path/Alternatif_WhatIf/lima_rute_terpendek.csv')
spwhat=read('Hasil/Shortest_Path/Alternatif_WhatIf/ringkasan_whatif.csv')
flow=read('Hasil/Maximum_Flow/aliran_dan_residual.csv')
flowiter=read('Hasil/Maximum_Flow/iterasi_edmonds_karp.csv')
flowwhat=read('Hasil/Maximum_Flow/ringkasan_whatif.csv')
assum=read('Data/Olahan/Maximum_Flow/kapasitas_usulan.csv')
local=read('Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv')
bank=read('Hasil/Teori_Antrian/Data_Sekunder/ringkasan_kohor_bank.csv')[0]
example=read('Data/Olahan/Teori_Antrian/contoh_30_kejadian_bank.csv')
meta=json.loads((ROOT/'Data/Referensi/Cikarang/02_jaringan_jalan_metadata.json').read_text())
assert len(nodes)==8 and len(spedges)==23 and len(example)==30
assert all(abs(float(v['jarak_m'])-11068.7090420681)<1e-6 for v in spverify)
assert max(float(v['selisih_absolut']) for v in qverify)<1e-10
assert float(queue[0]['Wq_menit'])==16 and abs(float(queue[1]['Wq_menit'])-16/21)<1e-10
assert sum(float(x['aliran_unit_per_hari']) for x in flow if x['dari']=='S')==18
assert [int(x['maximum_flow_unit_per_hari']) for x in flowwhat]==[18,18,20,23]

B=[]
def p(text): B.append(('p',text))
def h(text,level=2): B.append(('h',text,level))
def chapter(roman,title): B.append(('chapter',f'BAB {roman}',title))
def table(title,headers,rows,widths=None,size=9.5): B.append(('table',title,headers,rows,widths,size))
def fig(path,title,maxheight=145): B.append(('fig',path,title,maxheight))
def eq(name,description): B.append(('eq',name,description))
def code(text): B.append(('code',text))
def newpage(): B.append(('page',))

h('RINGKASAN',1)
p('[Repositori GitHub proyek]('+REPO+') — dataset dan seluruh skrip R dapat dibuka melalui Lampiran H.')
p('Laporan individu ini menganalisis pelayanan, rute, dan kapasitas distribusi melalui tiga model yang saling melengkapi, tetapi dihitung secara terpisah. Parameter antrean berasal dari tugas; konteks rute menggunakan data jalan sekitar Jababeka, Cikarang; kapasitas aliran menggunakan skenario armada yang dinyatakan sebagai asumsi perencanaan.')
p('Pada kedatangan 12 kendaraan/jam dan pelayanan 15 kendaraan/jam per server, penambahan server dari satu menjadi dua menurunkan rata-rata waktu tunggu dari 16 menjadi 0,761905 menit, atau 95,24%. Dijkstra pada delapan titik dan 23 koridor berarah menghasilkan rute A-F-H sepanjang 11,068709 km, lebih pendek 1,070340 km daripada pembanding A-B-F-H. Edmonds-Karp menghasilkan 18 unit muatan standar/hari, sama dengan minimum cut S-A dan S-B.')
p('Data sekunder antrean meliputi sembilan interval SPBU Cikarang dan log kejadian call center bank di Israel. Kedua sumber dipakai untuk membahas audit satuan, kelengkapan timestamp, serta batas penerapan asumsi. Data bank tidak dipaksakan menjadi sistem satu atau dua server. Kapasitas armada dan parameter tugas tidak diklaim sebagai pengamatan aktual Cikarang.')
p('Dokumen berstatus draf untuk tinjauan penulis. Identitas telah diisi; perhitungan, pembatasan model, dan sumber dapat ditelusuri. Deklarasi AI menjelaskan bantuan yang benar-benar digunakan, sedangkan pernyataan verifikasi pribadi dan tanda tangan tetap perlu diisi setelah penulis meninjau isi laporan.')
newpage(); B.append(('toc',))

chapter('I','PENDAHULUAN DAN IDENTIFIKASI MASALAH')
h('1.1 Latar belakang')
p('Operasional distribusi dipengaruhi oleh kapasitas pelayanan di titik penerimaan, pilihan rute pengiriman, dan kemampuan jaringan mengalirkan muatan. Rata-rata kapasitas pelayanan yang lebih besar daripada kedatangan belum menjamin waktu tunggu pendek karena variasi acak tetap menimbulkan antrean. Demikian pula, rute terpendek belum tentu mempunyai kapasitas angkut terbesar.')
p('Cikarang dipilih sebagai konteks jaringan distribusi kawasan industri. Data spasial diambil dari OpenStreetMap melalui Overpass API. Pemilihan ini menyediakan jaringan jalan nyata untuk analisis jarak, tetapi tidak menyediakan catatan armada, muatan, ataupun kapasitas setiap perusahaan. Oleh sebab itu, laporan membatasi setiap kesimpulan menurut jenis data yang mendasarinya.')
h('1.2 Rumusan masalah dan tujuan')
p('Pertama, bagaimana perbedaan kinerja M/M/1 dan M/M/2 pada parameter yang diberikan, serta sensitivitasnya ketika kedatangan meningkat? Kedua, rute mana yang meminimalkan jarak dari A ke H pada jaringan studi Cikarang? Ketiga, berapa aliran maksimum skenario armada dari S ke T, di mana hambatannya, dan penambahan kapasitas mana yang meningkatkan hasil?')
p('Tujuan analisis adalah membentuk model yang jelas, memperlihatkan contoh perhitungan manual lengkap, memeriksa hasil dengan R, dan menghasilkan rekomendasi bersyarat pada data serta asumsi yang tersedia.')
h('1.3 Ruang lingkup dan penyesuaian pengerjaan')
p('Pengerjaan disusun secara individu. Berdasarkan arahan pengerjaan yang disampaikan penulis, data sekunder diperbolehkan. Bagian Shortest Path menggunakan studi Cikarang tanpa menambahkan penyelesaian jaringan contoh dosen. Parameter antrean 12 dan 15 per jam tetap dipertahankan sebagai skenario dasar yang telah disepakati. Maximum Flow memakai rancangan armada abstrak, bukan kapasitas jalan terukur.')
table('Tabel 1.1 Jenis bukti dan batas kesimpulan', ['Komponen','Dasar input','Batas penggunaan'],[
 ['Antrean dasar','λ=12/jam; μ=15/jam/server; satu dan dua server','Hasil teoretis parameter tugas'],
 ['Antrean lokal','434 kendaraan dalam 9 interval satu jam, tahun 2020','Laju empiris agregat; tanpa timestamp individu lokal'],
 ['Pembanding antrean','Log bank tahun 1999; kohor 77 kedatangan','Contoh 30 timestamp; sistem aktual beberapa petugas'],
 ['Shortest Path','Geometri jalan OSM; 8 titik; 23 koridor','Optimum jaringan studi dengan saringan akses konservatif'],
 ['Maximum Flow','Asumsi kendaraan khusus, siklus, jam, dan muatan','Throughput skenario; bukan kapasitas perusahaan aktual']
], [30,60,65])
h('1.4 Metode kerja dan perangkat komputasi')
p('Urutan kerja meliputi pemeriksaan sumber, pencatatan metadata, penyusunan input, perhitungan manual yang dapat ditelusuri, verifikasi numerik, analisis perubahan, dan interpretasi. R versi 4.5.2 digunakan untuk perhitungan. Paket igraph 2.2.1 digunakan sebagai pemeriksaan silang graf, jsonlite 2.0.0 untuk JSON, dan readxl 1.5.0 untuk audit kandidat workbook. R dan igraph dirujuk pada daftar pustaka.')
p('Nilai presisi penuh digunakan dalam perhitungan; pembulatan dilakukan hanya pada tabel dan uraian. Dokumen sumber serta hasil mentah tidak diganti untuk menyamakan hasil dengan dugaan. Identitas pelanggan dan nama petugas dikeluarkan dari data olahan yang ditujukan untuk lampiran.')
h('1.5 Keterbatasan utama')
p('Tidak dilakukan pengamatan lapangan mandiri. Data lokal antrean belum menyediakan 30 kejadian individu; contoh 30 kejadian berasal dari pembanding luar Cikarang. Pintu masuk fasilitas, izin akses jalan, dan kondisi terkini belum diverifikasi. Sebagian pembatasan jalan ditangani melalui pengecualian konservatif, sehingga hasil rute dapat mengandung putaran yang tidak diperlukan pada jaringan lengkap. Kapasitas Maximum Flow sepenuhnya berasal dari asumsi perencanaan yang perlu ditinjau penulis.')

chapter('II','LANDASAN TEORI DAN MODEL MATEMATIKA')
h('2.1 Teori antrean dan notasi')
p('Model M/M/c menggunakan proses kedatangan Poisson, waktu pelayanan eksponensial, dan c server identik. Analisis di sini menambahkan satu antrean bersama, FCFS, populasi dan ruang antrean tak terbatas, serta tidak ada pembatalan antrean. Kondisi stasioner memerlukan λ<cμ. Penggunaan μ selalu merujuk satu server (Wu, 2026).')
table('Tabel 2.1 Parameter dan ukuran kinerja', ['Simbol','Makna','Satuan'],[
 ['λ','Rata-rata kedatangan','Kendaraan/jam'],['μ','Rata-rata kapasitas pelayanan satu server','Kendaraan/jam/server'],
 ['c','Jumlah server identik','Server'],['ρ','Rasio kedatangan terhadap kapasitas cμ','Tanpa satuan'],
 ['P₀','Probabilitas sistem kosong','Probabilitas'],['Lq; Ls','Jumlah rata-rata dalam antrean; dalam sistem','Kendaraan'],
 ['Wq; Ws','Waktu rata-rata menunggu; total dalam sistem','Jam, dikonversi menjadi menit']
],[20,85,50])
eq('mm1','(2.1) Rumus M/M/1 untuk ρ<1.')
eq('little','(2.2) Hubungan Little dan waktu pelayanan rata-rata.')
eq('mmc','(2.3) Beban dan peluang harus menunggu pada M/M/c.')
eq('mmc0','(2.4) Probabilitas sistem kosong untuk M/M/c.')
eq('mmcq','(2.5) Ukuran antrean dan waktu tunggu M/M/c.')
p('Dalam M/M/2, P₀ menyatakan kedua server kosong dan tidak sama dengan peluang satu server menganggur. Dua server dalam satu antrean bersama juga berbeda dari dua sistem M/M/1 dengan antrean terpisah. Jika ρ≥1, indikator stasioner tidak diberikan angka; rasio beban di atas satu bukan utilisasi fisik di atas 100%.')
h('2.2 Graf berbobot dan Dijkstra')
p('Jaringan rute ditulis sebagai graf G=(V,E). Simpul menunjukkan titik jalan dan sisi berarah menunjukkan koridor yang tersedia. Bobot adalah panjang jalan. Dijkstra memberi label jarak sementara, memilih simpul belum permanen dengan label minimum, lalu merelaksasi sisi keluar. Bobot nonnegatif merupakan syarat algoritma.')
eq('dijkstra','(2.6) Pembaruan label jarak; pendahulu diganti jika kandidat lebih kecil.')
p('Tujuannya adalah meminimalkan jumlah bobot sepanjang lintasan asal-tujuan. Tidak ada kewajiban mengunjungi semua simpul transit. Urutan simpul yang diproses algoritma berbeda dari urutan simpul dalam rute akhirnya.')
h('2.3 Maximum Flow dan Edmonds-Karp')
p('Maximum Flow memaksimalkan volume dari source ke sink. Pada setiap sisi, aliran dibatasi kapasitas; pada simpul transit, aliran masuk sama dengan aliran keluar. Edmonds-Karp menggunakan BFS untuk memilih jalur augmentasi dengan jumlah sisi minimum pada graf residual (Leiserson dkk., 2015).')
eq('flow','(2.7) Tujuan aliran maksimum dan kendala kapasitas.')
eq('residual','(2.8) Residual maju, residual balik, dan tambahan aliran sepanjang jalur.')
p('Arc balik memungkinkan revisi alokasi sebelumnya dan tidak menunjukkan pengiriman kendaraan secara fisik ke belakang. Ketika tidak ada jalur augmentasi tersisa, aliran maksimum sama dengan kapasitas minimum cut. Sisi jenuh tidak otomatis menjadi hambatan global; potongan minimum dan uji perubahan membantu menentukan prioritas peningkatan.')
h('2.4 Kapasitas armada dan kapasitas jalan')
p('Kapasitas armada dalam unit muatan/hari diturunkan dari jumlah kendaraan, jumlah perjalanan, dan muatan. Kapasitas jalan dalam SMP/jam adalah kemampuan arus lalu lintas menurut pedoman teknis dan faktor penyesuaian. Konversi keduanya memerlukan komposisi kendaraan, ekivalensi, kapasitas yang dapat dialokasikan, jam operasi, dan muatan. Laporan ini memakai armada untuk hitungan utama dan PKJI sebagai pembahasan pendukung (Direktorat Jenderal Bina Marga, 2023).')

chapter('III','ANALISIS TEORI ANTREAN')
h('3.1 Identifikasi sistem dan parameter dasar')
p('Satu kendaraan memerlukan satu tahap pemeriksaan/penerimaan. Kedatangan rata-rata 12 kendaraan/jam setara dengan waktu antarkedatangan rata-rata 5 menit. Pelayanan 15 kendaraan/jam/server setara dengan rata-rata 4 menit per kendaraan. M/M/1 dan M/M/2 dibandingkan dengan λ dan μ yang sama; perubahan hanya pada jumlah server.')
h('3.2 Perhitungan manual M/M/1')
p('Kestabilan terpenuhi karena 12<15. Utilisasi ρ=12/15=0,8. Probabilitas kosong P₀=1−0,8=0,2. Rata-rata jumlah dalam antrean Lq=0,8²/(1−0,8)=3,2 kendaraan. Rata-rata jumlah dalam sistem Ls=0,8/(1−0,8)=4 kendaraan.')
p('Wq=Lq/λ=3,2/12=0,266666667 jam=16 menit. Ws=Ls/λ=4/12=0,333333333 jam=20 menit. Selisih Ws−Wq adalah 4 menit, sesuai rata-rata durasi pelayanan. Pemeriksaan Little memberi 12×(16/60)=3,2 dan 12×(20/60)=4.')
h('3.3 Perhitungan manual M/M/2')
p('Kapasitas gabungan 2×15=30 kendaraan/jam, sehingga 12<30. Beban a=12/15=0,8 dan ρ=12/30=0,4. Bagian jumlah hingga c−1 pada penyebut P₀ adalah 1+0,8=1,8. Bagian ekornya 0,8²/[2!×(1−0,4)]=0,533333333.')
p('P₀=1/(1,8+0,533333333)=0,428571429. P(tunggu)=0,533333333×0,428571429=0,228571429. Lq=0,228571429×0,4/0,6=0,152380952 kendaraan dan Ls=Lq+0,8=0,952380952 kendaraan.')
p('Wq=0,152380952/12=0,012698413 jam=0,761904762 menit, sekitar 45,71 detik. Ws=Wq+1/15=0,079365079 jam=4,761904762 menit. Tambahan server memperpendek waktu menunggu; rata-rata durasi pelayanannya tetap 4 menit.')
qrows=[]
for label,key,unit in [('ρ','rho','%'),('P₀','P0','%'),('Lq','Lq','kendaraan'),('Ls','Ls','kendaraan'),('Wq','Wq_menit','menit'),('Ws','Ws_menit','menit'),('P(tunggu)','P_tunggu','%')]:
    vals=[f(float(r[key])*100,2) if unit=='%' else f(r[key],6) for r in queue]
    qrows.append([label,unit,*vals])
table('Tabel 3.1 Perbandingan kinerja kondisi dasar',['Indikator','Satuan','M/M/1','M/M/2'],qrows,[30,35,45,45])
h('3.4 Interpretasi dan rekomendasi server')
p('Penurunan Wq adalah (16−0,761904762)/16×100%=95,238095%. Penurunan Ws adalah 76,190476%. Satu server stabil, tetapi waktu menunggu rata-ratanya empat kali durasi pelayanan. Dua server menjadi opsi peningkatan layanan yang kuat pada parameter ini. Jumlah paling ekonomis belum dapat ditentukan tanpa biaya server, biaya menunggu, dan target layanan.')
p('Kedatangan pada kedua model tetap 12/jam. Kapasitas potensial bertambah, tetapi throughput rata-rata sistem stabil dengan kedatangan tetap tidak otomatis menjadi 30 kendaraan/jam. Angka 40% pada M/M/2 adalah utilisasi rata-rata per server, bukan proporsi waktu ketika kedua server bersamaan sibuk.')
h('3.5 What-if kenaikan kedatangan')
table('Tabel 3.2 Sensitivitas kedatangan dengan μ tetap 15/jam/server', ['λ per jam','Model','ρ','Status','Wq (menit)','Ws (menit)'],[
 [f(r['lambda_per_jam'],1),r['model'],f(r['rho'],2),'Stabil' if r['stabil']=='TRUE' else 'Tidak stabil',f(r['Wq_menit'],4),f(r['Ws_menit'],4)] for r in qsc
],[20,23,18,32,31,31],9)
p('Kenaikan 20% menjadi 14,4/jam mendekati kapasitas satu server. Secara manual, ρ=0,96, Lq=0,96²/0,04=23,04, dan Wq=23,04/14,4=1,6 jam=96 menit. Dua server pada kedatangan yang sama memberi Wq sekitar 1,197505 menit.')
p('Pada λ=18/jam, satu server tidak memiliki keadaan stasioner. Dua server tetap stabil: a=1,2; ρ=0,6; P₀=[1+1,2+1,44/(2×0,4)]⁻¹=0,25; P(tunggu)=0,45; Lq=0,675; Wq=0,675/18×60=2,25 menit; Ws=6,25 menit. Kedua kenaikan adalah skenario hipotetis, bukan proyeksi permintaan.')
fig('Hasil/Teori_Antrian/sensitivitas_waktu_tunggu.png','Gambar 3.1 Sensitivitas waktu tunggu. Kurva hanya berlaku pada λ<cμ; tampilan dibatasi 120 menit.',115)
h('3.6 Data sekunder lokal: SPBU Sempu Jurong')
p('Hoerunisa dan Sukanta (2021, Tabel 1, hlm. 14) melaporkan hitungan kedatangan pada tiga interval satu jam selama 10–12 Desember 2020. Transkripsi sembilan interval memberi total 434 kendaraan. Data ini merupakan pengamatan penelitian terdahulu, bukan observasi penulis; pelayanan yang dipakai sumber sebagai acuan adalah SOP 45 detik.')
table('Tabel 3.3 Hitungan dan normalisasi periode lokal',['Periode','Total tiga hari','Jam pengamatan','Laju (kendaraan/jam)'],[
 ['07:00–08:00','138','3','46,000000'],['16:00–17:00','150','3','50,000000'],['19:00–20:00','146','3','48,666667'],['Gabungan','434','9','48,222222']
],[38,35,35,47])
p('Laju gabungan adalah 434/9=48,222222 kendaraan/jam. Angka 138, 150, dan 146 pada tabel laju sumber sesuai dengan jumlah tiga hari; normalisasi per jam memerlukan pembagian tiga jam pengamatan untuk setiap periode. Angka sumber dipertahankan pada audit, sedangkan laju hasil normalisasi dipakai untuk proyeksi. Perbedaan ini dinyatakan secara terbuka.')
p('Jika SOP 45 detik secara bersyarat diperlakukan sebagai rata-rata pelayanan, μ=3.600/45=80/jam/server. M/M/1 memberi Wq=1,138112 menit dan M/M/2 memberi Wq=0,074933 menit. Keduanya adalah proyeksi model; SOP tidak membuktikan rata-rata aktual ataupun distribusi eksponensial. Tabel publik tidak menyediakan 30 timestamp individu lokal.')
h('3.7 Pembanding luar Cikarang: log Anonymous Bank')
p('Log bank tahun 1999 digunakan melalui mirror publik yang merujuk dokumentasi Guedj dan Mandelbaum (2000), dengan konteks ilmiah Brown dkk. (2005). Kohor ilustrasi ditetapkan pada 9 November 1999, 12:00–13:00, tipe PS. Tahap antrean agen dimulai setelah VRU; panggilan PHANTOM dan yang keluar di VRU tidak masuk kohor agen. Server utama tidak berhasil diakses saat unduh, sehingga URL mirror aktual dicatat.')
table('Tabel 3.4 Ringkasan kohor pembanding',['Ukuran','Hasil'],[
 ['Kedatangan yang meminta agen','77 panggilan'],['Dilayani; meninggalkan antrean','75; 2'],['Rata-rata layanan panggilan terlayani','2,651778 menit'],['Estimasi μ pada kohor terlayani','22,626330 panggilan/jam/server hipotetis'],['Rata-rata q_time panggilan terlayani','0,34 menit atau 20,4 detik'],['Baris dengan tiga timestamp konsisten','43; contoh lampiran 30 baris'],['Kondisi satu dan dua server hipotetis','ρ=3,403115 dan 1,701557; keduanya tidak stabil']
],[65,90])
p('Contoh 30 kejadian dipilih sebagai 30 baris kronologis pertama yang memenuhi kedatangan≤mulai≤selesai. Ini bukan sampel acak; lambda dihitung dari seluruh 77 permintaan selama satu jam, termasuk abandonment. Rata-rata layanan memakai 75 panggilan terlayani yang durasinya konsisten, bukan hanya 30 contoh. Pada sebagian log, service start tercatat sebelum VRU exit; nilai asli tidak diperbaiki tanpa bukti. q_time sistem dan selisih timestamp diberi label terpisah.')
p('Dokumentasi menyebut prioritas, abandonment, dan beberapa petugas. Karena itu, data ini tidak dijadikan bukti bahwa bank adalah sistem M/M/1 atau M/M/2. Batas c>λ/μ pada skenario sederhana memberi minimum empat server untuk kestabilan beban, bukan rekomendasi jumlah optimum bagi operasi aktual. Data bank dan SPBU tidak dirangking berdasarkan angka tunggu karena objek, unit, staffing, serta jenis buktinya berbeda.')
h('3.8 Verifikasi dan batas analisis antrean')
p('Probabilitas stasioner dihitung ulang secara independen melalui rekursi birth-death: q₀=1 dan qₙ=qₙ₋₁λ/[min(n,c)μ], kemudian dinormalisasi. Harapan jumlah kendaraan dari distribusi tersebut cocok dengan rumus pada seluruh skenario stabil hingga toleransi absolut 10⁻¹⁰. Hukum Little, jumlah probabilitas, dan rata-rata server sibuk juga diperiksa. Verifikasi matematis ini tidak sama dengan pengujian kecocokan terhadap observasi nyata.')

chapter('IV','ANALISIS SHORTEST PATH CIKARANG')
h('4.1 Wilayah, sumber, dan pemilihan titik')
p('Snapshot OpenStreetMap melalui Overpass API diambil pada 22 Desember 2026. Kotak eksplorasi menggunakan batas selatan −6,34, barat 107,10, utara −6,26, timur 107,19 dalam WGS84. Kotak tersebut bukan batas administratif resmi. Data awal mencakup 232 objek kandidat, 11.992 way jalan, 62.883 node, dan 13 relasi restriction. Semua referensi node jalan ditemukan. Atribusi data: OpenStreetMap contributors, ODbL (2026).')
shortnames=['Jalan sekitar Cikarang Dry Port','Cibarusah–Industri Pasir Gombong','Jababeka Raya–Jababeka IV','Inspeksi Kalimalang–Jababeka IV','Industri Utara 1–Industri Utara 2','Industri Selatan–Niaga Raya','Kali Malang Jababeka–Tarum Barat 1','Cikarang Baru Raya sekitar objek Kao']
table('Tabel 4.1 Delapan titik studi',['Node','Peran','Titik jalan','Lintang','Bujur'],[
 [r['label'],'Asal' if i==0 else 'Tujuan' if i==7 else 'Transit',shortnames[i],f(r['latitude'],6),f(r['longitude'],6)] for i,r in enumerate(nodes)
],[12,20,65,29,29],9)
p('A dan H merupakan titik jalan sekitar fasilitas, bukan gerbang terverifikasi. Nama simpang adalah label analisis berdasarkan nama jalan yang bertemu pada node OSM, bukan klaim nama simpang resmi. Peran asal dan tujuan merupakan skenario akademik; tidak ada klaim transaksi pengiriman antara perusahaan yang disebut. Node ID dan sumber tiap titik tersedia pada lampiran keterlacakan.')
h('4.2 Asumsi akses dan pembentukan graf')
p('Skenario memakai kendaraan bermotor roda empat ringan. Jalan servis dan tol tidak termasuk. Akses eksplisit terbatas, akses/arah bersyarat, batas dimensi yang belum dapat dinilai, serta segmen yang menyentuh node penghalang dikeluarkan. Oneway dan arah bundaran diterapkan pada graf berarah. Akses kosong dianggap dapat dipertimbangkan dalam model, bukan bukti izin akses lapangan.')
p('Seluruh way yang dirujuk 13 relasi restriction dikeluarkan secara konservatif. Ini bukan implementasi penuh mesin larangan belok dan dapat menghilangkan gerakan yang sebenarnya legal. Sebanyak 5.617 way lolos saringan, menghasilkan 66.087 arc jalan. Delapan titik berada dalam satu komponen berarah yang saling terjangkau.')
p('Tiga belas pasangan koridor ditetapkan sebagai rancangan studi. Setiap arah dicari pada graf jalan berbobot, dengan enam titik studi lain dikeluarkan dari interior pencarian. Hasilnya 23 arah tersedia; BE, CE, dan DE tidak tersedia menurut aturan ini. Ini tidak menyatakan bahwa tidak ada jalan nyata antara lokasinya. Koridor dapat berbagi segmen; hasil rute hanya optimum pada graf studi terpilih.')
h('4.3 Menghitung panjang mengikuti geometri jalan')
p('Panjang setiap segmen antara node OSM berurutan dihitung dengan Haversine, lalu dijumlahkan sepanjang lintasan. φ adalah lintang dan λ pada persamaan ini adalah bujur, bukan parameter kedatangan pada Bab III; seluruh sudut dalam radian.')
eq('hav1','(4.1) Komponen Haversine pada sepasang node geometri.')
eq('hav2','(4.2) Panjang segmen dengan pendekatan bumi bola.')
p('Contoh segmen awal AB: node 4987743803 (−6,2680964; 107,1685027) ke 6542744343 (−6,2684200; 107,1684518), way 564914941, panjang sekitar 36,419892 meter. Itu satu segmen penyusun, bukan keseluruhan AB. Pendekatan ini mengikuti polyline jalan, bukan garis lurus antarfasilitas, serta tidak memasukkan elevasi atau waktu tempuh.')
rows=[]
for pair in ['AB','AF','BC','BE','BF','CD','CE','DE','DG','EF','FG','FH','GH']:
    em={r['edge_id']:r for r in spedges}
    rows.append([pair[0]+'–'+pair[1],pair[0]+' → '+pair[1],f(em[pair]['jarak_km'],6) if pair in em else 'Tidak tersedia',pair[1]+' → '+pair[0],f(em[pair[::-1]]['jarak_km'],6) if pair[::-1] in em else 'Tidak tersedia'])
table('Tabel 4.2 Bobot koridor dua arah yang dihitung terpisah',['Pasangan','Arah','Jarak (km)','Arah balik','Jarak (km)'],rows,[24,25,41,25,40],9)
fig('Hasil/Shortest_Path/peta_koridor_studi.png','Gambar 4.1 Geometri seluruh koridor studi. Arah dan bobot dibaca pada Tabel 4.2. Sumber: OpenStreetMap contributors (ODbL), https://www.openstreetmap.org/copyright.',145)
h('4.4 Dijkstra: perhitungan manual dan iterasi')
p('Inisialisasi d(A)=0 dan label lain tak hingga. Setelah A diproses, B=4,250874 dan F=6,184996 km. Pilih B terlebih dahulu: C menjadi 4,250874+2,098614≈6,349488 km, sedangkan kandidat F melalui B sebesar 7,255336 km tidak mengganti F yang lebih pendek.')
p('Pilih F karena 6,184996<6,349488. Relaksasi memberi E≈7,248354, G≈10,483770, dan H≈11,068709 km. H baru ditemukan dan belum permanen. C kemudian memberi D≈9,986424 km. Kandidat E-D≈16,207040, D-G≈13,666472, dan G-H≈12,892420 tidak memperbaiki label yang sudah ada. Urutan permanen adalah A, B, F, C, E, D, G, H.')
table('Tabel 4.3 Label jarak setelah setiap iterasi Dijkstra, dalam km',['Iter.','Pilih','A','B','C','D','E','F','G','H'],[
 [r['iterasi'],'Awal' if r['iterasi']=='0' else r['dipilih'],*[f(r['d_'+x+'_km'],3) for x in 'ABCDEFGH']] for r in spiter
],[10,17,16,16,16,16,16,16,16,16],8.5)
p('Pendahulu H adalah F dan pendahulu F adalah A. Penelusuran mundur H←F←A menghasilkan rute A→F→H. Jaraknya 6,184996401+4,883712641=11,068709042 km. Label yang diproses tidak perlu semuanya muncul dalam rute.')
fig('Hasil/Shortest_Path/peta_rute_terpendek.png','Gambar 4.2 Rute optimum A-F-H pada geometri jalan, 11,069 km setelah pembulatan. Sumber: OpenStreetMap contributors (ODbL), https://www.openstreetmap.org/copyright.',145)
h('4.5 Rute pembanding dan skenario perubahan')
table('Tabel 4.4 Lima lintasan sederhana terpendek pada graf studi',['Peringkat','Rute','Jarak (km)'],[[r['peringkat'],r['rute'].replace('->','→'),f(r['jarak_km'],6)] for r in spalt],[22,93,40])
p('Dari 12 lintasan sederhana pada graf delapan titik, A-B-F-H dipilih sebagai pembanding karena merupakan lintasan terpendek berikutnya, bukan rute panjang yang dipilih untuk memperbesar penghematan. Selisihnya 12,139048815−11,068709042=1,070339772 km. Persentase penghematan terhadap pembanding adalah 1,070339772/12,139048815×100%=8,817328%. Ini penghematan jarak; biaya total dan waktu tidak diukur.')
table('Tabel 4.5 What-if pada jaringan rute',['Kondisi','Rute optimum','Jarak (km)','Kenaikan (%)'],[
 ['Dasar','A-F-H',f(spwhat[0]['jarak_km'],6),'0'],['Koridor F→H tidak tersedia','A-F-G-H',f(spwhat[1]['jarak_km'],6),f(spwhat[1]['tambahan_persen'],2)],['Satu segmen fisik ditutup; bobot dicari ulang','A-F-H, lintasan fisik berubah',f(spwhat[2]['jarak_km'],6),f(spwhat[2]['tambahan_persen'],2)]
],[55,42,32,26],9)
p('Penutupan segmen fisik merupakan skenario hipotetis pada way 188855538, antara node 1994926463 dan 1994926461 di Jalan Cikarang Baru Raya, sepanjang sekitar 199,616 meter. Kedua arah pasangan node dikeluarkan dan seluruh bobot koridor dihitung ulang. Jarak FH berubah dari 4,883713 menjadi 5,636642 km, sehingga rute simpul tetap A-F-H tetapi lintasan jalan berbeda. Ini tidak berarti seluruh jalan atau lajur paralel ditutup.')
h('4.6 Verifikasi dan rekomendasi rute')
p('Dijkstra eksplisit, igraph Dijkstra, dan Bellman-Ford sebagai pemeriksaan tambahan menghasilkan nilai yang sama, dengan toleransi 0,000001 meter. Jejak dua koridor juga tersambung dan jumlah segmennya sama dengan total rute. Enumerasi 12 lintasan sederhana memberi nilai minimum yang sama. Shortest Path tugas tetap menggunakan Dijkstra.')
p('Dalam lingkup model, pilih A-F-H untuk minimum jarak dan pertimbangkan A-F-G-H ketika edge FH tidak tersedia. A-B-F-H tidak menjadi cadangan kegagalan FH karena masih menggunakan FH. Rute alternatif juga belum terbukti terpisah secara fisik seluruhnya. Sebelum digunakan sebagai petunjuk operasional, akses dan kesesuaian kendaraan perlu diperiksa; pengecualian konservatif dapat membatasi ketepatan jarak optimum aktual.')

chapter('V','ANALISIS MAXIMUM FLOW SKENARIO ARMADA')
h('5.1 Rancangan jaringan dan asumsi kapasitas')
p('Sumber S, tujuan T, dan transit A-D membentuk jaringan proses distribusi abstrak. Setiap link memiliki kendaraan khusus yang tidak dipakai bersama link lain. Hari operasi diasumsikan 8 jam dan muatan satu unit standar per perjalanan. Waktu siklus mencakup berangkat, penanganan, kembali, dan persiapan. Semua angka berikut berstatus asumsi perencanaan yang dapat disunting, bukan data armada empiris.')
eq('capacity','(5.1) Kapasitas link dari n kendaraan, H jam operasi, t menit siklus, dan q unit muatan per perjalanan.')
table('Tabel 5.1 Penurunan kapasitas dari asumsi armada',['Link','Kendaraan','Siklus (menit)','Ritase/kendaraan','Muatan/trip','Kapasitas/hari'],[
 [r['edge_id'],r['kendaraan_dedicated'],r['siklus_pulang_pergi_menit'],r['ritase_per_kendaraan_per_hari'],r['unit_muatan_per_perjalanan'],r['kapasitas_unit_per_hari']] for r in assum
],[18,25,29,32,25,26],9)
p('Contoh S-A: floor(8×60/90)=5 perjalanan per kendaraan, sehingga kapasitas 2×5×1=10 unit/hari. Total alokasi seluruh link adalah 16 kendaraan. Model statis mengasumsikan fasilitas transit tidak memberi batas tambahan dan stok dapat menyeimbangkan aliran; bukan jadwal yang membuktikan setiap muatan menyelesaikan semua tahap pada hari kalender yang sama.')
p('Jaringan ini tidak ditempel pada koridor Shortest Path. Sebanyak 874 dari 1.853 segmen berarah unik pada koridor jalan dipakai lebih dari satu koridor. Memberi kapasitas independen pada setiap koridor bisa menghitung sumber daya jalan yang sama berulang. Pemisahan jaringan proses dan asumsi kendaraan khusus menghindari klaim kapasitas jalan yang tidak didukung.')
h('5.2 Formulasi dan alur Edmonds-Karp')
p('Maksimalkan Z=fSA+fSB=fCT+fDT dengan 0≤fuv≤cuv. Pada A berlaku fSA=fAB+fAC; B: fSB+fAB=fBC+fBD; C: fAC+fBC=fCD+fCT; D: fBD+fCD=fDT. Tidak ada kehilangan barang. Seluruh aliran mula-mula nol, lalu BFS mencari jalur pada graf residual. Besarnya tambahan adalah residual terkecil sepanjang jalur.')
table('Tabel 5.2 Iterasi Edmonds-Karp kondisi dasar',['Iter.','Jalur augmentasi','Residual sebelum','Tambahan','Kumulatif'],[
 [r['iterasi'],r['jalur_augmentasi'].replace(' -> ','-'),r['residual_sebelum'].replace(' | ', ', '),r['tambahan_aliran'],r['aliran_kumulatif']] for r in flowiter
],[12,57,43,22,21],9)
h('5.3 Perhitungan manual dan residual')
p('Iterasi 1 memakai S-A-C-T: min(10,8,8)=8. Aliran SA, AC, CT masing-masing menjadi 8; residual majunya 2, 0, 0 dan residual balik AS, CA, TC masing-masing 8. Iterasi 2 memakai S-B-D-T: min(8,9,12)=8. Total menjadi 16; residual SB=0, BD=1, DT=4.')
p('Iterasi 3 memakai S-A-B-D-T dengan residual 2,5,1,4. Tambahan 1 membuat fSA=9, fAB=1, fBD=9, fDT=9; total 17. Iterasi 4 memakai S-A-B-C-D-T dengan residual 1,4,3,4,3. Tambahan 1 membuat fSA=10, fAB=2, fBC=1, fCD=1, fDT=10; total 18. Setelah itu kedua sisi keluar S tidak mempunyai residual maju, sehingga BFS tidak lagi mencapai T.')
table('Tabel 5.3 Kapasitas, aliran, dan residual akhir',['Link','Kapasitas','Aliran','Residual maju','Residual balik'],[
 [r['edge_id'],r['kapasitas_unit_per_hari'],r['aliran_unit_per_hari'],r['residual_maju'],r['residual_balik']] for r in flow
],[20,33,30,36,36])
p('Keseimbangan dapat diperiksa langsung: A menerima 10 dan mengirim 2+8; B menerima 8+2 dan mengirim 1+9; C menerima 8+1 dan mengirim 1+8; D menerima 9+1 dan mengirim 10. T menerima 8+10=18, sama dengan S mengirim 10+8=18. Tabel ini adalah salah satu alokasi optimum; alokasi per sisi tidak harus unik.')
fig('Hasil/Maximum_Flow/diagram_aliran_maksimum.png','Gambar 5.1 Aliran/kapasitas optimum skenario armada. Sisi merah menunjukkan minimum cut; semua kapasitas merupakan asumsi perencanaan.',130)
h('5.4 Pembuktian optimum dan identifikasi bottleneck')
p('Potongan {S} dan {A,B,C,D,T} memotong SA serta SB dengan kapasitas 10+8=18. Setiap aliran dibatasi 18 oleh potongan itu, sementara alokasi feasible sebesar 18 sudah ditemukan. Maka maximum flow=minimum cut=18 unit muatan standar/hari. Enumerasi 16 kemungkinan cut mengonfirmasi bahwa minimum cut dasar tersebut unik.')
p('AC, BD, dan CT juga jenuh dalam alokasi yang ditampilkan. Kejenuhan saja tidak membuktikan bahwa penambahan di sana menaikkan throughput. Hambatan global dasar adalah kapasitas gabungan keluar sumber. Residual balik disediakan untuk merevisi alokasi, bukan untuk memodelkan perjalanan kosong yang sudah dimasukkan ke waktu siklus.')
h('5.5 What-if dan rekomendasi peningkatan')
table('Tabel 5.4 Dampak perubahan alokasi armada',['Skenario','Total kendaraan','Max flow/hari','Kenaikan (%)'],[
 ['Dasar','16','18','0'],['Tambahkan satu pada DT','17','18','0'],['Tambahkan satu pada SA','17','20','11,11'],['Tambahkan satu masing-masing SA, SB, BD, CT','20','23','27,78']
],[75,27,28,25],9)
p('Tambahan satu kendaraan DT meningkatkan kapasitas DT dari 12 ke 16, tetapi aliran tetap 18 karena batas sumber tidak berubah. Tambahan satu kendaraan SA meningkatkan kapasitas SA dari 10 ke 15 dan aliran menjadi 20. Hambatan bergeser: potongan {S,A,B} mempunyai AC+BC+BD=8+3+9=20, sedangkan kapasitas masuk T juga 8+12=20.')
p('Paket empat kendaraan mengubah SA=15, SB=12, BD=12, dan CT=12; aliran menjadi 23. Salah satu minimum cut baru adalah AC+BC+BD=8+3+12=23. Skenario menunjukkan perlunya peningkatan terkoordinasi, tetapi belum membuktikan paket kendaraan paling murah atau paling sedikit untuk mencapai target tersebut.')
p('Prioritaskan pemeriksaan kapasitas keluar sumber sebelum menambah sisi hilir yang masih mempunyai ruang. Sesudah perubahan, hitung ulang minimum cut karena hambatan dapat berpindah. Keputusan nyata tetap memerlukan biaya, ketersediaan armada, waktu siklus terverifikasi, dan kendala jadwal; hasil tidak menjadi anjuran pembelian kendaraan bagi perusahaan tertentu.')
h('5.6 Verifikasi dan pendekatan jalan sebagai pendukung')
p('Setiap augmentasi diperiksa terhadap kendala kapasitas dan konservasi. Hasil semua skenario sama dengan igraph max_flow dan minimum seluruh cut. Uji solver terpisah memaksa pemakaian arc balik dan menghasilkan 2 unit uji sebagaimana diharapkan. Implementasi sengaja dibatasi pada graf tanpa sisi paralel atau antiparalel seperti rancangan ini.')
p('Perhitungan kapasitas jalan aktual belum dilakukan. Tag lajur tersedia pada 90 dari 165 way yang dipakai koridor; tag width dan capacity tidak tersedia, sementara est_width hanya ada pada 13 way. PKJI memerlukan faktor penyesuaian dan perlakuan per arah yang sesuai. Angka kapasitas fasilitas tahunan atau jumlah lajur tidak dapat langsung menjadi kapasitas barang setiap edge.')

chapter('VI','KESIMPULAN, REKOMENDASI, DAN REFLEKSI')
h('6.1 Kesimpulan per metode')
table('Tabel 6.1 Ringkasan hasil dan batas keputusan',['Metode','Hasil utama','Batas keputusan'],[
 ['Teori antrean','Wq 16 menjadi 0,761905 menit dengan dua server','Parameter teoretis; belum optimasi biaya atau bukti operasi gudang'],
 ['Shortest Path','A-F-H; 11,068709 km; penghematan jarak 8,817328%','23 koridor dengan saringan konservatif, bukan seluruh jalan Cikarang'],
 ['Maximum Flow','18 unit/hari; minimum cut SA+SB; usulan perubahan dapat memberi 20 atau 23','Skenario armada dengan unit muatan dinormalisasi, bukan kapasitas aktual']
],[29,65,61])
p('Data lokal dan pembanding memperlihatkan pentingnya audit sebelum memakai rumus. Hitungan harus dibagi dengan lama pengamatan yang benar; SOP bukan otomatis rata-rata layanan; timestamp memerlukan pemeriksaan; dan model satu/dua server tidak harus cocok pada sistem nyata yang memakai beberapa petugas dan mengalami abandonment.')
h('6.2 Rekomendasi terpadu dan kebutuhan lanjutan')
p('Gunakan dua server sebagai opsi perbaikan waktu tunggu pada parameter tugas, lalu nilai biaya dan target layanan. Pada jaringan jalan studi, gunakan rute minimum jarak dengan alternatif yang sesuai jenis gangguan. Pada skenario kapasitas, arahkan peningkatan ke minimum cut dan hitung ulang aliran sesudah perubahan. Ketiga rekomendasi tidak membentuk satu prediksi numerik operasi nyata karena input, unit, dan objeknya berbeda.')
p('Pengembangan berikutnya memerlukan timestamp layanan lokal, pengukuran waktu pelayanan, validasi asumsi distribusi, verifikasi akses jalan dan pintu fasilitas, serta data armada dan siklus yang benar-benar dicatat. Untuk menghubungkan kendaraan/jam, kilometer, dan unit muatan/hari dibutuhkan rasio muatan per kendaraan, jam operasi, serta batas sumber daya bersama.')
h('6.3 Jawaban pertanyaan reflektif 41–45')
h('41. Mengapa teori antrean penting dalam keputusan operasional?',3)
p('Teori antrean menghubungkan variasi kedatangan, kecepatan pelayanan, dan jumlah server dengan waktu tunggu serta jumlah pelanggan yang menumpuk. Manajemen dapat menilai pertukaran antara biaya fasilitas dan kualitas layanan. Pada model tugas, utilisasi 80% masih menghasilkan tunggu 16 menit; kestabilan saja tidak menjamin pelayanan sesuai target.')
h('42. Bagaimana Shortest Path membantu mengurangi biaya distribusi?',3)
p('Algoritma memilih rute dengan total bobot minimum sehingga dapat mengurangi komponen biaya yang bertambah dengan jarak, jika biaya per kilometer dianggap tetap. Pada studi ini, selisih 1,070340 km terhadap pembanding berarti penghematan jarak 8,817328%. Penghematan biaya total tidak otomatis sama karena tarif, bahan bakar, kemacetan, tol, dan waktu belum diukur.')
h('43. Apa perbedaan tujuan Shortest Path dan Maximum Flow?',3)
p('Shortest Path meminimalkan akumulasi bobot satu lintasan dari asal ke tujuan. Maximum Flow memaksimalkan total volume yang dapat melalui beberapa lintasan dengan kapasitas dan konservasi sebagai kendala. Rute terpendek menghasilkan ukuran kilometer, sedangkan Maximum Flow pada model ini menghasilkan unit muatan standar/hari.')
h('44. Apakah rute terpendek selalu memberi kapasitas maksimum?',3)
p('Tidak. Sebagai ilustrasi matematika, dua jalur terpisah menghubungkan S ke T: jalur pertama sepanjang 2 km berkapasitas 1 unit/hari, dan jalur kedua 4 km berkapasitas 10 unit/hari. Jalur terpendek hanya mampu 1 unit/hari, sedangkan jaringan dapat mengalirkan 11 unit/hari melalui keduanya. Jarak pendek tidak menetapkan kapasitas besar; contoh ini ilustrasi, bukan data penelitian tambahan.')
h('45. Bagaimana ketiga metode dapat diintegrasikan?',3)
p('Teori antrean mengevaluasi kapasitas pelayanan di titik penerimaan atau pemuatan. Shortest Path membantu memilih lintasan yang efisien untuk kendaraan yang sudah dilayani. Maximum Flow menilai apakah jaringan mempunyai kapasitas cukup untuk target muatan. Integrasinya memerlukan unit dan sumber daya yang konsisten: pelayanan membatasi keberangkatan, ruas bersama membatasi transportasi, dan tujuan membatasi penerimaan. Data penelitian ini belum cukup untuk menghitung satu model terpadu end-to-end, tetapi ketiga hasil memberi kerangka keputusan yang saling melengkapi.')

newpage(); h('DAFTAR PUSTAKA',1)
refs=[
 ('Antonov, M., Csárdi, G., Horvát, S., dkk. (2023). igraph enables fast and robust network analysis across programming languages. arXiv:2311.10260.','https://doi.org/10.48550/arXiv.2311.10260'),
 ('Brown, L., Gans, N., Mandelbaum, A., Sakov, A., Shen, H., Zeltyn, S., & Zhao, L. (2005). Statistical analysis of a telephone call center: A queueing-science perspective. Journal of the American Statistical Association, 100(469), 36–50.','https://doi.org/10.1198/016214504000001808'),
 ('Csárdi, G., & Nepusz, T. (2006). The igraph software package for complex network research. InterJournal, Complex Systems, 1695.','https://igraph.org'),
 ('Csardi, G., Nepusz, T., Traag, V., dkk. (2026). igraph: Network Analysis and Visualization in R, versi 2.2.1.','https://doi.org/10.5281/zenodo.7682609'),
 ('Direktorat Jenderal Bina Marga. (2023). 09/P/BM/2023 Pedoman Kapasitas Jalan Indonesia.','https://binamarga.pu.go.id/index.php/nspk/detail/09pbm2023-pedoman-kapasitas-jalan-indonesia-'),
 ('Guedj, I., & Mandelbaum, A. (2000). Anonymous Bank Call-Center Data: Documentation, 9 Februari 2000. Technion. Salinan dokumentasi dan log November 1999 diperoleh melalui mirror publik.','https://github.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/tree/main/data'),
 ('Hoerunisa, I., & Sukanta. (2021). Penerapan model antrian multi channel-single phase pada SPBU Sempu Jurong Cikarang Utara. UNISTEK, 8(1), 11–17.','https://doi.org/10.33592/unistek.v8i1.1202'),
 ('Instruksi Tugas Operasi Riset. (t.t.). Analisis dan Optimasi Sistem Berdasarkan Studi Kasus. Dokumen penugasan, 7 halaman.',''),
 ('Leiserson, C. E., dkk. (2015). Network Flow & Applications, Lecture 14. MIT 6.046J/18.401J.','https://ocw.mit.edu/courses/6-046j-design-and-analysis-of-algorithms-spring-2015/bdafe05f4f3c20cabfd08d2fbd099f63_MIT6_046JS15_lec14A.pdf'),
 ('OpenStreetMap contributors. (2026). Data titik dan jalan sekitar Jababeka, Cikarang. Snapshot 22 Desember 2026 melalui Overpass API. Open Database License.','https://www.openstreetmap.org/copyright'),
 ('OpenStreetMap Wiki contributors. (t.t.). Overpass API/Overpass QL; Key:access; Key:oneway; Relation:restriction. Diakses 22 Desember 2026.','https://wiki.openstreetmap.org/wiki/Overpass_API/Overpass_QL'),
 ('R Core Team. (2025). R: A language and environment for statistical computing, versi yang digunakan 4.5.2. R Foundation for Statistical Computing.','https://www.R-project.org/'),
 ('Wu, C. (2026). Queuing models: Stochastic throughput. MIT 1.041/1.200 Transportation: Foundations and Methods, Spring 2026.','https://web.mit.edu/1.041/www/lectures/L8-queuing-models-2026sp.pdf')
]
for text,url in refs: B.append(('ref',text,url))

newpage(); h('LAMPIRAN A. DATA LOKAL DAN BUKTI SUMBER',1)
p('Transkripsi Tabel 1 sumber SPBU, halaman PDF 4/halaman jurnal 14. Sembilan baris adalah interval pengamatan, bukan sembilan kendaraan. File PDF dan gambar halaman sumber disimpan pada Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/. Metadata unduhan mencatat URL penerbit dan checksum.')
table('Tabel A.1 Sembilan interval pengamatan lokal',['Tanggal','Mulai','Selesai','Durasi (jam)','Jumlah'],[[r['tanggal'],r['mulai'],r['selesai'],r['durasi_jam'],r['jumlah_kendaraan']] for r in local],[36,28,28,35,28])
p('Sumber PDF: https://ejournal.unis.ac.id/index.php/UNISTEK/article/download/1202/921. Checksum MD5 arsip sumber: 02902d0f010f640f5d966c3d397bad9d. Gambar halaman disediakan sebagai bukti pemeriksaan, bukan dokumentasi lapangan penulis.')

newpage(); h('LAMPIRAN B. CONTOH 30 KEJADIAN PEMBANDING',1)
p('Seluruh baris bertanggal 9 November 1999, tipe PS. Kedatangan adalah waktu keluar VRU; mulai dan selesai adalah timestamp pelayanan asli. Baris sumber merujuk nomor baris file november.txt termasuk header. Tidak ada ID pelanggan atau nama petugas dalam tabel. Sampel kronologis tersaring ini untuk ilustrasi, bukan dasar menghitung lambda kohor.')
table('Tabel B.1 Tiga timestamp asli dan durasi dari selisihnya',['No.','Datang','Mulai','Selesai','Tunggu (dtk)','Layanan (dtk)','Baris sumber'],[
 [r['nomor'],r['waktu_kedatangan'],r['waktu_mulai_layanan'],r['waktu_selesai_layanan'],r['tunggu_timestamp_detik'],r['layanan_timestamp_detik'],r['baris_sumber']] for r in example
],[10,25,25,25,24,24,22],8.5)
p('Kolom q_time sistem yang terpisah tersedia pada CSV dan dapat berbeda sedikit dari selisih timestamp. Log mentah November memuat 41.019 baris; data tahap agen yang sudah dibuang identitasnya memuat 38.891 baris. Untuk lampiran digital, gunakan contoh_30_kejadian_bank.csv dan kohor_bank_1999_11_09_12_13_PS.csv, bukan log asli yang masih mempunyai kolom identitas.')

newpage(); h('LAMPIRAN C. KETERLACAKAN JARINGAN DAN HASIL',1)
table('Tabel C.1 ID node OSM dan label penelitian',['Label','Node OSM','Sumber'],[[r['label'],r['node_osm'],r['sumber_url']] for r in nodes],[15,38,102],8.7)
p('Snapshot basis OSM jalan: '+meta['osm_base']+'. Waktu unduh arsip: '+meta['retrieved_utc']+'. MD5 file jalan: '+meta['data_md5']+'. Data jalan dipulihkan dari respons tersimpan yang valid setelah masalah pembacaan encoding, sehingga waktu mulai permintaan tidak diisi ulang dengan angka yang tidak tercatat. Metadata sumber tetap disimpan.')
table('Tabel C.2 Berkas yang mendasari angka utama',['Hasil','Berkas relatif terhadap folder tugas'],[
 ['Bobot koridor','Data/Olahan/Cikarang/Edges_koridor.csv'],['Jejak seluruh segmen','Data/Olahan/Cikarang/jejak_segmen_edges.csv'],['Asumsi kapasitas armada','Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv'],['Kinerja antrean','Hasil/Teori_Antrian/perbandingan_dasar.csv'],['Audit probabilitas antrean','Hasil/Teori_Antrian/verifikasi_birth_death.csv'],['Verifikasi Dijkstra','Hasil/Shortest_Path/verifikasi_dijkstra.csv'],['Aliran dan residual','Hasil/Maximum_Flow/aliran_dan_residual.csv'],['Hasil semua cut','Hasil/Maximum_Flow/semua_cut.csv']
],[48,107],8.8)
p('Data turunan OpenStreetMap diberi atribusi OpenStreetMap contributors dan mengikuti ketentuan ODbL: https://www.openstreetmap.org/copyright. Dokumentasi bank meminta atribusi dan pemberitahuan kepada pengelola; atribusi dicantumkan, tetapi asisten tidak mengirim pesan kepada pihak luar. Penulis perlu memperhatikan tindak lanjut tersebut ketika memakai data pada laporan akhir.')

newpage(); h('LAMPIRAN D. REPRODUKSI PERHITUNGAN R',1)
p('Buka Operasi_Riset.Rproj, kemudian jalankan skrip dari folder utama. Tidak diperlukan sf untuk alur yang digunakan. Paket yang dipakai tersedia pada komputer saat pemeriksaan. Versi: R 4.5.2, igraph 2.2.1, jsonlite 2.0.0, dan readxl 1.5.0. Peringatan locale pada startup R tidak menghentikan perhitungan, tetapi penulisan file teks ditetapkan UTF-8 bila diperlukan.')
table('Tabel D.1 Urutan perhitungan luring setelah data tersedia',['Tahap','Skrip R','Input dan output utama'],[
 ['Antrean','Kode/09_teori_antrian.R','Parameter skenario → indikator, what-if, audit birth-death'],
 ['Pemilihan titik','Kode/04_pilih_titik_cikarang.R','Snapshot OSM → delapan titik'],
 ['Bobot koridor','Kode/05_susun_edges_cikarang.R','Geometri dan saringan → Edges dan jejak segmen'],
 ['Visual koridor','Kode/06_visualisasi_edges_cikarang.R','Objek jaringan → tabel dan peta'],
 ['Dijkstra','Kode/07_dijkstra_cikarang.R','Edges → iterasi, rute, verifikasi'],
 ['Alternatif','Kode/08_alternatif_whatif_cikarang.R','Jaringan → perbandingan dan penutupan'],
 ['Data sekunder','Kode/14_bandingkan_data_antrian.R','SPBU/log bank → audit, kohor, contoh 30'],
 ['Kapasitas','Kode/15_siapkan_maximum_flow.R','Asumsi armada → kapasitas/hari'],
 ['Maximum Flow','Kode/16_maximum_flow.R','Kapasitas → augmentasi, residual, cut, what-if']
],[27,60,68],8.7)
code('source("Kode/09_teori_antrian.R")\nsource("Kode/04_pilih_titik_cikarang.R")\nsource("Kode/05_susun_edges_cikarang.R")\nsource("Kode/06_visualisasi_edges_cikarang.R")\nsource("Kode/07_dijkstra_cikarang.R")\nsource("Kode/08_alternatif_whatif_cikarang.R")\nsource("Kode/14_bandingkan_data_antrian.R")\nsource("Kode/15_siapkan_maximum_flow.R")\nsource("Kode/16_maximum_flow.R")')
p('Skrip unduhan 02, 10, dan 13 dipakai hanya jika ingin mengambil ulang sumber melalui internet; snapshot baru bisa berbeda. Skrip 11–12 adalah audit kandidat Nigeria yang tidak dipilih sebagai pembanding utama. Laporan tidak memerlukan penggabungan atau pemakaian kandidat tersebut. Kode lengkap beserta komentar berada di folder Kode; cuplikan di bawah membantu membaca proses utama.')
h('D.1 Fungsi ukuran kinerja antrean',2)
src=(ROOT/'Kode/lib/antrian_mmc.R').read_text(encoding='utf-8')
code(src.split('# Verifikasi independen')[0].rstrip())
h('D.2 Inisialisasi dan relaksasi Dijkstra',2)
code('d <- setNames(rep(Inf, length(labels)), labels)\nd["A"] <- 0\np <- setNames(rep(NA_character_, length(labels)), labels)\nfixed <- setNames(rep(FALSE, length(labels)), labels)\n# Pada setiap langkah: pilih u belum permanen dengan d terkecil.\n# Untuk setiap sisi u -> v, jika v belum permanen:\ncandidate <- d[u] + bobot_uv\nif (candidate < d[v]) {\n  d[v] <- candidate\n  p[v] <- u\n}\n# Berhenti ketika H permanen; telusuri p dari H kembali ke A.')
p('Cuplikan D.2 adalah pseudokode R untuk menjelaskan relaksasi, bukan skrip mandiri. Implementasi lengkap yang dapat dijalankan, penanganan pilihan simpul, dan penyimpanan tabel berada di Kode/07_dijkstra_cikarang.R.')
h('D.3 Pembaruan aliran dan residual',2)
code('R <- C - F\n# BFS memilih path yang semua residualnya positif.\ndelta <- min(residuals)\nfor (i in seq_along(from)) {\n  F[from[i], to[i]] <- F[from[i], to[i]] + delta\n  F[to[i], from[i]] <- F[to[i], from[i]] - delta\n}\n# F antisimetri, sehingga pembaruan balik memungkinkan revisi alokasi.\n# Pemeriksaan: konservasi, kapasitas, dan tidak ada jalur residual\n# ketika algoritma selesai. Lihat Kode/lib/edmonds_karp.R.')
p('Kode ditujukan untuk jaringan tanpa sisi paralel/antiparalel. Pada data ini, validasi perhitungan mencakup keseimbangan setiap augmentasi, pemeriksaan dengan igraph, enumerasi cut, serta uji pembatalan melalui arc balik. Semua hasil numerik yang ditampilkan di badan laporan dibaca dari CSV hasil R, bukan diketik ulang sebagai hasil simulasi baru.')

newpage(); h('LAMPIRAN E. DEKLARASI PENGGUNAAN AI',1)
table('Tabel E.1 Deklarasi bantuan AI pada pengerjaan individu',['Pertanyaan','Jawaban'],[
 ['Menggunakan AI generatif?','Ya.'],['Nama alat','ChatGPT/Codex dari OpenAI.'],
 ['Tujuan penggunaan','Memahami konsep, meninjau sumber, mengusulkan model/asumsi, menyusun dan memeriksa kode R, membantu perhitungan serta visualisasi, dan menyusun draf laporan.'],
 ['Contoh prompt utama','“Periksa apakah data di folder sudah sesuai”; “lanjut ke tahap selanjutnya”; permintaan perbandingan M/M/1–M/M/2, Dijkstra, Edmonds-Karp, dan penyusunan laporan.'],
 ['Bagian yang dibantu','Audit dataset, pemilihan titik awal, usulan asumsi armada, implementasi algoritma, penjelasan manual, interpretasi awal, referensi, dan draf BAB I–VI.'],
 ['Verifikasi yang telah tersedia','Skrip R, rekursi birth-death, pemeriksaan Little, pembandingan Dijkstra/igraph, pengecekan jejak segmen, konservasi aliran, enumerasi cut, dan uji arc balik. Ini pemeriksaan komputasi, bukan bukti verifikasi pribadi penulis.'],
 ['Status data','Tidak ada observasi mandiri yang diklaim. Data empiris berasal dari sumber sekunder; seluruh kapasitas armada dilabeli asumsi perencanaan.'],
 ['Tanggung jawab penulis','Penulis bertanggung jawab meninjau keakuratan, memahami perhitungan, menilai asumsi dan rekomendasi, serta memastikan penggunaan bantuan sesuai ketentuan tugas.']
],[48,107],10)
p('Pernyataan yang diisi setelah tinjauan pribadi: Saya, Carol Dupino Pereira (NIM 52250051), telah memeriksa data, perhitungan, analisis, sumber, dan kesimpulan laporan ini serta dapat mempertanggungjawabkannya. Pernyataan ini belum ditandatangani pada tahap draf dan tidak dianggap sudah dipenuhi oleh pemeriksaan otomatis.')
p('Tanggal tinjauan penulis: ........................................')
p('Tanda tangan penulis: ........................................')
p('Nama: Carol Dupino Pereira')

newpage(); h('LAMPIRAN F. KELENGKAPAN DAN TINJAUAN PENULIS',1)
table('Tabel F.1 Pemetaan keluaran terhadap kebutuhan tugas',['Kebutuhan','Status dalam draf'],[
 ['Pengerjaan individu','Identitas dan narasi individu tersedia.'],['Ketiga metode','BAB III, IV, dan V tersedia.'],
 ['Rumus dan contoh manual','M/M/1-M/M/2, iterasi Dijkstra, serta empat augmentasi dijelaskan.'],
 ['Data sekunder dan bukti','Sumber lokal, log pembanding, metadata OSM, dan arsip dokumen tersedia.'],
 ['Minimal 30 catatan','30 contoh lengkap tersedia dari bank luar Cikarang; bukan 30 observasi lokal atau mandiri.'],
 ['Jaringan lokasi nyata','Delapan titik jalan ber-ID OSM; pintu dan akses aktual belum diverifikasi.'],
 ['Dasar kapasitas','Asumsi armada ditulis terbuka; belum kapasitas aktual perusahaan.'],
 ['What-if dan rekomendasi','Tersedia pada setiap metode, dengan batas kesimpulan.'],
 ['Refleksi 41–45','Tersedia di BAB VI.'],['Deklarasi AI','Terisi menurut bantuan yang digunakan; pernyataan pribadi menunggu tinjauan/tanda tangan.'],
 ['File perhitungan','Skrip R dan data ada di folder proyek; daftar reproduksi pada Lampiran D.'],
 ['Presentasi','Belum dibuat pada tahap penyusunan laporan ini.']
],[49,106],9.4)
p('Rubrik terbaru bagian K menilai identifikasi/model 10%, kualitas data/validasi 15%, rumus 15%, hitung manual/verifikasi 20%, interpretasi/rekomendasi 10%, laporan/visual/sumber 10%, dan presentasi/pemahaman 20%. Daftar ini membantu tinjauan, bukan pernyataan bahwa nilai penuh atau persetujuan dosen telah diperoleh.')
p('Sebelum pengumpulan, penulis perlu mengulang contoh manual, menjalankan skrip yang relevan, meninjau pemilihan titik dan asumsi kapasitas, memeriksa penerimaan penyesuaian data sekunder, serta mengisi tanggal dan tanda tangan deklarasi. Tidak ada klaim bahwa pemahaman individu sudah diuji melalui tanya jawab.')

# Kode lengkap dibaca langsung dari skrip yang menghasilkan analisis dan grafik.
CODE_FILES = [
 ('Kode/lib/antrian_mmc.R','Fungsi M/M/c dan verifikasi birth-death'),
 ('Kode/09_teori_antrian.R','Perhitungan antrean, what-if, tabel, dan grafik sensitivitas'),
 ('Kode/14_bandingkan_data_antrian.R','Audit data sekunder, contoh 30 kejadian, dan visualisasi'),
 ('Kode/04_pilih_titik_cikarang.R','Pemilihan titik dan peta lokasi'),
 ('Kode/05_susun_edges_cikarang.R','Perhitungan bobot jalan dan pembentukan koridor'),
 ('Kode/06_visualisasi_edges_cikarang.R','Tabel dan peta jaringan koridor'),
 ('Kode/07_dijkstra_cikarang.R','Iterasi Dijkstra, verifikasi, tabel, dan peta rute'),
 ('Kode/08_alternatif_whatif_cikarang.R','Rute alternatif, penutupan jalan, tabel, dan peta'),
 ('Kode/15_siapkan_maximum_flow.R','Kapasitas armada dan diagram jaringan awal'),
 ('Kode/lib/edmonds_karp.R','Edmonds-Karp, residual, konservasi, dan enumerasi cut'),
 ('Kode/16_maximum_flow.R','Maximum Flow, verifikasi, what-if, tabel, dan diagram'),
 ('Kode/17_rumus_laporan.R','Rendering persamaan matematika'),
 ('Kode/00_periksa_lingkungan.R','Pemeriksaan lingkungan R'),
 ('Kode/02_ambil_data_cikarang.R','Pengambilan snapshot OSM'),
 ('Kode/03_periksa_data_cikarang.R','Audit snapshot OSM'),
 ('Kode/10_ambil_sumber_antrian_cikarang.R','Pengambilan sumber antrean lokal'),
 ('Kode/13_ambil_callcenter_pembanding.R','Pengambilan sumber pembanding bank')
]
newpage(); h('LAMPIRAN G. KODE R LENGKAP PERHITUNGAN DAN VISUALISASI',1)
p('Penyajian mengikuti notebook: cell In berisi kode R dan cell Out berisi output aktual dari eksekusi ulang. Gambar hasil tampil setelah cell yang membuatnya. Notebook interaktif tersedia sebagai HTML dan IPYNB di folder Laporan. Tidak ada output eksekusi yang dikarang. Kode berikut ditampilkan lengkap dari berkas R proyek, termasuk fungsi pendukung, perhitungan, verifikasi, serta perintah pembentukan tabel dan gambar. Jalankan dari folder utama sesuai urutan Lampiran D; nomor bagian di sini disusun menurut metode. Data masukan harus tersedia. Kode pengunduhan hanya dijalankan jika diperlukan; pengambilan ulang dapat menghasilkan snapshot berbeda.')
p('Baris yang panjang dipenggal secara visual agar muat pada PDF. Untuk menjalankan atau menyalin kode secara utuh, gunakan berkas .R asli atau blok kode pada naskah Markdown. Pemenggalan PDF bukan penambahan langkah algoritma. Skrip audit kandidat Nigeria yang tidak dipakai pada hasil akhir tidak disertakan di sini.')
table('Tabel G.1 Indeks kode lengkap',['Bagian','Berkas R','Isi'],[[f'G.{i}',path,title] for i,(path,title) in enumerate(CODE_FILES,1)],[14,67,74],8.6)
CELL_RESULTS=json.loads((OUT/'output_cells_R.json').read_text(encoding='utf-8'))
for i,(path,title) in enumerate(CODE_FILES,1):
    newpage(); h(f'G.{i} {title}',2)
    p('Berkas: '+path+'. Kode sumber asli ditampilkan berikut.')
    source_code=(ROOT/path).read_text(encoding='utf-8-sig').rstrip()
    result=CELL_RESULTS.get(path)
    if result:
        B.append(('cell',source_code,result['execution_count']))
        B.append(('output',result['text'] or 'Selesai tanpa output teks; fungsi/objek telah tersedia.',result['execution_count']))
        for image_path in result['images']:
            if path=='Kode/17_rumus_laporan.R': continue
            fig(image_path,'Output cell '+str(result['execution_count'])+': '+Path(image_path).name,125)
    else:
        code(source_code)
        p('Cell pengambilan sumber ini tidak dijalankan ulang karena memakai arsip data yang sudah tersedia; tidak ada output eksekusi baru yang ditampilkan.')
CODE_REFS = {
 '3.1':'G.1–G.2', '3.2':'G.1–G.2', '3.3':'G.3', '3.4':'G.3',
 '4.1':'G.4', '4.2':'G.5–G.6', '4.3':'G.7', '4.4':'G.8', '4.5':'G.8',
 '5.1':'G.9', '5.2':'G.10–G.11', '5.3':'G.10–G.11', '5.4':'G.11'
}
def code_reference(title):
    figure_refs={'Gambar 3.1':'G.1–G.2','Gambar 4.1':'G.6','Gambar 4.2':'G.7','Gambar 5.1':'G.10–G.11'}
    for prefix,section in figure_refs.items():
        if title.startswith(prefix): return 'Kode visualisasi: Lampiran '+section+'.'
    m=re.match(r'(?:Tabel|Gambar) (\d+\.\d+)',title)
    if m and m.group(1) in CODE_REFS:
        return 'Kode perhitungan/visualisasi: Lampiran '+CODE_REFS[m.group(1)]+'.'
    return None

newpage(); h('LAMPIRAN H. TAUTAN GITHUB DATASET DAN SELURUH SKRIP R',1)
p('[Buka repositori GitHub proyek]('+REPO+'). Klik Lihat untuk membuka halaman berkas dan Unduh untuk berkas aslinya. Tautan mengikuti cabang main dan membutuhkan koneksi internet.')
p('CSV kecil umumnya dapat dipratinjau pada GitHub. CSV/JSON berukuran besar mungkin perlu diunduh; RDS adalah berkas R yang dibuka dengan readRDS(), bukan tabel pratinjau browser. Data sekunder dan dokumen sumber tetap mengikuti atribusi serta batas penggunaan pada laporan. Log bank mentah beridentitas tidak dipublikasikan.')
for kind,title,number in [('Data/dokumen','Dataset dan dokumen pendukung','H.1'),('Skrip R','Seluruh skrip R','H.2')]:
    h(number+' '+title,2)
    rows=[[e['path'],'[Lihat]('+e['lihat']+')','[Unduh]('+e['unduh']+')'] for e in LINKS['entries'] if e['jenis']==kind]
    groups=[rows[i:i+12] for i in range(0,len(rows),12)] if kind=='Data/dokumen' else [rows]
    for j,group in enumerate(groups,1):
        suffix=(' ('+str(j)+'/'+str(len(groups))+')') if len(groups)>1 else ''
        table('Tabel '+number+' Tautan '+title.lower()+suffix,['Berkas','GitHub','Berkas asli'],group,[117,18,20],8.5)
p('Skrip 11–12 merupakan audit kandidat Nigeria yang tidak dipakai pada analisis utama. Tautannya disertakan sebagai kelengkapan arsip kode, bukan rekomendasi menjalankannya dalam alur utama.')

# ---------- Authoring PDF dan naskah sumber ----------
for name,file in [('TNR','times.ttf'),('TNR-Bold','timesbd.ttf'),('TNR-Italic','timesi.ttf'),('TNR-BoldItalic','timesbi.ttf'),('Code','consola.ttf')]:
    pdfmetrics.registerFont(TTFont(name,str(Path('C:/Windows/Fonts')/file)))
pdfmetrics.registerFontFamily('TNR',normal='TNR',bold='TNR-Bold',italic='TNR-Italic',boldItalic='TNR-BoldItalic')
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='BodyT',fontName='TNR',fontSize=12,leading=16,alignment=TA_JUSTIFY,spaceAfter=7))
styles.add(ParagraphStyle(name='H1T',fontName='TNR-Bold',fontSize=15,leading=19,spaceBefore=5,spaceAfter=12,keepWithNext=True))
styles.add(ParagraphStyle(name='H2T',fontName='TNR-Bold',fontSize=12.5,leading=16,spaceBefore=11,spaceAfter=6,keepWithNext=True))
styles.add(ParagraphStyle(name='H3T',fontName='TNR-Bold',fontSize=12,leading=15,spaceBefore=8,spaceAfter=5,keepWithNext=True))
styles.add(ParagraphStyle(name='CaptionT',fontName='TNR',fontSize=9.5,leading=12,spaceAfter=7,alignment=TA_LEFT))
styles.add(ParagraphStyle(name='TableCap',fontName='TNR-Bold',fontSize=10.5,leading=13,spaceBefore=8,spaceAfter=5,keepWithNext=True))
styles.add(ParagraphStyle(name='RefT',fontName='TNR',fontSize=10.5,leading=14,spaceAfter=9,wordWrap='CJK'))
styles.add(ParagraphStyle(name='CoverT',fontName='TNR-Bold',fontSize=18,leading=23,alignment=TA_CENTER,spaceAfter=12))
styles.add(ParagraphStyle(name='CoverSmall',fontName='TNR',fontSize=12,leading=18,alignment=TA_CENTER,spaceAfter=6))
styles.add(ParagraphStyle(name='CodeT',fontName='Code',fontSize=8.5,leading=11,spaceBefore=5,spaceAfter=7))

def esc(text): return html.escape(str(text))
from urllib.parse import quote
PATH_URLS={e['path']:e['lihat'] for e in LINKS['entries']}
for filepath in (ROOT/'Hasil').rglob('*'):
    if filepath.is_file():
        rel=filepath.relative_to(ROOT).as_posix(); PATH_URLS[rel]=REPO+'/blob/main/'+quote(rel,safe='/')
pattern=re.compile(r'\[([^\]]+)\]\((https://[^)]+)\)|'+ '|'.join(re.escape(v) for v in sorted(PATH_URLS,key=len,reverse=True)))
def rich_text(text):
    value=str(text); chunks=[]; pos=0
    for match in pattern.finditer(value):
        chunks.append(esc(value[pos:match.start()]))
        label,url=(match.group(1),match.group(2)) if match.group(1) else (match.group(0),PATH_URLS[match.group(0)])
        chunks.append('<link href="'+html.escape(url,quote=True)+'" color="#164B75"><u>'+esc(label)+'</u></link>')
        pos=match.end()
    chunks.append(esc(value[pos:]));return ''.join(chunks)
def md_links(text):
    def repl(match):
        if match.group(1):return match.group(0)
        return '['+match.group(0)+']('+PATH_URLS[match.group(0)]+')'
    return pattern.sub(repl,str(text))
def para(text,style='BodyT'): return Paragraph(rich_text(text),styles[style])
PAGE_W,PAGE_H=A4
LEFT=30*mm; RIGHT=25*mm; TOP=25*mm; BOTTOM=23*mm
WIDTH=PAGE_W-LEFT-RIGHT
class Report(BaseDocTemplate):
    def __init__(self,path):
        super().__init__(str(path),pagesize=A4,leftMargin=LEFT,rightMargin=RIGHT,topMargin=TOP,bottomMargin=BOTTOM,
            title='Analisis dan Optimasi Sistem Berdasarkan Studi Kasus',author=ID['nama'],
            subject='Tugas individu Operasi Riset: antrean, Dijkstra, Edmonds-Karp')
        frame=Frame(LEFT,BOTTOM,WIDTH,PAGE_H-TOP-BOTTOM,id='main',leftPadding=0,rightPadding=0,topPadding=0,bottomPadding=0)
        self.addPageTemplates(PageTemplate(id='All',frames=frame,onPage=self.draw_page))
    def beforeDocument(self): self._bookmark=0
    def draw_page(self,canv,doc):
        if doc.page>1:
            canv.saveState();canv.setFont('TNR',8.5);canv.setFillColor(colors.HexColor('#555555'))
            canv.drawString(LEFT,PAGE_H-15*mm,'Carol Dupino Pereira - 52250051')
            canv.drawRightString(PAGE_W-RIGHT,PAGE_H-15*mm,'Operasi Riset - Draf tinjauan')
            canv.drawCentredString(PAGE_W/2,12*mm,str(doc.page-1));canv.restoreState()
    def afterFlowable(self,flow):
        if isinstance(flow,Paragraph) and hasattr(flow,'toc_level'):
            self._bookmark+=1; key=f'h{self._bookmark}'
            self.canv.bookmarkPage(key)
            self.canv.addOutlineEntry(flow.getPlainText(),key,level=flow.toc_level,closed=False)
            self.notify('TOCEntry',(flow.toc_level,flow.getPlainText(),self.page-1,key))

def heading(text,level=1):
    q=para(text,'H1T' if level==1 else 'H2T' if level==2 else 'H3T')
    if level<=2: q.toc_level=level-1
    return q

def make_table(headers,rows,widths=None,size=9.5):
    widths=[w/sum(widths)*WIDTH for w in widths] if widths else [WIDTH/len(headers)]*len(headers)
    cellstyle=ParagraphStyle('Cell',fontName='TNR',fontSize=size,leading=size*1.2,wordWrap='CJK')
    headstyle=ParagraphStyle('Head',parent=cellstyle,fontName='TNR-Bold')
    data=[[Paragraph(esc(v),headstyle) for v in headers]]
    for row in rows:
        data.append([Paragraph(rich_text(v),cellstyle) for v in row])
    t=Table(data,colWidths=widths,repeatRows=1,hAlign='LEFT',splitByRow=1)
    cmds=[('BACKGROUND',(0,0),(-1,0),colors.HexColor('#E9ECEF')),('VALIGN',(0,0),(-1,-1),'TOP'),
          ('GRID',(0,0),(-1,-1),0.35,colors.HexColor('#D9D9D9')),('LEFTPADDING',(0,0),(-1,-1),5),
          ('RIGHTPADDING',(0,0),(-1,-1),5),('TOPPADDING',(0,0),(-1,-1),4),('BOTTOMPADDING',(0,0),(-1,-1),4)]
    if headers[0]=='No.':
        cmds += [('TOPPADDING',(0,0),(-1,-1),2.5),('BOTTOMPADDING',(0,0),(-1,-1),2.5)]
    t.setStyle(TableStyle(cmds));return t

logo_path=OUT/'assets/logo_ITSB.jpeg'
logo_w,logo_h=PILImage.open(logo_path).size
cover_logo=Image(str(logo_path),width=80*mm,height=80*mm*logo_h/logo_w)
cover_logo.hAlign='CENTER'
story=[]
story += [Spacer(1,20*mm),para('ANALISIS DAN OPTIMASI SISTEM\nBERDASARKAN STUDI KASUS','CoverT'),
          para('Teori Antrian, Shortest Path, dan Maximum Flow','CoverSmall'),
          Spacer(1,11*mm),para('Konteks Cikarang dan Pembanding Data Sekunder','CoverSmall'),
          Spacer(1,7*mm),cover_logo,Spacer(1,7*mm),para('TUGAS INDIVIDU','CoverSmall'),Spacer(1,6*mm),
          para(ID['nama'],'CoverT'),para('NIM '+ID['nim'],'CoverSmall'),Spacer(1,13*mm),
          para('Mata Kuliah: '+ID['mata_kuliah'],'CoverSmall'),para('Dosen pengampu: '+ID['dosen'],'CoverSmall'),
          Spacer(1,15*mm),para('PROGRAM STUDI '+ID['program_studi'].upper(),'CoverSmall'),
          para(ID['institusi'].upper(),'CoverSmall'),para(ID['tahun'],'CoverSmall'),Spacer(1,9*mm),
          PageBreak()]
md=['# Analisis dan Optimasi Sistem Berdasarkan Studi Kasus','','![Logo ITSB](assets/logo_ITSB.jpeg)','',
    f"**{ID['nama']} — NIM {ID['nim']}**",f"{ID['program_studi']}, {ID['institusi']}",
    f"Dosen: {ID['dosen']}",f"Status: {ID['status']}",'']
for block in B:
    typ=block[0]
    if typ=='p': story.append(para(block[1]));md += [md_links(block[1]),'']
    elif typ=='h': story.append(heading(block[1],block[2]));md += ['#'*block[2]+' '+block[1],'']
    elif typ=='chapter':
        story += [PageBreak(),heading(block[1]+'\n'+block[2],1)]
        md += ['# '+block[1]+' '+block[2],'']
    elif typ=='page': story.append(PageBreak())
    elif typ=='toc':
        story.append(para('DAFTAR ISI','H1T'))
        toc=TableOfContents();toc.levelStyles=[
          ParagraphStyle('TOC1',fontName='TNR-Bold',fontSize=10.5,leading=12,spaceBefore=4,leftIndent=0,firstLineIndent=0),
          ParagraphStyle('TOC2',fontName='TNR',fontSize=10,leading=11,spaceBefore=2,leftIndent=10,firstLineIndent=0)]
        story.append(toc);md += ['## Daftar isi','Daftar isi bernomor halaman tersedia pada PDF.','']
    elif typ=='table':
        _,title,headers,rows,widths,size=block
        story += [para(title,'TableCap'),make_table(headers,rows,widths,size),Spacer(1,5)]
        md += ['**'+title+'**','', '| '+' | '.join(headers)+' |', '| '+' | '.join(['---']*len(headers))+' |']
        for row in rows: md.append('| '+' | '.join(md_links(v).replace('|','/').replace('\n',' ') for v in row)+' |')
        md.append('')
        ref=code_reference(title)
        if ref: story.append(para(ref,'CaptionT'));md += [ref,'']
    elif typ in ('fig','eq'):
        if typ=='fig': _,path,caption,mh=block;path=ROOT/path
        else: _,name,caption=block;path=OUT/'assets/rumus'/f'{name}.png';mh=26
        w,hpx=PILImage.open(path).size
        maxw=WIDTH if typ=='fig' else WIDTH
        factor=min(maxw/w,mh*mm/hpx)
        im=Image(str(path),width=w*factor,height=hpx*factor);im.hAlign='CENTER'
        reference=code_reference(caption) if typ=='fig' else 'Kode rendering persamaan: Lampiran G.12.'
        cap=para(caption+(' '+reference if reference else ''),'CaptionT')
        story += [KeepTogether([Spacer(1,4),im,cap]),Spacer(1,4)]
        rel=Path(path).relative_to(ROOT).as_posix()
        md += [f'![{caption}](../{rel})','']
    elif typ in ('cell','output'):
        is_input=typ=='cell'; label=('In' if is_input else 'Out')+' ['+str(block[2])+']'
        cellstyle=ParagraphStyle('NotebookCode',fontName='Code',fontSize=8,leading=10,wordWrap='CJK')
        labelstyle=ParagraphStyle('NotebookLabel',fontName='Code',fontSize=9,leading=12,textColor=colors.HexColor('#245879' if is_input else '#875319'))
        rows=[[Paragraph(label,labelstyle)]]
        for line in block[1].splitlines():
            expanded=line.expandtabs(2)
            rows.append([Paragraph(html.escape(expanded).replace(' ','&#160;') or '&#160;',cellstyle)])
        t=Table(rows,colWidths=[WIDTH],repeatRows=1,hAlign='LEFT',splitByRow=1)
        t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,-1),colors.HexColor('#F2F5F8' if is_input else '#FFFFFF')),('BOX',(0,0),(-1,-1),0.5,colors.HexColor('#C8D1DC')),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,0),6),('BOTTOMPADDING',(0,0),(-1,0),6),('TOPPADDING',(0,1),(-1,-1),1),('BOTTOMPADDING',(0,1),(-1,-1),1)]))
        story += [t,Spacer(1,7)]
        md += ['**'+label+'**','',('```r' if is_input else '```text'),block[1],'```','']
    elif typ=='code':
        lines=[]
        for line in block[1].splitlines():
            wrapped=textwrap.wrap(line,width=80,replace_whitespace=False,drop_whitespace=False,
                                  subsequent_indent='    ',break_long_words=True,break_on_hyphens=False)
            lines += wrapped or ['']
        story.append(Preformatted('\n'.join(lines),styles['CodeT']))
        md += ['```r',block[1],'```','']
    elif typ=='ref':
        text,url=block[1:]
        value=esc(text)+(f' <link href="{html.escape(url,quote=True)}" color="#164B75">{esc(url)}</link>' if url else '')
        story.append(Paragraph(value,styles['RefT']));md += [text+(' '+url if url else ''),'']

(OUT/'Laporan_Operasi_Riset_Carol_Dupino_Pereira.md').write_text('\n'.join(md),encoding='utf-8')
pdf=OUT/'Laporan_Operasi_Riset_Carol_Dupino_Pereira_Revisi.pdf'
import sys
render_pdf=Path(sys.argv[1]) if len(sys.argv)>1 else pdf
Report(render_pdf).multiBuild(story)
manifest={'nama':ID['nama'],'nim':ID['nim'],'status':ID['status'],
 'PDF':str(pdf.relative_to(ROOT)),'chapters':6,'appendices':8,'github_data_documents':32,'github_R_scripts':20,'full_R_scripts':len(CODE_FILES),
 'checks':{'queue_reference_max_abs_error':max(float(v['selisih_absolut']) for v in qverify),
 'route_m':float(spverify[0]['jarak_m']),'flow_base':18,'flow_scenarios':[18,18,20,23],
 'sample_bank_rows':len(example)},'note':'Identitas terisi. Verifikasi/tanda tangan pribadi dan presentasi belum diselesaikan.'}
(OUT/'manifest_laporan.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False),encoding='utf-8')
print('PDF:',render_pdf)
print('Naskah Markdown:',OUT/'Laporan_Operasi_Riset_Carol_Dupino_Pereira.md')
