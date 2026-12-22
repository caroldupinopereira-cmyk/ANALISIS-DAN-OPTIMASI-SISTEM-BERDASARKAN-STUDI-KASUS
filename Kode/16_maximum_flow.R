# Maximum Flow pada skenario armada yang kapasitasnya seluruhnya asumsi perencanaan.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
source("Kode/lib/edmonds_karp.R")
# Uji penting: contoh kecil ini memaksa augmentasi kedua memakai arc balik C->A.
# Semua kapasitas satu unit uji; jaringan ini hanya pemeriksaan solver.
test <- data.frame(edge_id = c("SA", "SB", "AC", "AD", "BC", "CT", "DT"),
  dari = c("S", "S", "A", "A", "B", "C", "D"),
  ke = c("A", "B", "C", "D", "C", "T", "T"), kapasitas_unit_per_hari = 1)
test_result <- edmonds_karp(test, c("S", "A", "B", "C", "D", "T"))
stopifnot(test_result$value == 2, any(test_result$iterations$memakai_arc_balik))
assumptions <- read.csv("Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv")
nodes <- read.csv("Data/Referensi/Maximum_Flow/nodes_usulan.csv")
out <- "Hasil/Maximum_Flow"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
capacity <- function(a) {
  a$ritase_per_kendaraan_per_hari <- floor(a$jam_operasi_per_hari*60/a$siklus_pulang_pergi_menit)
  a$kapasitas_unit_per_hari <- a$kendaraan_dedicated*a$ritase_per_kendaraan_per_hari*a$unit_muatan_per_perjalanan
  a
}
scenarios <- list(dasar = assumptions)
z <- assumptions; z$kendaraan_dedicated[z$edge_id == "DT"] <- z$kendaraan_dedicated[z$edge_id == "DT"]+1
scenarios$tambah_1_kendaraan_DT <- z
z <- assumptions; z$kendaraan_dedicated[z$edge_id == "SA"] <- z$kendaraan_dedicated[z$edge_id == "SA"]+1
scenarios$tambah_1_kendaraan_SA <- z
z <- assumptions; ix <- z$edge_id %in% c("SA", "SB", "BD", "CT"); z$kendaraan_dedicated[ix] <- z$kendaraan_dedicated[ix]+1
scenarios$tambah_4_kendaraan_terkoordinasi <- z
results <- list(); summary <- list()
for (name in names(scenarios)) {
  e <- capacity(scenarios[[name]])
  r <- edmonds_karp(e, nodes$node)
  g <- igraph::graph_from_data_frame(e[c("dari", "ke", "kapasitas_unit_per_hari")],
                                    directed = TRUE, vertices = data.frame(name = nodes$node))
  ref <- igraph::max_flow(g, source = "S", target = "T", capacity = igraph::E(g)$kapasitas_unit_per_hari)$value
  cuts <- enumerasi_cut(e, nodes$node)
  stopifnot(abs(r$value-ref) < 1e-9, abs(r$value-min(cuts$kapasitas_cut)) < 1e-9)
  # Bukan hanya nilai aliran: semua arc asli harus memenuhi 0<=f<=c.
  stopifnot(all(r$final$aliran_unit_per_hari >= -1e-9),
            all(r$final$aliran_unit_per_hari <= r$final$kapasitas_unit_per_hari+1e-9))
  r$edges <- e; r$all_cuts <- cuts; results[[name]] <- r
  folder <- if (name == "dasar") out else file.path(out, "WhatIf", name)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  write.csv(e, file.path(folder, "kapasitas_input.csv"), row.names = FALSE)
  write.csv(r$iterations, file.path(folder, "iterasi_edmonds_karp.csv"), row.names = FALSE)
  write.csv(r$final, file.path(folder, "aliran_dan_residual.csv"), row.names = FALSE, na = "")
  write.csv(r$snapshots, file.path(folder, "residual_semua_iterasi.csv"), row.names = FALSE)
  write.csv(r$balance, file.path(folder, "keseimbangan_aliran.csv"), row.names = FALSE)
  write.csv(cuts, file.path(folder, "semua_cut.csv"), row.names = FALSE)
  write.csv(cuts[cuts$kapasitas_cut == min(cuts$kapasitas_cut), ], file.path(folder, "minimum_cut.csv"), row.names = FALSE)
  summary[[length(summary)+1]] <- data.frame(skenario = name,
    total_kendaraan = sum(e$kendaraan_dedicated), tambahan_kendaraan = sum(e$kendaraan_dedicated-assumptions$kendaraan_dedicated),
    maximum_flow_unit_per_hari = r$value, verifikasi_igraph = ref,
    minimum_cut = min(cuts$kapasitas_cut), jumlah_minimum_cut = sum(cuts$kapasitas_cut == min(cuts$kapasitas_cut)))
}
summary <- do.call(rbind, summary)
summary$tambahan_unit_per_hari <- summary$maximum_flow_unit_per_hari-summary$maximum_flow_unit_per_hari[1]
summary$kenaikan_persen <- summary$tambahan_unit_per_hari/summary$maximum_flow_unit_per_hari[1]*100
write.csv(summary, file.path(out, "ringkasan_whatif.csv"), row.names = FALSE)
saveRDS(list(results = results, summary = summary), file.path(out, "hasil_maximum_flow.rds"))
write.csv(data.frame(pemeriksaan = "Uji pembatalan aliran melalui arc balik", hasil = test_result$value,
                     harapan = 2, arc_balik_dipakai = any(test_result$iterations$memakai_arc_balik)),
          file.path(out, "verifikasi_arc_balik.csv"), row.names = FALSE)

base <- results$dasar
g <- igraph::graph_from_data_frame(base$edges[c("dari", "ke", "kapasitas_unit_per_hari")], directed = TRUE,
                                  vertices = data.frame(name = nodes$node))
layout <- matrix(c(0, 1.5, 1.5, 3.3, 3.3, 5, 1.5, 2.5, 0.5, 2.5, 0.5, 1.5), ncol = 2)
rownames(layout) <- c("S", "A", "B", "C", "D", "T")
png(file.path(out, "diagram_aliran_maksimum.png"), width = 1500, height = 1050, res = 150)
par(mar = c(4, 2, 4, 2))
endpoints <- igraph::ends(g, igraph::E(g), names = TRUE)
ix <- match(paste0(endpoints[, 1], endpoints[, 2]), base$final$edge_id)
cut_ids <- base$cut$edge_id
plot(g, layout = layout[igraph::V(g)$name, ], vertex.size = 30,
  vertex.label.cex = 1.3, vertex.label.color = "#16324f", vertex.frame.color = "#16324f",
  vertex.color = ifelse(igraph::V(g)$name %in% base$source_side, "#f8d8d2", "#edf3f8"),
  edge.label = paste0(base$final$aliran_unit_per_hari[ix], "/", base$final$kapasitas_unit_per_hari[ix]),
  edge.label.cex = 1.1, edge.arrow.size = 0.5,
  edge.color = ifelse(base$final$edge_id[ix] %in% cut_ids, "#bd3425", "#527d97"),
  edge.width = ifelse(base$final$edge_id[ix] %in% cut_ids, 3, 1.5),
  main = sprintf("Maximum Flow skenario armada: %g unit muatan/hari", base$value))
mtext("Label = aliran/kapasitas; merah = sisi minimum cut. Seluruh kapasitas dari asumsi perencanaan.", side = 1, line = 0.8, cex = 0.75)
mtext("Bukan kapasitas aktual jaringan jalan atau perusahaan di Cikarang.", side = 1, line = 2.3, cex = 0.75)
dev.off()

png(file.path(out, "tabel_iterasi_edmonds_karp.png"), width = 1800, height = 900, res = 150)
par(mar = c(5, 1, 4, 1)); plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, nrow(base$iterations)+3))
title("Edmonds-Karp: jalur augmentasi dan tambahan aliran")
x <- c(0.04, 0.28, 0.60, 0.79, 0.94); yhead <- nrow(base$iterations)+2
rect(0, yhead-0.45, 1, yhead+0.45, col = "#16324f", border = NA)
text(x, yhead, c("Iter.", "Jalur BFS", "Residual sebelum", "Tambahan", "Kumulatif"), col = "white", font = 2)
for (i in seq_len(nrow(base$iterations))) {
  y <- nrow(base$iterations)+1-i
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  row <- base$iterations[i, ]
  text(x, y, c(row$iterasi, row$jalur_augmentasi, row$residual_sebelum, row$tambahan_aliran, row$aliran_kumulatif), cex = 0.95)
}
mtext("Semua besaran aliran dalam unit muatan standar/hari. Tambahan = minimum residual sepanjang jalur.", side = 1, line = 1, cex = 0.8)
mtext("Setelah iterasi terakhir, BFS tidak lagi menemukan jalur S-T pada graf residual.", side = 1, line = 2.8, cex = 0.8)
dev.off()
png(file.path(out, "tabel_whatif.png"), width = 1800, height = 900, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 7))
title("What-if kapasitas armada dan aliran maksimum")
xx <- c(0.24, 0.57, 0.76, 0.93)
rect(0, 5.9, 1, 6.7, col = "#16324f", border = NA)
text(xx, 6.3, c("Skenario", "Total kendaraan", "Max flow/hari", "Kenaikan (%)"), col = "white", font = 2)
titles <- c("Dasar", "Tambah 1 kendaraan D-T", "Tambah 1 kendaraan S-A", "Tambah 1 di S-A, S-B, B-D, C-T")
for (i in seq_len(nrow(summary))) {
  y <- 5.3-(i-1)*1.1
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xx, y, c(titles[i], summary$total_kendaraan[i], summary$maximum_flow_unit_per_hari[i],
               sprintf("%.2f", summary$kenaikan_persen[i])), cex = 0.95)
}
mtext("Semua hasil merupakan skenario perencanaan. Muatan/hari bukan kapasitas aktual Cikarang.", side = 1, line = 1, cex = 0.8)
mtext("Kendaraan khusus tiap link; kapasitas dihitung ulang dari ritase dan muatan tetap.", side = 1, line = 2.7, cex = 0.8)
mtext("Verifikasi: Edmonds-Karp eksplisit, igraph max_flow, dan enumerasi seluruh cut.", side = 1, line = 4.3, cex = 0.75)
dev.off()
cat("Iterasi dasar:\n"); print(base$iterations, row.names = FALSE)
cat("Aliran dan residual:\n"); print(base$final[c("edge_id", "kapasitas_unit_per_hari", "aliran_unit_per_hari", "residual_maju", "residual_balik")], row.names = FALSE)
cat("Minimum cut:\n"); print(base$all_cuts[base$all_cuts$kapasitas_cut == base$value, ], row.names = FALSE)
cat("What-if:\n"); print(summary, row.names = FALSE)
