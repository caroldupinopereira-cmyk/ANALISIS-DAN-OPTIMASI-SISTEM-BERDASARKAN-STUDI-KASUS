# Unduh data sekunder publik OpenStreetMap melalui Overpass.
# Input: dua kueri tersimpan; output: JSON mentah dan metadata pengambilan.
# Jalankan dari root proyek. Tidak memasang paket dan tidak menghitung rute.
stopifnot(file.exists("Operasi_Riset.Rproj"))
if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Paket jsonlite diperlukan.")
if (!requireNamespace("curl", quietly = TRUE)) stop("Paket curl diperlukan untuk POST.")
folder <- "Data/Referensi/Cikarang"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
options(timeout = 120)
endpoint <- Sys.getenv("OVERPASS_ENDPOINT", "https://overpass-api.de/api/interpreter")
jobs <- c("01_kandidat_lokasi", "02_jaringan_jalan")
for (job in jobs) {
  query_path <- file.path(folder, paste0(job, ".overpassql"))
  output <- file.path(folder, paste0(job, ".json"))
  if (file.exists(output)) {
    cat("File sudah tersedia; unduhan tidak diulang:", output, "\n")
    next
  }
  query <- paste(readLines(query_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  temp <- tempfile(fileext = ".json", tmpdir = folder)
  cat("Mengambil:", job, "\n")
  mulai <- format(Sys.time(), tz = "UTC", usetz = TRUE)
  tryCatch({
    diagnostic <- file.path(folder, paste0(job, "_respons_gagal.txt"))
    cached <- if (file.exists(diagnostic)) tryCatch(
      jsonlite::fromJSON(diagnostic, simplifyVector = FALSE), error = function(e) NULL
    ) else NULL
    recovered <- !is.null(cached$elements) && length(cached$elements) > 0 && is.null(cached$remark)
    if (recovered) {
      # Gunakan kembali respons UTF-8 yang utuh; tidak perlu unduhan ulang.
      file.copy(diagnostic, temp, overwrite = TRUE)
      mulai <- NA_character_
      retrieved <- format(file.info(diagnostic)$mtime, tz = "UTC", usetz = TRUE)
      cat("Menggunakan respons unduhan tersimpan yang berhasil diperiksa.\n")
    } else {
    handle <- curl::new_handle()
    curl::handle_setopt(handle, postfields = paste0("data=", curl::curl_escape(query)),
                        timeout = 120, connecttimeout = 20)
    curl::handle_setheaders(handle, "Content-Type" = "application/x-www-form-urlencoded")
    response <- curl::curl_fetch_disk(endpoint, temp, handle = handle)
    if (response$status_code != 200) stop(paste("HTTP", response$status_code))
    retrieved <- format(Sys.time(), tz = "UTC", usetz = TRUE)
    }
    # Baca langsung sebagai UTF-8 agar tidak mengikuti encoding Windows.
    raw <- tryCatch(jsonlite::fromJSON(temp, simplifyVector = FALSE), error = function(e) {
      file.copy(temp, diagnostic, overwrite = TRUE)
      stop(paste("Respons tidak dapat dibaca sebagai JSON; lihat", diagnostic))
    })
    if (!is.null(raw$remark)) stop(paste("Overpass:", raw$remark))
    if (is.null(raw$elements) || length(raw$elements) == 0) stop("Data kosong.")
    if (!file.rename(temp, output)) stop("Gagal menyimpan JSON mentah.")
    meta <- list(sumber = "OpenStreetMap contributors via Overpass API",
      lisensi = "ODbL 1.0", endpoint = endpoint, query_file = query_path,
      bbox_south_west_north_east = c(-6.34, 107.10, -6.26, 107.19),
      cakupan = "Kotak eksplorasi sekitar Jababeka; bukan batas administratif Cikarang",
      request_started_utc = mulai,
      retrieved_utc = retrieved, recovered_from_saved_response = recovered,
      osm_base = raw$osm3s$timestamp_osm_base,
      elements = length(raw$elements), query_md5 = unname(tools::md5sum(query_path)),
      data_md5 = unname(tools::md5sum(output)))
    jsonlite::write_json(meta, file.path(folder, paste0(job, "_metadata.json")),
                         pretty = TRUE, auto_unbox = TRUE)
    cat("Tersimpan:", output, "-", length(raw$elements), "elemen\n")
  }, error = function(e) {
    if (file.exists(temp)) unlink(temp)
    stop(paste("Gagal mengambil", job, ":", conditionMessage(e)), call. = FALSE)
  })
}
