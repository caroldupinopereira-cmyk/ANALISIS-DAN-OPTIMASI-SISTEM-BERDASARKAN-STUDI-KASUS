# Inventaris hasil unduhan Cikarang; belum memilih Nodes final atau menghitung rute.
stopifnot(file.exists("Operasi_Riset.Rproj"))
if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Paket jsonlite diperlukan.")
folder <- "Data/Referensi/Cikarang"
jobs <- c("01_kandidat_lokasi", "02_jaringan_jalan")
files <- file.path(folder, paste0(jobs, ".json"))
if (!all(file.exists(files))) stop("JSON Cikarang belum lengkap. Jalankan skrip 02 atau ekspor raw data dari Overpass Turbo.")
read_osm <- function(f) {
  d <- jsonlite::fromJSON(f, simplifyVector = FALSE)
  if (!is.null(d$remark) || is.null(d$elements) || !length(d$elements)) stop("Respons Overpass gagal/kosong: ", f)
  d
}
poi <- read_osm(files[1])
roads <- read_osm(files[2])
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
candidates <- do.call(rbind, lapply(poi$elements, function(x) {
  lat <- if (x$type == "node") x$lat else x$center$lat
  lon <- if (x$type == "node") x$lon else x$center$lon
  data.frame(id_osm = paste(x$type, x$id, sep = "/"),
    nama = tag(x, "name"), operator = tag(x, "operator"),
    latitude = if (is.null(lat)) NA_real_ else lat,
    longitude = if (is.null(lon)) NA_real_ else lon,
    jenis_koordinat = if (x$type == "node") "node" else "bbox_center_bukan_pintu_masuk",
    building = tag(x, "building"), industrial = tag(x, "industrial"),
    landuse = tag(x, "landuse"), man_made = tag(x, "man_made"),
    office = tag(x, "office"), shop = tag(x, "shop"),
    sumber_url = paste0("https://www.openstreetmap.org/", x$type, "/", x$id),
    status = "kandidat_belum_diverifikasi", stringsAsFactors = FALSE)
}))
stopifnot(!anyDuplicated(candidates$id_osm), all(is.finite(candidates$latitude)),
          all(is.finite(candidates$longitude)))
roadways <- Filter(function(x) x$type == "way" && nzchar(tag(x, "highway")), roads$elements)
nodes <- Filter(function(x) x$type == "node", roads$elements)
node_ids <- vapply(nodes, function(x) as.character(x$id), character(1))
refs <- unique(unlist(lapply(roadways, function(x) as.character(unlist(x$nodes)))))
missing <- setdiff(refs, node_ids)
stopifnot(length(roadways) > 0, length(missing) == 0)
road_table <- do.call(rbind, lapply(roadways, function(x) {
  data.frame(id_osm = paste0("way/", x$id), nama = tag(x, "name"),
    highway = tag(x, "highway"), oneway = tag(x, "oneway"),
    junction = tag(x, "junction"), access = tag(x, "access"),
    motor_vehicle = tag(x, "motor_vehicle"), hgv = tag(x, "hgv"),
    jumlah_node = length(x$nodes), stringsAsFactors = FALSE)
}))
dir.create("Data/Olahan/Cikarang", recursive = TRUE, showWarnings = FALSE)
write.csv(candidates, "Data/Olahan/Cikarang/kandidat_lokasi.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
write.csv(road_table, "Data/Olahan/Cikarang/inventaris_jalan.csv", row.names = FALSE, fileEncoding = "UTF-8")
summary <- data.frame(pemeriksaan = c("Kandidat objek", "Kandidat bernama", "Way jalan", "Node geometri", "Referensi node hilang", "Relasi restriction"),
  jumlah = c(nrow(candidates), sum(nzchar(candidates$nama)), nrow(road_table),
    length(nodes), length(missing), sum(vapply(roads$elements,
      function(x) x$type == "relation" && tag(x, "type") == "restriction", logical(1)))))
write.csv(summary, "Hasil/Shortest_Path/audit_cikarang.csv", row.names = FALSE)
print(summary, row.names = FALSE)
cat("Nama kandidat (maksimum 20):\n")
print(head(candidates$nama[nzchar(candidates$nama)], 20))
cat("Kandidat belum merupakan 6-10 titik final. Jarak dan rute belum dihitung.\n")
