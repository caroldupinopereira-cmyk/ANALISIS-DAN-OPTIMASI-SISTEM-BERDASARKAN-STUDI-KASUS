# Jalankan dari direktori utama proyek, misalnya setelah membuka .Rproj.
# Pemeriksaan ini tidak menghitung atau mengubah data tugas.
if (!file.exists("Operasi_Riset.Rproj")) {
  stop("Buka proyek Operasi_Riset.Rproj atau arahkan working directory ke folder utama.")
}

folder_hasil <- file.path("Hasil", "Pemeriksaan")
dir.create(folder_hasil, recursive = TRUE, showWarnings = FALSE)

# Catat versi R, sistem operasi, dan paket yang tersedia tanpa instalasi.
writeLines(capture.output(sessionInfo()),
           file.path(folder_hasil, "session_info.txt"))
paket <- c("jsonlite", "sf", "igraph", "ggplot2", "readr", "dplyr")
status <- data.frame(
  paket = paket,
  tersedia = vapply(paket, requireNamespace, logical(1), quietly = TRUE)
)
write.csv(status, file.path(folder_hasil, "status_paket.csv"), row.names = FALSE)

cat("Versi:", R.version.string, "\n")
cat("Working directory:", getwd(), "\n")
print(status, row.names = FALSE)
cat("Pemeriksaan selesai. Status paket dan informasi sesi tersimpan di",
    folder_hasil, "\n")
