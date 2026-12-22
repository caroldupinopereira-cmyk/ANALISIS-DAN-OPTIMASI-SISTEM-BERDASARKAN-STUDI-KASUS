# Perbandingan M/M/1-M/M/2 dan what-if berbasis parameter soal.
# Bukan data observasi Cikarang; tidak menghasilkan kejadian kedatangan rekaan.
stopifnot(file.exists("Operasi_Riset.Rproj"))
source("Kode/lib/antrian_mmc.R")
input <- read.csv("Data/Referensi/Teori_Antrian/parameter_skenario.csv")
out <- "Hasil/Teori_Antrian"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
results <- do.call(rbind, lapply(seq_len(nrow(input)), function(i) {
  r <- antrian_mmc(input$lambda_per_jam[i], input$mu_per_server_per_jam[i], input$jumlah_server[i])
  cbind(skenario = input$skenario[i], jenis_data = input$jenis_data[i], r)
}))
write.csv(results, file.path(out, "hasil_semua_skenario.csv"), row.names = FALSE, na = "")
base <- results[results$skenario == "dasar", ]
write.csv(base, file.path(out, "perbandingan_dasar.csv"), row.names = FALSE)

# Pemeriksaan matematis yang berbeda: rekursi probabilitas stasioner.
checks <- list()
for (i in which(results$stabil)) {
  r <- results[i, ]
  reference <- verifikasi_birth_death(r$lambda_per_jam, r$mu_per_server_per_jam, r$jumlah_server)
  fields <- c("P0", "P_tunggu", "Lq", "Ls", "Wq_jam", "Ws_jam")
  for (f in fields) {
    error <- abs(r[[f]]-reference[[f]])
    stopifnot(error < 1e-10)
    checks[[length(checks)+1]] <- data.frame(skenario = r$skenario, model = r$model,
      indikator = f, rumus = r[[f]], rekursi = reference[[f]], selisih_absolut = error)
  }
  stopifnot(abs(reference$jumlah_probabilitas-1) < 1e-12,
    abs(reference$rata_server_sibuk-r$lambda_per_jam/r$mu_per_server_per_jam) < 1e-10,
    abs(r$Ls-r$lambda_per_jam*r$Ws_jam) < 1e-10,
    abs(r$Lq-r$lambda_per_jam*r$Wq_jam) < 1e-10)
}
write.csv(do.call(rbind, checks), file.path(out, "verifikasi_birth_death.csv"), row.names = FALSE)
# Untuk c=1, pastikan rumus umum konsisten dengan bentuk tertutup M/M/1.
mm1 <- base[base$jumlah_server == 1, ]; mm2 <- base[base$jumlah_server == 2, ]
stopifnot(abs(mm1$Lq-mm1$rho^2/(1-mm1$rho)) < 1e-12,
          abs(mm1$Ws_jam-1/(15-12)) < 1e-12)
change <- data.frame(indikator = c("Lq", "Ls", "Wq_menit", "Ws_menit"),
  satu_server = c(mm1$Lq, mm1$Ls, mm1$Wq_menit, mm1$Ws_menit),
  dua_server = c(mm2$Lq, mm2$Ls, mm2$Wq_menit, mm2$Ws_menit))
change$penurunan_persen <- (change$satu_server-change$dua_server)/change$satu_server*100
write.csv(change, file.path(out, "perubahan_kinerja.csv"), row.names = FALSE)

png(file.path(out, "tabel_perbandingan_dasar.png"), width = 1500, height = 1100, res = 150)
par(mar = c(6, 1, 4, 1)); plot.new(); plot.window(xlim = c(0, 1), ylim = c(0, 10))
title("Perbandingan M/M/1 dan M/M/2 - parameter dasar")
xs <- c(0.23, 0.58, 0.85)
rect(0, 8.8, 1, 9.7, col = "#16324f", border = NA)
text(xs, 9.25, c("Indikator", "M/M/1", "M/M/2"), col = "white", font = 2)
metrics <- c("Utilisasi per server", "P0: sistem kosong", "Lq: kendaraan antre", "Ls: kendaraan dalam sistem",
             "Wq: tunggu (menit)", "Ws: total (menit)", "P(tunggu): kedatangan harus antre")
fmt <- function(r) c(sprintf("%.2f%%", r$rho*100), sprintf("%.2f%%", r$P0*100),
                     sprintf("%.4f", r$Lq), sprintf("%.4f", r$Ls),
                     sprintf("%.4f", r$Wq_menit), sprintf("%.4f", r$Ws_menit),
                     sprintf("%.2f%%", r$P_tunggu*100))
v1 <- fmt(mm1); v2 <- fmt(mm2)
for (i in seq_along(metrics)) {
  y <- 8.1-(i-1)*1.05
  rect(0, y-0.45, 1, y+0.45, col = if (i %% 2) "#edf3f8" else "white", border = NA)
  text(xs, y, c(metrics[i], v1[i], v2[i]), cex = 0.9)
}
mtext("lambda = 12 kendaraan/jam; mu = 15 kendaraan/jam per server; satu antrean bersama.", side = 1, line = 1, cex = 0.75)
mtext("Hasil model parameter soal, bukan hasil pengamatan empiris Cikarang.", side = 1, line = 2.7, cex = 0.75)
mtext("Asumsi: Poisson, pelayanan eksponensial, FCFS, kapasitas antrean tak terbatas.", side = 1, line = 4.3, cex = 0.75)
dev.off()

# Grafik sensitivitas hanya menampilkan bagian yang stabil.
curve <- do.call(rbind, lapply(c(1, 2), function(c)
  do.call(rbind, lapply(seq(0.5, 29.5, by = 0.25), function(l) antrian_mmc(l, 15, c)))))
write.csv(curve, file.path(out, "sensitivitas_lambda.csv"), row.names = FALSE, na = "")
png(file.path(out, "sensitivitas_waktu_tunggu.png"), width = 1500, height = 1000, res = 150)
par(mar = c(6, 5, 4, 1))
plot(NA, xlim = c(0, 30), ylim = c(0, 120), xlab = "Kedatangan (kendaraan/jam)",
     ylab = "Rata-rata waktu tunggu Wq (menit)", main = "Sensitivitas waktu tunggu terhadap kedatangan")
for (c in 1:2) {
  x <- curve[curve$jumlah_server == c & curve$stabil, ]
  lines(x$lambda_per_jam, x$Wq_menit, col = c("#b2182b", "#2166ac")[c], lwd = 2.5)
}
abline(v = c(15, 30), lty = 2, col = "#89939d")
points(results$lambda_per_jam[results$stabil], results$Wq_menit[results$stabil], pch = 19,
       col = ifelse(results$jumlah_server[results$stabil] == 1, "#b2182b", "#2166ac"))
legend("topleft", c("M/M/1", "M/M/2", "Batas kapasitas 15 dan 30/jam"),
       col = c("#b2182b", "#2166ac", "#89939d"), lty = c(1, 1, 2), lwd = c(2, 2, 1), bty = "n")
mtext("Kurva hanya untuk lambda < c*mu. Nilai di atas 120 menit terpotong oleh batas tampilan.", side = 1, line = 3.8, cex = 0.7)
mtext("Skenario sensitivitas hipotetis; bukan hasil observasi atau proyeksi kedatangan.", side = 1, line = 5, cex = 0.7)
dev.off()
saveRDS(list(results = results, change = change), file.path(out, "hasil_antrian.rds"))
print(results[c("skenario", "model", "rho", "stabil", "P0", "Lq", "Ls", "Wq_menit", "Ws_menit")], row.names = FALSE)
cat("Penurunan Wq dengan dua server:", change$penurunan_persen[change$indikator == "Wq_menit"], "%\n")
cat("NA pada model tidak stabil berarti indikator stasioner tidak tersedia.\n")
