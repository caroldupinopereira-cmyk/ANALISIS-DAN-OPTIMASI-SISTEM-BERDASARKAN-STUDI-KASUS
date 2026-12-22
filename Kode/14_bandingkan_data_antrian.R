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
