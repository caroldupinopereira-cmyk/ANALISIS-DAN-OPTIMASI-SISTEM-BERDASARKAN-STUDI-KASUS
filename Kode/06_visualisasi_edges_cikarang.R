# Ringkasan jarak dua arah dan peta lintasan; bukan hasil Dijkstra A-H.
stopifnot(file.exists("Operasi_Riset.Rproj"))
folder <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
net <- readRDS(file.path(folder, "jaringan_koridor.rds"))
edges <- net$edges; sel <- net$nodes; tr <- net$trace
pairs <- read.csv(file.path(folder, "rancangan_koridor.csv"))$koridor
km <- function(id) {
  ix <- match(id, edges$edge_id)
  if (is.na(ix)) NA_real_ else edges$jarak_km[ix]
}
summary <- data.frame(koridor = paste(substr(pairs, 1, 1), substr(pairs, 2, 2), sep = "-"),
  arah_maju = paste(substr(pairs, 1, 1), "->", substr(pairs, 2, 2)),
  jarak_maju_km = vapply(pairs, km, numeric(1)),
  arah_balik = paste(substr(pairs, 2, 2), "->", substr(pairs, 1, 1)),
  jarak_balik_km = vapply(paste0(substr(pairs, 2, 2), substr(pairs, 1, 1)), km, numeric(1)))
write.csv(summary, file.path(hasil, "ringkasan_jarak_koridor.csv"), row.names = FALSE, na = "")

png(file.path(hasil, "tabel_jarak_koridor.png"), width = 1500, height = 1150, res = 150)
par(mar = c(6, 1, 4, 1))
plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 16))
title("Jarak koridor berarah - delapan titik Cikarang")
x <- c(0.08, 0.29, 0.48, 0.68, 0.89)
rect(0, 14.2, 1, 15.4, col = "#16324f", border = NA)
text(x, 14.8, c("Koridor", "Arah maju", "Jarak (km)", "Arah balik", "Jarak (km)"),
     col = "white", cex = 0.95, font = 2)
fmt <- function(z) ifelse(is.na(z), "--", sprintf("%.3f", z))
for (i in seq_len(nrow(summary))) {
  y <- 14-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(x, y, c(summary$koridor[i], summary$arah_maju[i], fmt(summary$jarak_maju_km[i]),
               summary$arah_balik[i], fmt(summary$jarak_balik_km[i])), cex = 1.05)
}
mtext("-- : tidak tersedia dalam saringan dan rancangan koridor ini; bukan bukti tidak ada jalan.",
      side = 1, line = 1, cex = 0.75)
mtext("Panjang geometri jalan OSM; angka tampilan dibulatkan. Perhitungan memakai nilai penuh.",
      side = 1, line = 2.5, cex = 0.75)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.",
      side = 1, line = 4, cex = 0.75)
dev.off()

png(file.path(hasil, "peta_koridor_studi.png"), width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
# Semua geometri koridor ditampilkan, termasuk jika memutar keluar kotak titik.
xlim <- range(c(tr$longitude_awal, tr$longitude_akhir)) + c(-0.002, 0.002)
ylim <- range(c(tr$latitude_awal, tr$latitude_akhir)) + c(-0.002, 0.002)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(sel$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = "Lintasan koridor studi - Jababeka, Cikarang")
segments(tr$longitude_awal, tr$latitude_awal, tr$longitude_akhir, tr$latitude_akhir,
         col = "#527d97", lwd = 1)
cols <- ifelse(sel$peran == "transit", "#2166ac", "#b2182b")
points(sel$longitude, sel$latitude, pch = 21, bg = cols, col = "white", cex = 1.7)
text(sel$longitude, sel$latitude, labels = sel$label, pos = 4, font = 2, cex = 1.1)
legend("bottomleft", legend = c("Asal / tujuan skenario", "Titik transit", "Geometri koridor (arah pada tabel Edges)"),
       col = c("#b2182b", "#2166ac", "#527d97"), pch = c(19, 19, NA),
       lty = c(NA, NA, 1), bg = "white", bty = "o", box.col = "#d0d7de", cex = 0.75)
mtext("Saringan akses konservatif | Belum menunjukkan rute optimum A-H", side = 1, line = 3.8, cex = 0.7)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026", side = 1, line = 5, cex = 0.65)
dev.off()
cat("Ringkasan CSV, tabel PNG, dan peta koridor disimpan.\n")
print(summary, row.names = FALSE)
