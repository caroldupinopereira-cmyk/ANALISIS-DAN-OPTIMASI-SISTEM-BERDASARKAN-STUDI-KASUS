# M/M/c dengan antrean bersama, server identik, dan populasi/kapasitas tak terbatas.
# mu adalah kapasitas SATU server per jam. Waktu keluaran jam dan menit.
antrian_mmc <- function(lambda, mu, c) {
  stopifnot(length(lambda) == 1, length(mu) == 1, length(c) == 1,
            is.finite(lambda), is.finite(mu), is.finite(c),
            lambda >= 0, mu > 0, c >= 1, c == as.integer(c))
  a <- lambda/mu
  rho <- lambda/(c*mu)
  stable <- rho < 1
  row <- data.frame(model = paste0("M/M/", c), lambda_per_jam = lambda,
    mu_per_server_per_jam = mu, jumlah_server = c,
    kapasitas_total_per_jam = c*mu, rho = rho, stabil = stable,
    utilisasi_per_server = if (stable) rho else NA_real_,
    P0 = NA_real_, P_tunggu = NA_real_, Lq = NA_real_, Ls = NA_real_,
    Wq_jam = NA_real_, Ws_jam = NA_real_, Wq_menit = NA_real_, Ws_menit = NA_real_)
  if (!stable) return(row)  # Tidak ada distribusi stasioner normalizable.
  if (lambda == 0) {
    row$P0 <- 1; row$P_tunggu <- 0; row$Lq <- 0; row$Ls <- 0
    row$Wq_jam <- 0; row$Ws_jam <- 1/mu
  } else {
    finite_sum <- sum(a^(0:(c-1))/factorial(0:(c-1)))
    tail <- a^c/(factorial(c)*(1-rho))
    row$P0 <- 1/(finite_sum+tail)
    row$P_tunggu <- tail*row$P0
    row$Lq <- row$P_tunggu*rho/(1-rho)
    row$Ls <- row$Lq+a
    row$Wq_jam <- row$Lq/lambda
    row$Ws_jam <- row$Wq_jam+1/mu
  }
  row$Wq_menit <- 60*row$Wq_jam
  row$Ws_menit <- 60*row$Ws_jam
  row
}

# Verifikasi independen melalui rekursi birth-death, bukan substitusi rumus Erlang-C.
# q_n/q_(n-1)=lambda/(min(n,c)*mu); normalisasi dan hitung harapan dari p_n.
verifikasi_birth_death <- function(lambda, mu, c) {
  stopifnot(lambda >= 0, mu > 0, c >= 1, lambda < c*mu)
  q <- numeric(100001); q[1] <- 1
  last <- 0L
  if (lambda > 0) for (n in seq_len(100000L)) {
    q[n+1] <- q[n]*lambda/(min(n, c)*mu)
    last <- n
    if (n > c && q[n+1] < 1e-18) break
    if (n == 100000L) stop("Truncation belum konvergen.")
  }
  q <- q[seq_len(last+1)]; p <- q/sum(q); states <- 0:last
  lq <- sum(p*pmax(states-c, 0)); ls <- sum(p*states)
  wq <- if (lambda > 0) lq/lambda else 0
  data.frame(P0 = p[1], P_tunggu = sum(p[states >= c]), Lq = lq, Ls = ls,
    Wq_jam = wq, Ws_jam = wq+1/mu,
    rata_server_sibuk = sum(p*pmin(states, c)),
    jumlah_probabilitas = sum(p), batas_state = last)
}
