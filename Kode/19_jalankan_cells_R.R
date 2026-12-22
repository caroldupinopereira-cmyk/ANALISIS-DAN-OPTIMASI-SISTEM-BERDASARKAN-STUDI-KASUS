# Jalankan skrip analisis sebagai cell R dan simpan output aktualnya.
stopifnot(file.exists("Operasi_Riset.Rproj"))
stopifnot(requireNamespace("jsonlite", quietly=TRUE))
paths <- c("Kode/lib/antrian_mmc.R", "Kode/09_teori_antrian.R",
 "Kode/14_bandingkan_data_antrian.R", "Kode/04_pilih_titik_cikarang.R",
 "Kode/05_susun_edges_cikarang.R", "Kode/06_visualisasi_edges_cikarang.R",
 "Kode/07_dijkstra_cikarang.R", "Kode/08_alternatif_whatif_cikarang.R",
 "Kode/15_siapkan_maximum_flow.R", "Kode/lib/edmonds_karp.R",
 "Kode/16_maximum_flow.R", "Kode/17_rumus_laporan.R",
 "Kode/00_periksa_lingkungan.R", "Kode/03_periksa_data_cikarang.R",
 "Kode/10_ambil_sumber_antrian_cikarang.R", "Kode/13_ambil_callcenter_pembanding.R")
only_sources <- "--sumber" %in% commandArgs(trailingOnly=TRUE)
outputs <- if (only_sources && file.exists("Laporan/output_cells_R.json"))
 jsonlite::read_json("Laporan/output_cells_R.json", simplifyVector=FALSE) else list()
cell_env <- new.env(parent=globalenv())
for (i in seq_along(paths)) {
 path <- paths[i]
 if (only_sources && !path %in% tail(paths,2)) next
 pngs <- function() c(list.files("Hasil",pattern="[.]png$",recursive=TRUE,full.names=TRUE),
  list.files("Laporan/assets/rumus",pattern="[.]png$",full.names=TRUE))
 before <- pngs(); times <- setNames(as.numeric(file.info(before)$mtime),before)
 messages <- character()
 txt <- withCallingHandlers(capture.output(source(path, local=cell_env, echo=FALSE, print.eval=TRUE, encoding="UTF-8")),
  warning=function(w){messages <<- c(messages,paste("Peringatan:",conditionMessage(w)));invokeRestart("muffleWarning")},
  message=function(m){messages <<- c(messages,conditionMessage(m));invokeRestart("muffleMessage")})
 after <- pngs(); newtimes <- setNames(as.numeric(file.info(after)$mtime),after)
 changed <- after[is.na(times[after]) | newtimes>times[after]]
 outputs[[path]] <- list(execution_count=i,text=paste(c(txt,messages),collapse="\n"),images=as.list(changed))
 cat("Cell",i,":",path,"-",length(changed),"gambar\n")
}
jsonlite::write_json(outputs,"Laporan/output_cells_R.json",auto_unbox=TRUE,pretty=TRUE,na="null")
