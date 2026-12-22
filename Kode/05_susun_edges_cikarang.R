# Susun bobot koridor delapan titik dari panjang segmen jalan OSM.
# Skenario: kendaraan roda empat ringan, bukan truk kontainer.
# Model konservatif: jalan terbatas/bersyarat/barrier dan semua way yang
# terkait relasi restriction dikeluarkan, bukan diabaikan atau diizinkan.
# Hasil optimum kelak berlaku pada jaringan koridor terpilih ini saja.
stopifnot(file.exists("Operasi_Riset.Rproj"))
stopifnot(requireNamespace("jsonlite", quietly = TRUE), requireNamespace("igraph", quietly = TRUE))
out <- "Data/Olahan/Cikarang"
hasil <- "Hasil/Shortest_Path"
d <- jsonlite::fromJSON("Data/Referensi/Cikarang/02_jaringan_jalan.json", simplifyVector = FALSE)
sel <- read.csv(file.path(out, "Nodes_8_titik.csv"), colClasses = "character", check.names = FALSE)
sel$latitude <- as.numeric(sel$latitude); sel$longitude <- as.numeric(sel$longitude)
tag <- function(x, k) if (is.null(x$tags[[k]])) "" else as.character(x$tags[[k]])
nodes <- Filter(function(x) x$type == "node", d$elements)
co <- data.frame(id = vapply(nodes, function(x) as.character(x$id), character(1)),
  latitude = vapply(nodes, function(x) x$lat, numeric(1)),
  longitude = vapply(nodes, function(x) x$lon, numeric(1)))
rownames(co) <- co$id
classes <- c("primary", "primary_link", "secondary", "secondary_link", "tertiary",
             "tertiary_link", "unclassified", "residential", "living_street")
access_keys <- c("access", "vehicle", "motor_vehicle", "motorcar")
allowed <- c("", "yes", "permissive", "designated")
reason_tags <- function(x) {
  reason <- character()
  for (key in access_keys) if (!tag(x, key) %in% allowed)
    reason <- c(reason, paste0(key, "=", tag(x, key)))
  keys <- names(x$tags)
  conditional <- keys[grepl("conditional", keys) & grepl("access|vehicle|motor|oneway", keys)]
  physical <- keys[grepl("^(maxweight|maxaxleload|maxheight|maxwidth|maxlength)(:|$)", keys)]
  if (length(conditional)) reason <- c(reason, paste0("bersyarat:", paste(conditional, collapse = ",")))
  if (length(physical)) reason <- c(reason, paste0("batas_fisik:", paste(physical, collapse = ",")))
  reason
}
blocked_nodes <- vapply(Filter(function(x) nzchar(tag(x, "barrier")) &&
                                !tag(x, "barrier") %in% c("no", "entrance") ||
                                length(reason_tags(x)) > 0, nodes),
                       function(x) as.character(x$id), character(1))
relations <- Filter(function(x) x$type == "relation" && tag(x, "type") == "restriction", d$elements)
restriction_ways <- unique(unlist(lapply(relations, function(r)
  vapply(Filter(function(m) m$type == "way", r$members), function(m) as.character(m$ref), character(1)))))
audit_rel <- do.call(rbind, lapply(relations, function(r) data.frame(
  relation_osm = as.character(r$id), restriction = tag(r, "restriction"),
  way_dikeluarkan = paste(vapply(Filter(function(m) m$type == "way", r$members),
    function(m) as.character(m$ref), character(1)), collapse = " | "),
  tindakan = "keluarkan_semua_way_terkait_secara_konservatif")))
write.csv(audit_rel, file.path(out, "audit_restriction.csv"), row.names = FALSE)
allways <- Filter(function(x) x$type == "way" && nzchar(tag(x, "highway")), d$elements)
audit <- do.call(rbind, lapply(allways, function(w) {
  reasons <- reason_tags(w)
  if (!tag(w, "highway") %in% classes) reasons <- c(reasons, "kelas_di_luar_skenario")
  if (as.character(w$id) %in% restriction_ways) reasons <- c(reasons, "terkait_relasi_restriction")
  if (tag(w, "area") == "yes") reasons <- c(reasons, "area_bukan_garis_jalan")
  if (!tag(w, "oneway") %in% c("", "yes", "true", "1", "no", "false", "0", "-1"))
    reasons <- c(reasons, "oneway_tidak_didukung")
  data.frame(way_osm = as.character(w$id), nama = tag(w, "name"),
    highway = tag(w, "highway"), dipakai = !length(reasons),
    alasan = paste(reasons, collapse = " | "))
}))
write.csv(audit, file.path(out, "audit_saringan_jalan.csv"), row.names = FALSE, fileEncoding = "UTF-8")
ways <- allways[audit$dipakai]

# Haversine di setiap pasangan node berturutan, R bumi rerata IUGG 6371008.8 m.
# Ini pendekatan bola, bukan jarak elipsoid survei; bukan garis lurus fasilitas.
haversine <- function(lat1, lon1, lat2, lon2) {
  rad <- pi / 180
  a <- sin((lat2-lat1)*rad/2)^2 + cos(lat1*rad)*cos(lat2*rad)*sin((lon2-lon1)*rad/2)^2
  2 * 6371008.8 * atan2(sqrt(pmin(1, pmax(0, a))), sqrt(pmax(0, 1-a)))
}
arcs <- do.call(rbind, lapply(ways, function(w) {
  ids <- as.character(unlist(w$nodes))
  if (length(ids) < 2) return(NULL)
  from <- head(ids, -1); to <- tail(ids, -1)
  ix <- match(from, co$id); iy <- match(to, co$id)
  stopifnot(!anyNA(ix), !anyNA(iy))
  e <- data.frame(from = from, to = to, way_osm = as.character(w$id),
    nama_jalan = tag(w, "name"),
    panjang_m = haversine(co$latitude[ix], co$longitude[ix], co$latitude[iy], co$longitude[iy]))
  # Jangan izinkan lintasan masuk/keluar node dengan pembatas yang belum dinilai.
  e <- e[!e$from %in% blocked_nodes & !e$to %in% blocked_nodes & e$from != e$to, ]
  reverse <- e; reverse$from <- e$to; reverse$to <- e$from
  one <- tag(w, "oneway")
  if (one == "-1") return(reverse)
  if (one %in% c("yes", "true", "1") ||
      (one == "" && tag(w, "junction") == "roundabout")) return(e)
  rbind(e, reverse)
}))
rownames(arcs) <- NULL
stopifnot(nrow(arcs) > 0, all(is.finite(arcs$panjang_m)), all(arcs$panjang_m >= 0),
          !any(arcs$from %in% blocked_nodes | arcs$to %in% blocked_nodes),
          !any(arcs$way_osm %in% restriction_ways))
arcs$arc_id <- paste0("arc_", seq_len(nrow(arcs)))
g <- igraph::graph_from_data_frame(arcs[c("from", "to", "panjang_m", "arc_id")], directed = TRUE)
stopifnot(all(sel$node_osm %in% igraph::V(g)$name))
comp <- igraph::components(g, mode = "strong")$membership
if (length(unique(comp[sel$node_osm])) != 1)
  stop("Titik tidak lagi satu komponen setelah penyaringan. Tinjau titik sebelum melanjutkan.")

# Koridor studi dipilih eksplisit agar graf delapan titik dapat ditelusuri manual.
# Tidak mengklaim semua jalan Cikarang terwakili atau seluruh alternatif tercakup.
pairs <- c("AB", "AF", "BC", "BE", "BF", "CD", "CE", "DE", "DG", "EF", "FG", "FH", "GH")
pair_table <- data.frame(koridor = pairs, alasan = c(
  "Utara menuju simpang tengah", "Alternatif utara menuju koridor timur",
  "Penghubung simpang kawasan barat-tengah", "Penghubung simpang tengah ke industri utara",
  "Alternatif tengah menuju Niaga", "Koridor Jababeka menuju Kalimalang",
  "Alternatif kawasan barat menuju industri utara", "Alternatif Kalimalang menuju industri utara",
  "Alternatif koridor barat menuju selatan", "Penghubung industri utara menuju Niaga",
  "Koridor tengah menuju Kalimalang selatan", "Alternatif tengah menuju tujuan timur",
  "Penghubung selatan menuju tujuan"))
write.csv(pair_table, file.path(out, "rancangan_koridor.csv"), row.names = FALSE)
edges <- list(); traces <- list(); unavailable <- list()
for (pair in pairs) {
  for (direction in c(pair, paste0(substr(pair, 2, 2), substr(pair, 1, 1)))) {
    a <- substr(direction, 1, 1); b <- substr(direction, 2, 2)
    s <- sel$node_osm[sel$label == a]; t <- sel$node_osm[sel$label == b]
    # Edge tidak boleh diam-diam melewati salah satu dari enam titik lainnya.
    forbidden <- sel$node_osm[!sel$label %in% c(a, b)]
    subg <- igraph::delete_vertices(g, igraph::V(g)[name %in% forbidden])
    path <- suppressWarnings(igraph::shortest_paths(subg, from = s, to = t,
      weights = igraph::E(subg)$panjang_m, mode = "out", output = "epath")$epath[[1]])
    if (!length(path)) {
      unavailable[[length(unavailable)+1]] <- data.frame(dari = a, ke = b, alasan = "tidak_terjangkau_tanpa_titik_lain")
      next
    }
    ids <- igraph::edge_attr(subg, "arc_id", index = path)
    route <- arcs[match(ids, arcs$arc_id), ]
    stopifnot(route$from[1] == s, tail(route$to, 1) == t,
      all(head(route$to, -1) == tail(route$from, -1)),
      !any(c(route$from, route$to) %in% forbidden))
    distance <- sum(route$panjang_m)
    sa <- sel[sel$label == a, ]; sb <- sel[sel$label == b, ]
    lower <- haversine(sa$latitude, sa$longitude, sb$latitude, sb$longitude)
    stopifnot(distance + 1e-5 >= lower)
    edges[[length(edges)+1]] <- data.frame(edge_id = direction, dari = a, ke = b,
      jarak_m = distance, jarak_km = distance/1000, jumlah_segmen = nrow(route),
      nama_jalan = paste(unique(route$nama_jalan[nzchar(route$nama_jalan)]), collapse = " | "),
      model = "koridor_berarah_saringan_konservatif")
    route$edge_id <- direction; route$urutan <- seq_len(nrow(route))
    route$latitude_awal <- co[route$from, "latitude"]
    route$longitude_awal <- co[route$from, "longitude"]
    route$latitude_akhir <- co[route$to, "latitude"]
    route$longitude_akhir <- co[route$to, "longitude"]
    traces[[length(traces)+1]] <- route
  }
}
edges <- do.call(rbind, edges); trace <- do.call(rbind, traces)
stopifnot(!is.null(edges), !anyDuplicated(edges$edge_id))
totals <- tapply(trace$panjang_m, trace$edge_id, sum)
stopifnot(all(abs(edges$jarak_m - totals[edges$edge_id]) < 1e-6))
macro <- igraph::graph_from_data_frame(edges[c("dari", "ke", "jarak_m")], directed = TRUE,
                                     vertices = data.frame(name = sel$label))
stopifnot(igraph::is_connected(macro, mode = "strong"))
write.csv(edges, file.path(out, "Edges_koridor.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(trace, file.path(out, "jejak_segmen_edges.csv"), row.names = FALSE, fileEncoding = "UTF-8")
saveRDS(list(nodes = sel, edges = edges, trace = trace, arcs = arcs, coords = co,
             model = "koridor_berarah_saringan_konservatif"), file.path(out, "jaringan_koridor.rds"))
if (length(unavailable)) write.csv(do.call(rbind, unavailable), file.path(out, "koridor_tidak_tersedia.csv"), row.names = FALSE)
summary <- data.frame(pemeriksaan = c("Way mentah", "Way lolos saringan", "Node dibatasi",
  "Relasi restriction ditangani dengan eksklusi", "Arc jalan setelah saringan", "Titik studi",
  "Koridor berarah tersedia", "Koridor berarah tidak tersedia", "Komponen kuat graf delapan titik"),
  jumlah = c(nrow(audit), sum(audit$dipakai), length(blocked_nodes), length(relations),
             nrow(arcs), nrow(sel), nrow(edges), length(unavailable), igraph::components(macro, mode = "strong")$no))
write.csv(summary, file.path(hasil, "audit_edges.csv"), row.names = FALSE)
cat("Hasil penyusunan Edges:\n"); print(summary, row.names = FALSE)
print(edges[c("edge_id", "dari", "ke", "jarak_km")], row.names = FALSE)
cat("Jarak tersimpan tanpa pembulatan. Dijkstra A-H pada graf delapan titik belum dijalankan.\n")
