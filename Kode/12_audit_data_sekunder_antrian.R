# Audit dua sumber empiris. Workbook asli tidak diubah.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("readxl", quietly = TRUE))
source("Kode/lib/antrian_mmc.R")
out <- "Hasil/Teori_Antrian/Data_Sekunder"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
local_file <- "Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong/kedatangan_interval.csv"
local <- read.csv(local_file)
stopifnot(nrow(local) == 9, sum(local$jumlah_kendaraan) == 434,
          all(local$durasi_jam == 1), !anyDuplicated(local[c("tanggal", "mulai", "selesai")]))
periods <- aggregate(cbind(jumlah_kendaraan, durasi_jam) ~ mulai + selesai, local, sum)
periods$lambda_per_jam <- periods$jumlah_kendaraan/periods$durasi_jam
periods$angka_tabel_2_sumber <- c(138, 150, 146)[match(periods$mulai, c("07:00", "16:00", "19:00"))]
periods$rasio_tabel_2_vs_laju <- periods$angka_tabel_2_sumber/periods$lambda_per_jam
write.csv(periods, file.path(out, "audit_laju_cikarang.csv"), row.names = FALSE)
lambda <- sum(local$jumlah_kendaraan)/sum(local$durasi_jam)
local_models <- do.call(rbind, lapply(1:2, function(c) antrian_mmc(lambda, 3600/45, c)))
local_models$catatan <- "proyeksi_model_dengan_mu_SOP_bukan_durasi_observasi"
write.csv(local_models, file.path(out, "proyeksi_SOP_cikarang.csv"), row.names = FALSE)

folder <- "Data/Referensi/Teori_Antrian/Bank_Ogun_Nigeria"
archive <- file.path(folder, "lampiran_asli.zip")
entries <- unzip(archive, list = TRUE)$Name
files <- entries[grepl("\\.xlsx$", entries)]
stopifnot(length(files) == 12, !any(grepl("(^/|^[A-Za-z]:|(^|/)\\.\\.(/|$)|\\\\)", files)))
exdir <- file.path(folder, "Asli")
dir.create(exdir, recursive = TRUE, showWarnings = FALSE)
unzip(archive, files = files, exdir = exdir, overwrite = FALSE)
all_rows <- list(); inventory <- list()
for (f in files) {
  path <- file.path(exdir, f)
  bank <- if (grepl("FIRST", f)) "Bank_1" else if (grepl("SECOND", f)) "Bank_2" else "Bank_3"
  week <- as.integer(sub(".*WEEK ([0-9]+).*", "\\1", f))
  sheets <- readxl::excel_sheets(path)
  for (j in seq_along(sheets)) {
    dat <- as.data.frame(readxl::read_excel(path, sheet = sheets[j], range = readxl::cell_cols("A:E"),
                                          col_types = rep("numeric", 5), .name_repair = "minimal"))
    stopifnot(ncol(dat) == 5)
    original_names <- names(dat)
    names(dat) <- c("nomor_asli", "arrival_asli", "tunggu_menit", "layanan_menit", "total_menit")
    source_row <- seq_len(nrow(dat))+1L
    keep <- !is.na(dat$nomor_asli)
    dat <- dat[keep, ]; source_row <- source_row[keep]
    dat$bank <- bank; dat$minggu <- week; dat$hari_urut <- j
    dat$berkas_sumber <- f; dat$sheet_sumber <- sheets[j]; dat$baris_excel <- source_row
    all_rows[[length(all_rows)+1]] <- dat
    inventory[[length(inventory)+1]] <- data.frame(bank = bank, minggu = week,
      hari_urut = j, sheet = sheets[j], jumlah_baris = nrow(dat),
      header_asli = paste(original_names, collapse = " | "),
      arrival_min = min(dat$arrival_asli, na.rm = TRUE), arrival_max = max(dat$arrival_asli, na.rm = TRUE),
      selisih_X3_X1_X2_maks = max(abs(dat$total_menit-dat$tunggu_menit-dat$layanan_menit), na.rm = TRUE))
  }
}
raw <- do.call(rbind, all_rows); inv <- do.call(rbind, inventory)
dir.create("Data/Olahan/Teori_Antrian", recursive = TRUE, showWarnings = FALSE)
write.csv(raw, "Data/Olahan/Teori_Antrian/bank_nigeria_baris_asli.csv", row.names = FALSE, na = "")
write.csv(inv, file.path(out, "inventaris_workbook_nigeria.csv"), row.names = FALSE)
diagnostics <- data.frame(pemeriksaan = c("Baris individu", "Workbook", "Sheet", "Nilai waktu hilang",
  "Durasi negatif", "Durasi layanan nol", "X3 tidak sama X1+X2", "Arrival fraksi tidak cocok format jam.menit"),
  jumlah = c(nrow(raw), length(files), nrow(inv),
    sum(!complete.cases(raw[c("arrival_asli", "tunggu_menit", "layanan_menit", "total_menit")])),
    sum(raw$tunggu_menit < 0 | raw$layanan_menit < 0, na.rm = TRUE), sum(raw$layanan_menit == 0, na.rm = TRUE),
    sum(abs(raw$total_menit-raw$tunggu_menit-raw$layanan_menit) > 1e-8, na.rm = TRUE),
    sum(round((raw$arrival_asli-floor(raw$arrival_asli))*100) >= 60, na.rm = TRUE)))
write.csv(diagnostics, file.path(out, "audit_nigeria.csv"), row.names = FALSE)
cat("Lokal: 434 kendaraan / 9 jam =", lambda, "kendaraan/jam\n")
print(periods, row.names = FALSE)
print(diagnostics, row.names = FALSE)
print(head(inv, 8), row.names = FALSE)
cat("Contoh arrival asli:\n"); print(head(unique(raw$arrival_asli), 40))
