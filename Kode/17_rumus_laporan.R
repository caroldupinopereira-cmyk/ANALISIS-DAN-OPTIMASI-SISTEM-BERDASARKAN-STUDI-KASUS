# Render persamaan matematika untuk PDF; tidak mengubah hasil analisis.
stopifnot(file.exists("Operasi_Riset.Rproj"))
out <- "Laporan/assets/rumus"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
windowsFonts(TNR = windowsFont("Times New Roman"))
eqs <- list(
  mm1 = expression(rho == frac(lambda, mu) ~~ ";" ~~ P[0] == 1-rho ~~ ";" ~~ L[q] == frac(rho^2,1-rho)),
  little = expression(L[s] == lambda*W[s] ~~ ";" ~~ L[q] == lambda*W[q] ~~ ";" ~~ W[s] == W[q]+frac(1,mu)),
  mmc0 = expression(P[0] == bgroup("[", sum(frac(a^n, factorial(n)), n==0, c-1)+frac(a^c,factorial(c)*(1-rho)), "]")^{-1}),
  mmc = expression(a == frac(lambda,mu) ~~ ";" ~~ rho == frac(lambda,c*mu) ~~ ";" ~~ P[wait] == frac(a^c*P[0],factorial(c)*(1-rho))),
  mmcq = expression(L[q] == frac(P[wait]*rho,1-rho) ~~ ";" ~~ L[s] == L[q]+a ~~ ";" ~~ W[q] == frac(L[q],lambda)),
  hav1 = expression(a == sin(frac(Delta*phi,2))^2+cos(phi[1])*cos(phi[2])*sin(frac(Delta*lambda,2))^2),
  hav2 = expression(d == 2*R*atan2(sqrt(a),sqrt(1-a)) ~~ ";" ~~ R == 6371008.8~m),
  dijkstra = expression(d[v] %<-% plain("min")*bgroup("(",list(d[v],d[u]+w[uv]),")")),
  capacity = expression(c[uv] == n[uv]*floor(frac(60*H[uv],t[uv]))*q[uv]),
  flow = expression(max~Z == sum(f[Sj],j) ~~ ";" ~~ 0 <= f[uv] ~~ ";" ~~ f[uv] <= c[uv]),
  residual = expression(r[uv] == c[uv]-f[uv] ~~ ";" ~~ r[vu] == f[uv] ~~ ";" ~~ Delta == plain("min")*bgroup("(",r[uv],")"))
)
for (name in names(eqs)) {
  png(file.path(out,paste0(name,".png")), width=2400, height=430, res=300, bg="white")
  par(mar=c(0,0,0,0), family="TNR")
  plot.new(); plot.window(xlim=c(0,1),ylim=c(0,1))
  cex <- 1.5
  width <- strwidth(eqs[[name]],units="inches",cex=cex)
  cex <- min(cex,cex*7.2/width)
  text(0.5,0.5,eqs[[name]],cex=cex)
  dev.off()
}
cat("Persamaan laporan selesai dirender.\n")
