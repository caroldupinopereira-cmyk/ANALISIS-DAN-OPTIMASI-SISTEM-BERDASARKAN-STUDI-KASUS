# Log November 1999; sumber utama Technion, mirror publik bila server utama gagal.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("curl", quietly = TRUE), requireNamespace("jsonlite", quietly = TRUE))
folder <- "Data/Referensi/Teori_Antrian/Anonymous_Bank"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
jobs <- list(
  list(file = "november.txt", urls = c(
    "https://serveng.technion.ac.il/files/Homeworks/callcenterdata/november.txt",
    "https://raw.githubusercontent.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/main/data/november.txt")),
  list(file = "documentation.pdf", urls = c(
    "https://serveng.technion.ac.il/files/Homeworks/callcenterdata/documentation.pdf",
    "https://raw.githubusercontent.com/Rajesh-Nair/Call-centre-timeseries-data-analysis/main/data/documentation.pdf")))
metadata <- list()
for (job in jobs) {
  dest <- file.path(folder, job$file)
  if (file.exists(dest)) next
  for (url in job$urls) {
    tmp <- tempfile(tmpdir = folder)
    ok <- tryCatch({
      res <- curl::curl_fetch_disk(url, tmp, handle = curl::new_handle(timeout = 60, connecttimeout = 15, followlocation = TRUE))
      stopifnot(res$status_code == 200)
      if (grepl("pdf$", job$file)) {
        con <- file(tmp, "rb"); sig <- rawToChar(readBin(con, "raw", 5)); close(con)
        stopifnot(sig == "%PDF-")
      } else {
        first <- readLines(tmp, n = 3, warn = FALSE)
        stopifnot(length(first) >= 2, !any(grepl("<html|<!DOCTYPE", first, ignore.case = TRUE)))
      }
      stopifnot(file.rename(tmp, dest))
      metadata[[length(metadata)+1]] <- list(file = job$file, url_download = url,
        retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE), md5 = unname(tools::md5sum(dest)))
      TRUE
    }, error = function(e) { cat("Sumber belum berhasil:", url, "\n"); FALSE })
    if (file.exists(tmp)) unlink(tmp)
    if (ok) break
  }
  if (!file.exists(dest)) stop("Belum berhasil mengunduh ", job$file)
}
if (length(metadata)) jsonlite::write_json(metadata, file.path(folder, "metadata_unduhan.json"), pretty = TRUE, auto_unbox = TRUE)
cat("Log dan dokumentasi tersedia.\n")
# Tampilkan ringkasan berkas tanpa ID pelanggan atau nama petugas.
files <- file.path(folder, c("november.txt", "documentation.pdf"))
stopifnot(all(file.exists(files)))
cat("Arsip lokal tersedia; unduhan hanya dilakukan jika berkas belum ada.\n")
print(data.frame(berkas=basename(files), ukuran_byte=file.info(files)$size,
  md5=unname(tools::md5sum(files))), row.names=FALSE)
cat("Isi log mentah tidak ditampilkan karena memuat kolom identitas.\n")
