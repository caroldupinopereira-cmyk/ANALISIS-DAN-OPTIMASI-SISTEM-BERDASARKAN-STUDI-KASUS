# Lampiran empiris penelitian bank di Ogun State, Nigeria; bukan data Cikarang.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("curl", quietly = TRUE),
          requireNamespace("jsonlite", quietly = TRUE))
folder <- "Data/Referensi/Teori_Antrian/Bank_Ogun_Nigeria"
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
urls <- c("https://ars.els-cdn.com/content/image/1-s2.0-S2352340918306073-mmc2.zip",
          "https://pmc.ncbi.nlm.nih.gov/articles/instance/5997939/bin/mmc2.zip")
dest <- file.path(folder, "lampiran_asli.zip")
if (!file.exists(dest)) {
  for (url in urls) {
  tmp <- tempfile(tmpdir = folder)
  response <- curl::curl_fetch_disk(url, tmp, handle = curl::new_handle(timeout = 90, connecttimeout = 20, followlocation = TRUE))
  con <- file(tmp, "rb"); sig <- readBin(con, "raw", 2); close(con)
  if (response$status_code != 200 || !identical(sig, charToRaw("PK"))) {
    file.rename(tmp, file.path(folder, "respons_gagal.txt"))
    next
  }
  stopifnot(file.rename(tmp, dest))
  jsonlite::write_json(list(judul = "Survey dataset on analysis of queues in some selected banks in Ogun State, Nigeria",
    penulis_utama = "Sheila A Bishop", tahun = 2018, doi = "10.1016/j.dib.2018.05.101",
    sumber_artikel = "https://pmc.ncbi.nlm.nih.gov/articles/PMC5997939/", url_download = url,
    lisensi = "CC BY 4.0", retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
    md5 = unname(tools::md5sum(dest))), file.path(folder, "metadata_sumber.json"), pretty = TRUE, auto_unbox = TRUE)
  break
  }
  if (!file.exists(dest)) stop("Belum berhasil memperoleh ZIP lampiran dari server publik.")
}
# Inventaris dahulu; ekstraksi isi dilakukan setelah nama berkas diperiksa.
inventory <- unzip(dest, list = TRUE)
write.csv(inventory, file.path(folder, "inventaris_lampiran.csv"), row.names = FALSE)
print(inventory)
