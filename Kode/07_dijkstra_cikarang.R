# Dijkstra eksplisit pada graf studi 8 titik, lalu pemeriksaan silang igraph.
# Input bobot meter presisi penuh. Pembulatan hanya untuk tampilan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
folder <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
edges <- read.csv(file.path(folder, "Edges_koridor.csv"), stringsAsFactors = FALSE)
nodes <- read.csv(file.path(folder, "Nodes_8_titik.csv"), stringsAsFactors = FALSE)
labels <- sort(nodes$label)
stopifnot(!anyDuplicated(edges$edge_id), all(is.finite(edges$jarak_m)),
          all(edges$jarak_m >= 0), all(c(edges$dari, edges$ke) %in% labels))
asal <- "A"; tujuan <- "H"
dist <- setNames(rep(Inf, length(labels)), labels)
prev <- setNames(rep(NA_character_, length(labels)), labels)
tetap <- setNames(rep(FALSE, length(labels)), labels)
dist[asal] <- 0
snapshots <- list(); predecessors <- list(); relax <- list(); settled_order <- character()
snapshot <- function(iterasi, dipilih) {
  row <- data.frame(iterasi = iterasi, dipilih = dipilih,
                    simpul_tetap = paste(settled_order, collapse = " "))
  for (v in labels) row[[paste0("d_", v, "_km")]] <- unname(dist[v])/1000
  snapshots[[length(snapshots)+1]] <<- row
  predecessors[[length(predecessors)+1]] <<- data.frame(iterasi = iterasi,
    simpul = labels, jarak_m = unname(dist), pendahulu = unname(prev), tetap = unname(tetap))
}
snapshot(0, "inisialisasi")
for (i in seq_along(labels)) {
  remaining <- labels[!tetap]
  if (!length(remaining)) break
  # labels diurutkan alfabet; which.min menyelesaikan seri secara deterministik.
  u <- remaining[which.min(dist[remaining])]
  if (!is.finite(dist[u])) break
  tetap[u] <- TRUE; settled_order <- c(settled_order, u)
  outgoing <- edges[edges$dari == u, ]
  if (nrow(outgoing) && u != tujuan) {
    outgoing <- outgoing[order(outgoing$ke), ]
    for (j in seq_len(nrow(outgoing))) {
      v <- outgoing$ke[j]
      if (tetap[v]) next
      old <- unname(dist[v])
      candidate <- unname(dist[u]) + outgoing$jarak_m[j]
      changed <- candidate < old
      if (changed) { dist[v] <- candidate; prev[v] <- u }
      relax[[length(relax)+1]] <- data.frame(iterasi = i, dari = u, ke = v,
        jarak_dari_m = unname(dist[u]), bobot_m = outgoing$jarak_m[j],
        jarak_lama_m = old, kandidat_m = candidate,
        diperbarui = changed, jarak_baru_m = unname(dist[v]))
    }
  }
  snapshot(i, u)
  if (u == tujuan) break  # H sudah permanen, optimum A-H sudah diketahui.
}
stopifnot(tetap[tujuan])
path <- tujuan
while (head(path, 1) != asal) {
  p <- prev[head(path, 1)]
  stopifnot(!is.na(p), !p %in% path)
  path <- c(unname(p), path)
}
edge_ids <- paste0(head(path, -1), tail(path, -1))
chosen <- edges[match(edge_ids, edges$edge_id), ]
stopifnot(!anyNA(chosen$edge_id), abs(sum(chosen$jarak_m)-dist[tujuan]) < 1e-6)

# Pemeriksaan silang memakai implementasi pustaka yang berbeda.
g <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                 vertices = data.frame(name = labels))
ref_distance <- as.numeric(igraph::distances(g, v = asal, to = tujuan,
                               mode = "out", weights = igraph::E(g)$jarak_m, algorithm = "dijkstra"))
ref_path <- igraph::as_ids(igraph::shortest_paths(g, from = asal, to = tujuan,
                                mode = "out", weights = igraph::E(g)$jarak_m)$vpath[[1]])
stopifnot(abs(ref_distance-dist[tujuan]) < 1e-6)
# Bellman-Ford menjadi pemeriksaan jarak tambahan pada graf kecil yang sama.
bellman <- as.numeric(igraph::distances(g, v = asal, to = tujuan,
                           mode = "out", weights = igraph::E(g)$jarak_m, algorithm = "bellman-ford"))
stopifnot(abs(bellman-dist[tujuan]) < 1e-6)
iter <- do.call(rbind, snapshots)
write.csv(iter, file.path(hasil, "iterasi_dijkstra.csv"), row.names = FALSE)
write.csv(do.call(rbind, predecessors), file.path(hasil, "status_pendahulu_dijkstra.csv"), row.names = FALSE, na = "")
write.csv(do.call(rbind, relax), file.path(hasil, "langkah_relaksasi_dijkstra.csv"), row.names = FALSE)
write.csv(chosen, file.path(hasil, "edges_rute_terpendek.csv"), row.names = FALSE, fileEncoding = "UTF-8")
verification <- data.frame(metode = c("Dijkstra eksplisit", "igraph Dijkstra", "igraph Bellman-Ford"),
                           jarak_m = c(unname(dist[tujuan]), ref_distance, bellman))
write.csv(verification, file.path(hasil, "verifikasi_dijkstra.csv"), row.names = FALSE)

# Jejak rute optimum harus tersambung setelah koridor digabungkan.
trace <- read.csv(file.path(folder, "jejak_segmen_edges.csv"),
                  colClasses = c(from = "character", to = "character", way_osm = "character"))
selected_trace <- do.call(rbind, lapply(edge_ids, function(id) {
  z <- trace[trace$edge_id == id, ]; z[order(z$urutan), ]
}))
stopifnot(all(head(selected_trace$to, -1) == tail(selected_trace$from, -1)),
          abs(sum(selected_trace$panjang_m)-dist[tujuan]) < 1e-6)
write.csv(selected_trace, file.path(hasil, "jejak_rute_terpendek.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Tabel iterasi untuk dibaca bersama panduan manual.
png(file.path(hasil, "tabel_iterasi_dijkstra.png"), width = 2000, height = 1050, res = 160)
par(mar = c(6, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(-1, nrow(iter)+1.5))
title("Iterasi Dijkstra A-H - jaringan studi Cikarang")
xs <- c(0.025, 0.11, seq(0.23, 0.96, length.out = length(labels)))
header_y <- nrow(iter)+0.7
rect(0, header_y-0.45, 1, header_y+0.45, col = "#16324f", border = NA)
text(xs, header_y, c("Iter.", "Dipilih", labels), col = "white", font = 2, cex = 0.9)
for (i in seq_len(nrow(iter))) {
  y <- nrow(iter)-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  vals <- unlist(iter[i, paste0("d_", labels, "_km")])
  cells <- ifelse(is.infinite(vals), "Inf", sprintf("%.3f", vals))
  text(xs, y, c(iter$iterasi[i], if (i == 1) "Awal" else iter$dipilih[i], cells), cex = 1)
}
mtext("Satuan km. Setiap baris: label jarak setelah simpul terpilih diproses; Inf = belum terjangkau.",
      side = 1, line = 1, cex = 0.75)
mtext("Angka tampilan dibulatkan; perhitungan memakai meter presisi penuh. Nilai sementara dapat berubah.",
      side = 1, line = 2.5, cex = 0.75)
mtext("Sumber bobot: geometri OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.",
      side = 1, line = 4, cex = 0.7)
dev.off()

# Peta lintasan jalan aktual dari koridor yang dipilih algoritma.
png(file.path(hasil, "peta_rute_terpendek.png"), width = 1500, height = 1700, res = 160)
par(mar = c(6, 4, 4, 1))
xlim <- range(c(trace$longitude_awal, trace$longitude_akhir)) + c(-0.002, 0.002)
ylim <- range(c(trace$latitude_awal, trace$latitude_akhir)) + c(-0.002, 0.002)
plot(NA, xlim = xlim, ylim = ylim, asp = 1/cos(mean(nodes$latitude)*pi/180),
     xlab = "Longitude (WGS84)", ylab = "Latitude (WGS84)",
     main = sprintf("Dijkstra: %s | %.3f km", paste(path, collapse = " - "), dist[tujuan]/1000))
segments(trace$longitude_awal, trace$latitude_awal, trace$longitude_akhir, trace$latitude_akhir,
         col = "#d7dee4", lwd = 0.7)
segments(selected_trace$longitude_awal, selected_trace$latitude_awal,
         selected_trace$longitude_akhir, selected_trace$latitude_akhir, col = "#d14936", lwd = 2.2)
points(nodes$longitude, nodes$latitude, pch = 21,
       bg = ifelse(nodes$label %in% path, "#d14936", "#2166ac"), col = "white", cex = 1.5)
text(nodes$longitude, nodes$latitude, nodes$label, pos = 4, font = 2)
# Penunjuk arah pada dua bagian lintasan untuk membantu membaca peta.
for (id in edge_ids) {
  z <- selected_trace[selected_trace$edge_id == id, ]; k <- max(1, floor(nrow(z)/2))
  arrows(z$longitude_awal[k], z$latitude_awal[k], z$longitude_akhir[k], z$latitude_akhir[k],
         length = 0.10, col = "#9c2718", lwd = 1.8)
}
legend("bottomleft", legend = c("Rute optimum jaringan studi", "Koridor lain", "Titik rute", "Titik lain"),
       col = c("#d14936", "#d7dee4", "#d14936", "#2166ac"),
       lty = c(1, 1, NA, NA), pch = c(NA, NA, 19, 19),
       bg = "white", box.col = "#d0d7de", cex = 0.75)
mtext("Optimum pada 23 koridor terpilih; bukan seluruh jaringan jalan Cikarang.", side = 1, line = 3.8, cex = 0.7)
mtext("Sumber: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026", side = 1, line = 5, cex = 0.65)
dev.off()

saveRDS(list(path = path, distance_m = unname(dist[tujuan]), chosen_edges = chosen,
             iterations = iter, relaxation = do.call(rbind, relax), verification = verification),
        file.path(hasil, "hasil_dijkstra.rds"))
cat("Urutan simpul permanen:", paste(settled_order, collapse = " -> "), "\n")
cat("Rute optimum:", paste(path, collapse = " -> "), "\n")
cat(sprintf("Jarak: %.9f km\n", dist[tujuan]/1000))
print(verification, row.names = FALSE)
cat("Rute igraph:", paste(ref_path, collapse = " -> "), "\n")
print(iter, row.names = FALSE)
