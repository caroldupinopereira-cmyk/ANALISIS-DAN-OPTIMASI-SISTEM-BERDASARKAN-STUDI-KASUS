# Bandingkan rute dan uji perubahan pada jaringan studi yang sama.
# Dua skenario hipotetis: koridor FH tidak tersedia, dan satu segmen fisik ditutup.
# Penutupan fisik memicu penghitungan ulang SEMUA bobot koridor dari arc jalan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
input <- "Data/Olahan/Cikarang"
out <- "Hasil/Shortest_Path/Alternatif_WhatIf"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
net <- readRDS(file.path(input, "jaringan_koridor.rds"))
nodes <- net$nodes; edges <- net$edges; traces <- net$trace
labels <- sort(nodes$label)

# Dijkstra dengan rekaman iterasi, berlaku juga jika H tidak terjangkau.
solve <- function(e, scenario) {
  d <- setNames(rep(Inf, length(labels)), labels); d["A"] <- 0
  p <- setNames(rep(NA_character_, length(labels)), labels)
  fixed <- setNames(rep(FALSE, length(labels)), labels)
  log <- list(); order <- character()
  snap <- function(k, u) {
    r <- data.frame(skenario = scenario, iterasi = k, dipilih = u)
    for (v in labels) r[[v]] <- unname(d[v])/1000
    log[[length(log)+1]] <<- r
  }
  snap(0, "awal")
  for (i in seq_along(labels)) {
    rem <- labels[!fixed]
    if (!length(rem)) break
    u <- rem[which.min(d[rem])]
    if (!is.finite(d[u])) break
    fixed[u] <- TRUE; order <- c(order, u)
    if (u != "H") for (j in which(e$dari == u)) {
      v <- e$ke[j]
      if (!fixed[v] && d[u]+e$jarak_m[j] < d[v]) {
        d[v] <- d[u]+e$jarak_m[j]; p[v] <- u
      }
    }
    snap(i, u)
    if (u == "H") break
  }
  path <- character()
  if (is.finite(d["H"])) {
    path <- "H"
    while (head(path, 1) != "A") {
      pred <- unname(p[head(path, 1)])
      stopifnot(!is.na(pred), !pred %in% path)
      path <- c(pred, path)
    }
  }
  g <- igraph::graph_from_data_frame(e[c("dari", "ke", "jarak_m")], directed = TRUE,
                                    vertices = data.frame(name = labels))
  ref <- as.numeric(igraph::distances(g, v = "A", to = "H", mode = "out",
                                    weights = igraph::E(g)$jarak_m, algorithm = "dijkstra"))
  stopifnot((is.infinite(ref) && is.infinite(d["H"])) || abs(ref-d["H"]) < 1e-6)
  list(path = path, distance_m = unname(d["H"]), log = do.call(rbind, log), ref_m = ref)
}
base <- solve(edges, "dasar")
stopifnot(abs(base$distance_m-readRDS("Hasil/Shortest_Path/hasil_dijkstra.rds")$distance_m) < 1e-6)

# Enumerasi seluruh lintasan sederhana, tanpa mengulang simpul, pada graf 8 titik.
g <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                  vertices = data.frame(name = labels))
simple <- igraph::all_simple_paths(g, from = "A", to = "H", mode = "out")
routes <- do.call(rbind, lapply(simple, function(p) {
  path <- igraph::as_ids(p)
  ids <- paste0(head(path, -1), tail(path, -1))
  ix <- match(ids, edges$edge_id)
  stopifnot(!anyNA(ix))
  data.frame(rute = paste(path, collapse = " -> "), edge_ids = paste(ids, collapse = " | "),
    jarak_m = sum(edges$jarak_m[ix]), jumlah_koridor = length(ids))
}))
routes <- routes[order(routes$jarak_m, routes$rute), ]; rownames(routes) <- NULL
stopifnot(nrow(routes) >= 2, abs(routes$jarak_m[1]-base$distance_m) < 1e-6)
routes$peringkat <- seq_len(nrow(routes))
routes$jarak_km <- routes$jarak_m/1000
routes$tambahan_km_vs_optimum <- (routes$jarak_m-base$distance_m)/1000
routes$tambahan_persen_vs_optimum <- (routes$jarak_m/base$distance_m-1)*100
write.csv(routes, file.path(out, "semua_rute_sederhana.csv"), row.names = FALSE)
write.csv(head(routes, 5), file.path(out, "lima_rute_terpendek.csv"), row.names = FALSE)
comparison <- routes[1:2, ]
comparison$peran <- c("optimum", "pembanding_terpendek_selain_optimum")
comparison$penghematan_optimum_km <- (routes$jarak_m[2]-base$distance_m)/1000
comparison$penghematan_optimum_persen_dari_pembanding <-
  (routes$jarak_m[2]-base$distance_m)/routes$jarak_m[2]*100
write.csv(comparison, file.path(out, "perbandingan_rute.csv"), row.names = FALSE)

# What-if 1: hanya edge abstrak F->H tidak tersedia; edge H->F tetap ada.
# Ini bukan penutupan seluruh jalan atau seluruh way OSM.
macro_edges <- edges[edges$edge_id != "FH", ]
macro <- solve(macro_edges, "koridor_FH_tidak_tersedia")
write.csv(macro_edges, file.path(out, "Edges_tanpa_FH.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# What-if 2: segmen tengah lintasan FH ditutup untuk kedua arah pada pasangan node.
# Penentuan tengah memakai setengah PANJANG lintasan, bukan memilih dampak terbesar.
fh <- traces[traces$edge_id == "FH", ]; fh <- fh[order(fh$urutan), ]
k <- which(cumsum(fh$panjang_m) >= sum(fh$panjang_m)/2)[1]
closed <- fh[k, ]
a <- as.character(closed$from); b <- as.character(closed$to)
arcs <- net$arcs
remove <- (arcs$from == a & arcs$to == b) | (arcs$from == b & arcs$to == a)
stopifnot(any(remove))
road_arcs <- arcs[!remove, ]
stopifnot(!any((road_arcs$from == a & road_arcs$to == b) | (road_arcs$from == b & road_arcs$to == a)))
write.csv(closed, file.path(out, "segmen_fisik_ditutup.csv"), row.names = FALSE, fileEncoding = "UTF-8")
affected <- sort(unique(traces$edge_id[(traces$from == a & traces$to == b) |
                                     (traces$from == b & traces$to == a)]))
write.csv(data.frame(edge_id = affected), file.path(out, "koridor_terdampak_segmen.csv"), row.names = FALSE)
rg <- igraph::graph_from_data_frame(road_arcs[c("from", "to", "panjang_m", "arc_id")], directed = TRUE)
pairs <- read.csv(file.path(input, "rancangan_koridor.csv"))$koridor
new_edges <- list(); new_traces <- list(); inaccessible <- list()
for (pair in pairs) for (dir in c(pair, paste0(substr(pair, 2, 2), substr(pair, 1, 1)))) {
  u <- substr(dir, 1, 1); v <- substr(dir, 2, 2)
  s <- nodes$node_osm[nodes$label == u]; t <- nodes$node_osm[nodes$label == v]
  forbidden <- nodes$node_osm[!nodes$label %in% c(u, v)]
  subg <- igraph::delete_vertices(rg, intersect(igraph::V(rg)$name, forbidden))
  if (!all(c(s, t) %in% igraph::V(subg)$name)) {
    inaccessible[[length(inaccessible)+1]] <- data.frame(edge_id = dir)
    next
  }
  ep <- suppressWarnings(igraph::shortest_paths(subg, from = s, to = t, mode = "out",
              weights = igraph::E(subg)$panjang_m, output = "epath")$epath[[1]])
  if (!length(ep)) {
    inaccessible[[length(inaccessible)+1]] <- data.frame(edge_id = dir)
    next
  }
  ids <- igraph::edge_attr(subg, "arc_id", index = ep)
  z <- road_arcs[match(ids, road_arcs$arc_id), ]
  stopifnot(z$from[1] == s, tail(z$to, 1) == t,
            all(head(z$to, -1) == tail(z$from, -1)),
            !any(c(z$from, z$to) %in% forbidden))
  distance <- sum(z$panjang_m)
  old <- edges$jarak_m[match(dir, edges$edge_id)]
  # Menghapus arc tidak boleh menciptakan jarak yang lebih pendek.
  if (!is.na(old)) stopifnot(distance >= old-1e-6)
  new_edges[[length(new_edges)+1]] <- data.frame(edge_id = dir, dari = u, ke = v,
    jarak_m = distance, jarak_km = distance/1000, jumlah_segmen = nrow(z))
  z$edge_id <- dir; z$urutan <- seq_len(nrow(z))
  z$latitude_awal <- net$coords[z$from, "latitude"]
  z$longitude_awal <- net$coords[z$from, "longitude"]
  z$latitude_akhir <- net$coords[z$to, "latitude"]
  z$longitude_akhir <- net$coords[z$to, "longitude"]
  new_traces[[length(new_traces)+1]] <- z
}
new_edges <- do.call(rbind, new_edges); new_trace <- do.call(rbind, new_traces)
stopifnot(!any((new_trace$from == a & new_trace$to == b) | (new_trace$from == b & new_trace$to == a)))
physical <- solve(new_edges, "satu_segmen_fisik_ditutup")
write.csv(new_edges, file.path(out, "Edges_setelah_penutupan_fisik.csv"), row.names = FALSE)
write.csv(new_trace, file.path(out, "jejak_koridor_setelah_penutupan_fisik.csv"), row.names = FALSE, fileEncoding = "UTF-8")
if (length(inaccessible)) write.csv(do.call(rbind, inaccessible), file.path(out, "koridor_tidak_tersedia_setelah_penutupan.csv"), row.names = FALSE)
changes <- merge(edges[c("edge_id", "jarak_m")], new_edges[c("edge_id", "jarak_m")], by = "edge_id", all = TRUE,
                 suffixes = c("_dasar", "_baru"))
changes$perubahan_m <- changes$jarak_m_baru-changes$jarak_m_dasar
write.csv(changes, file.path(out, "perubahan_bobot_koridor.csv"), row.names = FALSE)

results <- list(dasar = base, koridor_FH_tidak_tersedia = macro,
                satu_segmen_fisik_ditutup = physical)
scenario_summary <- do.call(rbind, lapply(names(results), function(name) {
  r <- results[[name]]
  data.frame(skenario = name, rute = paste(r$path, collapse = " -> "),
    jarak_km = r$distance_m/1000, tambahan_km = (r$distance_m-base$distance_m)/1000,
    tambahan_persen = (r$distance_m/base$distance_m-1)*100,
    verifikasi_igraph_km = r$ref_m/1000)
}))
stopifnot(macro$distance_m >= base$distance_m-1e-6, physical$distance_m >= base$distance_m-1e-6)
write.csv(scenario_summary, file.path(out, "ringkasan_whatif.csv"), row.names = FALSE)
write.csv(do.call(rbind, lapply(results, function(x) x$log)), file.path(out, "iterasi_dijkstra_skenario.csv"), row.names = FALSE)
saveRDS(list(routes = routes, comparison = comparison, scenarios = scenario_summary,
             closed = closed, affected = affected, results = results), file.path(out, "hasil_alternatif_whatif.rds"))

# Grafik jarak rute dasar dan alternatif, memakai km dari tabel presisi penuh.
png(file.path(out, "perbandingan_rute.png"), width = 1900, height = 1050, res = 150)
par(mar = c(6, 15, 4, 2))
top <- head(routes, 5)
pos <- barplot(rev(top$jarak_km), names.arg = rev(top$rute), horiz = TRUE,
  las = 1, col = rev(c("#2166ac", rep("#b9c9d5", nrow(top)-1))),
  xlim = c(0, max(top$jarak_km)*1.18), xlab = "Jarak (km)",
  main = "Rute optimum dan alternatif pada jaringan studi")
text(rev(top$jarak_km), pos, labels = sprintf(" %.3f km", rev(top$jarak_km)), pos = 4, cex = 0.85)
mtext("Lintasan tanpa pengulangan simpul A-H; bukan seluruh pilihan jalan Cikarang.", side = 1, line = 4.8, cex = 0.75)
dev.off()

png(file.path(out, "tabel_whatif.png"), width = 1800, height = 850, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 5))
title("What-if penutupan pada jaringan studi Cikarang")
xs <- c(0.19, 0.51, 0.73, 0.91)
rect(0, 3.9, 1, 4.7, col = "#16324f", border = NA)
text(xs, 4.3, c("Kondisi", "Rute optimum", "Jarak (km)", "Kenaikan (%)"), col = "white", font = 2)
titles <- c("Dasar", "Koridor F->H tidak tersedia", "Satu segmen fisik ditutup")
for (i in seq_len(nrow(scenario_summary))) {
  y <- 3.5-(i-1)*1.1
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xs, y, c(titles[i], scenario_summary$rute[i], sprintf("%.3f", scenario_summary$jarak_km[i]),
               sprintf("%.2f", scenario_summary$tambahan_persen[i])), cex = 1.05)
}
mtext("Kedua penutupan adalah skenario hipotetis, bukan informasi penutupan jalan aktual.", side = 1, line = 1, cex = 0.8)
mtext("Penutupan fisik: bobot seluruh koridor dihitung ulang. Persentase dibandingkan kondisi dasar.", side = 1, line = 2.6, cex = 0.8)
mtext("Sumber geometri: OpenStreetMap contributors (ODbL), snapshot 22 Desember 2026.", side = 1, line = 4.2, cex = 0.75)
dev.off()
cat("Jumlah lintasan sederhana:", nrow(routes), "\n")
print(head(routes[c("peringkat", "rute", "jarak_km")], 5), row.names = FALSE)
cat("Penghematan terhadap pembanding (%):", comparison$penghematan_optimum_persen_dari_pembanding[1], "\n")
print(scenario_summary, row.names = FALSE)
cat("Segmen ditutup:", a, "<->", b, "; way", closed$way_osm, ";", closed$nama_jalan, "\n")
cat("Koridor awal yang memakai segmen itu:", paste(affected, collapse = ", "), "\n")
