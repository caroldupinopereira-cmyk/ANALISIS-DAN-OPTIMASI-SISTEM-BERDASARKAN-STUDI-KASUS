# Pemilihan 8 titik jalan untuk studi rute sekunder, bukan klaim rute komersial.
# Audit arah jalan awal; belum memperhitungkan larangan belok/akses bersyarat.
stopifnot(file.exists("Operasi_Riset.Rproj"))
stopifnot(requireNamespace("jsonlite", quietly = TRUE), requireNamespace("igraph", quietly = TRUE))
raw <- jsonlite::fromJSON("Data/Referensi/Cikarang/02_jaringan_jalan.json", simplifyVector = FALSE)
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
all_nodes <- Filter(function(x) x$type == "node", raw$elements)
coords <- data.frame(id = vapply(all_nodes, function(x) as.character(x$id), character(1)),
                     lat = vapply(all_nodes, function(x) x$lat, numeric(1)),
                     lon = vapply(all_nodes, function(x) x$lon, numeric(1)))
classes <- c("primary", "primary_link", "secondary", "secondary_link", "tertiary",
             "tertiary_link", "unclassified", "residential", "living_street")
# Saringan awal konservatif: keluarkan akses eksplisit no/private dan jalan servis.
# Ini bukan mesin routing legal lengkap, dan bukan bukti izin akses lapangan.
ways <- Filter(function(x) x$type == "way" && tag(x, "highway") %in% classes &&
                 !any(vapply(c("access", "vehicle", "motor_vehicle", "motorcar"),
                             function(k) tag(x, k) %in% c("no", "private"), logical(1))), raw$elements)
arcs <- do.call(rbind, lapply(ways, function(w) {
  ids <- as.character(unlist(w$nodes))
  if (length(ids) < 2) return(NULL)
  e <- data.frame(from = head(ids, -1), to = tail(ids, -1))
  one <- tag(w, "oneway")
  if (one == "-1") return(data.frame(from = e$to, to = e$from))
  if (one %in% c("yes", "true", "1") ||
      (one == "" && tag(w, "junction") == "roundabout")) return(e)
  rbind(e, data.frame(from = e$to, to = e$from))
}))
g <- igraph::graph_from_data_frame(arcs, directed = TRUE)
selected <- data.frame(
  label = LETTERS[1:8],
  node_osm = c("4987743803", "1285642696", "1995413272", "1995532414",
               "1766017868", "1994925860", "6310218508", "4881067022"),
  nama = c("Titik jalan sekitar Cikarang Dry Port",
           "Simpang Raya Cibarusah - Industri Pasir Gombong",
           "Simpang Jababeka Raya - Jababeka IV",
           "Simpang Inspeksi Kalimalang - Jababeka IV",
           "Simpang Industri Utara 1 - Industri Utara 2",
           "Simpang Industri Selatan - Niaga Raya",
           "Simpang Kali Malang Jababeka - Tarum Barat 1",
           "Titik Cikarang Baru Raya sekitar objek Kao"),
  peran = c("asal_skenario", rep("transit", 6), "tujuan_skenario"),
  alasan = c("Kedekatan spasial dengan objek logistik; bukan gerbang terverifikasi",
             "Simpang koridor kawasan industri",
             "Percabangan koridor Jababeka",
             "Penghubung koridor Kalimalang dan Jababeka",
             "Percabangan jalan industri",
             "Penghubung jalan industri dan koridor Niaga",
             "Percabangan koridor selatan kawasan",
             "Jalan luar dekat objek warehouse Kao; bukan gerbang terverifikasi"),
  stringsAsFactors = FALSE)
idx <- match(selected$node_osm, coords$id)
stopifnot(!anyNA(idx), all(selected$node_osm %in% igraph::V(g)$name))
selected$latitude <- coords$lat[idx]
selected$longitude <- coords$lon[idx]
selected$sumber_url <- paste0("https://www.openstreetmap.org/node/", selected$node_osm)
comp <- igraph::components(g, mode = "strong")$membership
selected$komponen_berarah_awal <- unname(comp[selected$node_osm])
stopifnot(length(unique(selected$komponen_berarah_awal)) == 1,
          !anyDuplicated(selected$node_osm))
# Catat nama way yang benar-benar memakai node tersebut; bukan nama simpang resmi.
selected$nama_jalan_osm <- vapply(selected$node_osm, function(n) {
  names <- vapply(Filter(function(w) n %in% as.character(unlist(w$nodes)), ways),
                  function(w) tag(w, "name"), character(1))
  paste(sort(unique(names[nzchar(names)])), collapse = " | ")
}, character(1))
selected$status <- "titik_studi_akses_dan_larangan_belok_belum_final"
dir.create("Data/Olahan/Cikarang", recursive = TRUE, showWarnings = FALSE)
write.csv(selected, "Data/Olahan/Cikarang/Nodes_8_titik.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Peta posisi saja: garis jalan dari geometri OSM, bukan edge/rute pilihan.
png("Hasil/Shortest_Path/peta_8_titik.png", width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
xlim <- range(selected$longitude) + c(-0.006, 0.006)
ylim <- range(selected$latitude) + c(-0.004, 0.004)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(selected$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = "Delapan titik studi jalan - Jababeka, Cikarang")
for (w in ways) {
  ix <- match(as.character(unlist(w$nodes)), coords$id)
  xx <- coords$lon[ix]; yy <- coords$lat[ix]
  if (any(xx >= xlim[1] & xx <= xlim[2] & yy >= ylim[1] & yy <= ylim[2]))
    lines(xx, yy, col = "#a9b7c5", lwd = 0.8)
}
colors <- ifelse(selected$peran == "transit", "#2166ac", "#b2182b")
points(selected$longitude, selected$latitude, pch = 21, bg = colors, col = "white", cex = 1.8)
text(selected$longitude, selected$latitude, labels = selected$label, pos = 4, cex = 1.1, font = 2)
legend("bottomleft", legend = c("Asal / tujuan skenario", "Simpang transit", "Jalan OSM (saringan awal)"),
       col = c("#b2182b", "#2166ac", "#a9b7c5"), pch = c(19, 19, NA),
       lty = c(NA, NA, 1), bty = "n", cex = 0.8)
mtext("Sumber: OpenStreetMap contributors, ODbL | Snapshot 22 Desember 2026", side = 1, line = 4.7, cex = 0.65)
dev.off()
cat("8 titik tersimpan. Seluruhnya dalam satu komponen berarah pada audit awal.\n")
print(selected[c("label", "nama", "latitude", "longitude")], row.names = FALSE)
cat("Peta menunjukkan posisi; belum memuat rute, jarak, atau hasil Dijkstra.\n")
