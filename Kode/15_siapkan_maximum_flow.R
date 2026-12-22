# Rancangan kapasitas untuk ditinjau, bukan observasi atau kapasitas jalan Cikarang.
# Pada tahap ini belum menjalankan Edmonds-Karp atau mengklaim maximum flow.
stopifnot(file.exists("Operasi_Riset.Rproj"), requireNamespace("igraph", quietly = TRUE))
input <- read.csv("Data/Referensi/Maximum_Flow/asumsi_armada_usulan.csv")
nodes <- read.csv("Data/Referensi/Maximum_Flow/nodes_usulan.csv")
stopifnot(!anyDuplicated(input$edge_id), all(input$kendaraan_dedicated > 0),
          all(input$siklus_pulang_pergi_menit > 0), all(input$unit_muatan_per_perjalanan > 0),
          all(c(input$dari, input$ke) %in% nodes$node))
input$menit_operasi_per_hari <- input$jam_operasi_per_hari*60
input$ritase_per_kendaraan_per_hari <- floor(input$menit_operasi_per_hari/input$siklus_pulang_pergi_menit)
input$kapasitas_unit_per_hari <- input$kendaraan_dedicated * input$ritase_per_kendaraan_per_hari * input$unit_muatan_per_perjalanan
input$satuan <- "unit_muatan_standar_per_hari"
stopifnot(all(input$kapasitas_unit_per_hari >= 0),
          all(input$ritase_per_kendaraan_per_hari*input$siklus_pulang_pergi_menit <= input$menit_operasi_per_hari))
dir.create("Data/Olahan/Maximum_Flow", recursive = TRUE, showWarnings = FALSE)
dir.create("Hasil/Maximum_Flow", recursive = TRUE, showWarnings = FALSE)
write.csv(input, "Data/Olahan/Maximum_Flow/kapasitas_usulan.csv", row.names = FALSE)
g <- igraph::graph_from_data_frame(input[c("dari", "ke", "kapasitas_unit_per_hari")],
                                  directed = TRUE, vertices = data.frame(name = nodes$node))
stopifnot(igraph::is_dag(g), length(igraph::subcomponent(g, "S", mode = "out")) == nrow(nodes))
layout <- matrix(c(0, 1.5, 1.5, 3.3, 3.3, 5, 1.5, 2.5, 0.5, 2.5, 0.5, 1.5), ncol = 2)
rownames(layout) <- c("S", "A", "B", "C", "D", "T")
png("Hasil/Maximum_Flow/diagram_jaringan_usulan.png", width = 1500, height = 1050, res = 150)
par(mar = c(4, 2, 4, 2))
plot(g, layout = layout[igraph::V(g)$name, ], vertex.size = 30,
     vertex.label.cex = 1.3, vertex.label.color = "#16324f", vertex.color = "#edf3f8",
     vertex.frame.color = "#16324f", edge.color = "#527d97", edge.arrow.size = 0.5,
     edge.label = igraph::E(g)$kapasitas_unit_per_hari, edge.label.cex = 1.1,
     main = "Usulan jaringan perencanaan distribusi - Maximum Flow")
mtext("Angka = unit muatan standar/hari, diturunkan dari asumsi armada dan siklus.", side = 1, line = 0.8, cex = 0.8)
mtext("Bukan jaringan jalan terukur atau kapasitas aktual perusahaan Cikarang.", side = 1, line = 2.3, cex = 0.75)
dev.off()
cat("Usulan kapasitas:\n")
print(input[c("edge_id", "kendaraan_dedicated", "ritase_per_kendaraan_per_hari", "kapasitas_unit_per_hari")], row.names = FALSE)
cat("Total kendaraan khusus pada seluruh link:", sum(input$kendaraan_dedicated), "\n")
cat("Belum menghitung maximum flow. Seluruh input kapasitas berstatus asumsi perencanaan.\n")
