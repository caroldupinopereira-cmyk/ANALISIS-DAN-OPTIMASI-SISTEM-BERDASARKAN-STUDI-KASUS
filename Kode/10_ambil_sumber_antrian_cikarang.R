# Arsip sumber sekunder lokal; simpan URL yang benar-benar berhasil.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("curl", quietly = TRUE),
          requireNamespace("jsonlite", quietly = TRUE))
folder <- "Data/Referensi/Teori_Antrian/SPBU_Sempu_Jurong"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
dest <- file.path(folder, "Hoerunisa_Sukanta_2021.pdf")
urls <- c("https://ejournal.unis.ac.id/index.php/UNISTEK/article/download/1202/921",
          "https://scispace.com/pdf/penerapan-model-antrian-multi-channel-single-phase-pada-spbu-4njtnaybf8.pdf")
if (!file.exists(dest)) {
  errors <- character()
  for (url in urls) {
    tmp <- tempfile(tmpdir = folder, fileext = ".pdf")
    ok <- tryCatch({
      handle <- curl::new_handle(timeout = 60, connecttimeout = 15, followlocation = TRUE)
      response <- curl::curl_fetch_disk(url, tmp, handle = handle)
      stopifnot(response$status_code == 200)
      con <- file(tmp, "rb"); signature <- rawToChar(readBin(con, "raw", n = 5)); close(con)
      stopifnot(signature == "%PDF-")
      stopifnot(file.rename(tmp, dest))
      jsonlite::write_json(list(judul = "Penerapan Model Antrian Multi Channel-Single Phase pada SPBU Sempu Jurong Cikarang Utara",
        penulis = c("Ica Hoerunisa", "Sukanta"), tahun = 2021,
        doi = "10.33592/unistek.v8i1.1202", url_download = url,
        retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
        md5 = unname(tools::md5sum(dest))),
        file.path(folder, "metadata_sumber.json"), pretty = TRUE, auto_unbox = TRUE)
      TRUE
    }, error = function(e) { errors <<- c(errors, paste(url, conditionMessage(e))); FALSE })
    if (file.exists(tmp)) unlink(tmp)
    if (ok) break
  }
  if (!file.exists(dest)) stop(paste(errors, collapse = "\n"))
}
cat("Sumber PDF tersedia:", dest, "\n")

# Validasi arsip lokal dan tampilkan bukti ketersediaan sumber.
con <- file(dest, "rb"); signature <- rawToChar(readBin(con, "raw", n=5)); close(con)
stopifnot(signature == "%PDF-")
cat("Validasi format PDF:", signature, "\n")
cat("Ukuran berkas (byte):", file.info(dest)$size, "\n")
cat("MD5:", unname(tools::md5sum(dest)), "\n")
