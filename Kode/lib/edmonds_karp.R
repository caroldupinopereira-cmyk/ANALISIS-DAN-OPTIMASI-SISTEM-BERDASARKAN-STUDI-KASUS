# Edmonds-Karp: BFS pada graf residual, dengan jejak augmentasi.
# Implementasi ini untuk graf tanpa sisi paralel/antiparalel, seperti rancangan DAG tugas.
edmonds_karp <- function(edges, vertices, source = "S", sink = "T") {
  stopifnot(source != sink, all(c(source, sink) %in% vertices),
            all(c(edges$dari, edges$ke) %in% vertices),
            all(is.finite(edges$kapasitas_unit_per_hari)), all(edges$kapasitas_unit_per_hari >= 0),
            !any(edges$dari == edges$ke))
  vertices <- sort(vertices)
  keys <- paste(edges$dari, edges$ke)
  stopifnot(!anyDuplicated(keys), !any(paste(edges$ke, edges$dari) %in% keys))
  C <- matrix(0, length(vertices), length(vertices), dimnames = list(vertices, vertices))
  for (i in seq_len(nrow(edges))) C[edges$dari[i], edges$ke[i]] <- edges$kapasitas_unit_per_hari[i]
  F <- C*0 # F adalah aliran netto antisimetri; reverse dapat bernilai negatif.
  bfs <- function(R) {
    parent <- setNames(rep(NA_character_, length(vertices)), vertices)
    visited <- setNames(rep(FALSE, length(vertices)), vertices)
    visited[source] <- TRUE; queue <- source; front <- 1L
    while (front <= length(queue)) {
      u <- queue[front]; front <- front+1L
      for (v in vertices[R[u, ] > 1e-10 & !visited]) {
        visited[v] <- TRUE; parent[v] <- u; queue <- c(queue, v)
        if (v == sink) return(list(parent = parent, visited = visited))
      }
    }
    list(parent = parent, visited = visited)
  }
  snapshots <- list(); steps <- list(); value <- 0
  record <- function(k) {
    z <- edges[c("edge_id", "dari", "ke", "kapasitas_unit_per_hari")]
    z$iterasi <- k
    z$aliran_unit_per_hari <- vapply(seq_len(nrow(z)), function(i) F[z$dari[i], z$ke[i]], numeric(1))
    z$residual_maju <- z$kapasitas_unit_per_hari-z$aliran_unit_per_hari
    z$residual_balik <- z$aliran_unit_per_hari
    snapshots[[length(snapshots)+1]] <<- z
  }
  record(0)
  repeat {
    R <- C-F
    search <- bfs(R)
    if (is.na(search$parent[sink])) break
    path <- sink
    while (head(path, 1) != source) path <- c(unname(search$parent[head(path, 1)]), path)
    from <- head(path, -1); to <- tail(path, -1)
    residuals <- vapply(seq_along(from), function(i) R[from[i], to[i]], numeric(1))
    delta <- min(residuals)
    stopifnot(delta > 0)
    original <- paste(from, to) %in% keys
    for (i in seq_along(from)) {
      F[from[i], to[i]] <- F[from[i], to[i]]+delta
      F[to[i], from[i]] <- F[to[i], from[i]]-delta
    }
    value <- value+delta
    steps[[length(steps)+1]] <- data.frame(iterasi = length(steps)+1,
      jalur_augmentasi = paste(path, collapse = " -> "),
      residual_sebelum = paste(residuals, collapse = " | "),
      tambahan_aliran = delta, aliran_kumulatif = value,
      memakai_arc_balik = any(!original))
    # Pemeriksaan feasibility dilakukan setelah setiap augmentasi.
    stopifnot(all(C-F >= -1e-9), all(abs(F+t(F)) < 1e-9),
      abs(sum(F[source, ])-value) < 1e-9, abs(sum(F[sink, ])+value) < 1e-9,
      all(abs(rowSums(F)[setdiff(vertices, c(source, sink))]) < 1e-9))
    record(length(steps))
  }
  # BFS akhir tidak menemukan sink; visited menyatakan sisi source minimum cut.
  side <- names(search$visited)[search$visited]
  cut <- edges[edges$dari %in% side & !edges$ke %in% side, ]
  cut_value <- sum(cut$kapasitas_unit_per_hari)
  stopifnot(!sink %in% side, abs(value-cut_value) < 1e-9)
  final <- snapshots[[length(snapshots)]]
  final$utilisasi_link <- ifelse(final$kapasitas_unit_per_hari > 0,
                                final$aliran_unit_per_hari/final$kapasitas_unit_per_hari, NA_real_)
  final$jenuh <- abs(final$residual_maju) < 1e-9
  balance <- data.frame(node = vertices, aliran_netto_keluar = unname(rowSums(F)),
    peran = ifelse(vertices == source, "source", ifelse(vertices == sink, "sink", "intermediate")))
  list(value = value, iterations = if (length(steps)) do.call(rbind, steps) else data.frame(),
       snapshots = do.call(rbind, snapshots), final = final, balance = balance,
       source_side = side, sink_side = setdiff(vertices, side), cut = cut, cut_value = cut_value)
}

# Pemeriksaan independen: enumerasi seluruh source-sink cut pada graf kecil.
enumerasi_cut <- function(edges, vertices, source = "S", sink = "T") {
  middle <- setdiff(vertices, c(source, sink))
  stopifnot(length(middle) <= 15)
  masks <- expand.grid(rep(list(c(FALSE, TRUE)), length(middle)))
  do.call(rbind, lapply(seq_len(nrow(masks)), function(i) {
    side <- c(source, middle[as.logical(unlist(masks[i, ]))])
    cut <- edges[edges$dari %in% side & !edges$ke %in% side, ]
    data.frame(sisi_source = paste(sort(side), collapse = " | "),
      sisi_sink = paste(sort(setdiff(vertices, side)), collapse = " | "),
      edge_cut = paste(cut$edge_id, collapse = " | "),
      kapasitas_cut = sum(cut$kapasitas_unit_per_hari))
  }))
}
