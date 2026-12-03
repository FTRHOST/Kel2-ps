# ============================================================================
# TUGAS KELOMPOK - ANALISIS REGRESI LINEAR SEDERHANA
# Program Studi Teknologi Informasi - UIN Salatiga
#
# Judul penelitian:
#   "Pengaruh Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub terhadap
#    Kesiapan Portofolio Digital Mahasiswa pada Mahasiswa TI UIN Salatiga"
#
# Cara menjalankan:
#   1. Pastikan file Excel "Penelitian Kelompok 2 (Responses).xlsx" berada
#      di folder yang sama dengan script ini.
#   2. Buka RStudio, buka script ini, lalu klik Source.
#      Atau dari terminal:  Rscript analisis_regresi_kelompok2.R
#   3. Semua hasil akan tersimpan di folder "output_analisis".
#
# Kebutuhan paket:
#   readxl (untuk membaca file .xlsx)
#   Jika belum terpasang: install.packages("readxl")
# ============================================================================


# ----------------------------------------------------------------------------
# 0. KONFIGURASI
# ----------------------------------------------------------------------------

# Lokasi folder script (supaya bisa dijalankan dari mana saja)
# 1) Coba lewat RStudio, 2) lewat Rscript, 3) fallback ke working directory.
lokasi_script <- ""

if (requireNamespace("rstudioapi", quietly = TRUE) &&
    isTRUE(rstudioapi::isAvailable())) {
  lokasi_script <- tryCatch(
    rstudioapi::getSourceEditorContext()$path,
    error = function(e) ""
  )
}

if (!nzchar(lokasi_script)) {
  args_script <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args_script, value = TRUE)
  if (length(file_arg) > 0) {
    lokasi_script <- sub("^--file=", "", file_arg[1])
  }
}

folder_kerja <- if (nzchar(lokasi_script) && file.exists(lokasi_script)) {
  dirname(normalizePath(lokasi_script))
} else {
  getwd()
}

nama_file   <- file.path(folder_kerja, "Penelitian Kelompok 2 (Responses).xlsx")
nama_sheet  <- 1
folder_out  <- file.path(folder_kerja, "output_analisis")

# Posisi kolom pada file Excel
kolom_identitas <- 1:4          # Timestamp, Nama Lengkap, Angkatan, NIM
kolom_item      <- 5:16         # 12 butir pernyataan Likert

# Judul dan subjek penelitian
judul_penelitian <- paste0(
  "Pengaruh Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub ",
  "terhadap Kesiapan Portofolio Digital Mahasiswa pada Mahasiswa TI UIN Salatiga"
)
subjek_penelitian <- "Mahasiswa Program Studi Teknologi Informasi UIN Salatiga"

# Pembagian item:
#   X = butir 1-6  -> kebiasaan dokumentasi tugas kuliah menggunakan GitHub
#   Y = butir 7-12 -> kesiapan portofolio digital mahasiswa
item_x <- 1:6
item_y <- 7:12

nama_x <- "Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub"
nama_y <- "Kesiapan Portofolio Digital Mahasiswa"
label_x <- paste0(nama_x, " (X)")
label_y <- paste0(nama_y, " (Y)")

# Bentuk huruf kecil untuk narasi
nama_x_kecil <- "kebiasaan dokumentasi tugas kuliah menggunakan GitHub"
nama_y_kecil <- "kesiapan portofolio digital mahasiswa"

# Label singkat tiap butir (hanya untuk mempermudah membaca output)
instrumen <- data.frame(
  kode = c(paste0("X", 1:6), paste0("Y", 1:6)),
  konstruk = c(rep("X", 6), rep("Y", 6)),
  label = c(
    "Push kode sumber tugas secara rutin",
    "README.md lengkap (deskripsi & cara menjalankan)",
    "Pesan commit jelas dan terstruktur",
    "Struktur folder rapi & visibilitas repositori",
    "Screenshot hasil program & info bahasa/framework",
    "Update dokumentasi setelah mata kuliah selesai",
    "Profil GitHub rapi dan siap masuk CV",
    "Pin proyek tugas terbaik di halaman utama",
    "Koleksi proyek siap didemokan saat wawancara",
    "Percaya diri saat proyek ditinjau dosen/perekrut",
    "Dokumentasi membantu menjelaskan alur & arsitektur",
    "Portofolio siap bersaing untuk magang/kerja"
  ),
  stringsAsFactors = FALSE
)

# ----------------------------------------------------------------------------
# 1. PERSIAPAN
# ----------------------------------------------------------------------------

if (!requireNamespace("readxl", quietly = TRUE)) {
  stop(
    "Paket 'readxl' belum terpasang.\n",
    "Jalankan perintah berikut di R: install.packages(\"readxl\")",
    call. = FALSE
  )
}
suppressPackageStartupMessages(library(readxl))

if (!file.exists(nama_file)) {
  stop("File tidak ditemukan: ", nama_file, call. = FALSE)
}

dir.create(folder_out, showWarnings = FALSE, recursive = TRUE)
file_hasil <- file.path(folder_out, "hasil_analisis.txt")

# Fungsi bantu: angka dengan desimal koma untuk narasi
angka_id <- function(x, digit = 4) {
  formatC(x, format = "f", digits = digit, decimal.mark = ",",
          drop0trailing = TRUE)
}

p_id <- function(p) {
  if (is.na(p)) return("NA")
  if (p < 0.001) return("< 0,001")
  formatC(p, format = "f", digits = 4, decimal.mark = ",",
          drop0trailing = TRUE)
}

# Menampilkan p-value lengkap dengan label "p = ..." atau "p < 0,001"
p_teks <- function(p) {
  if (is.na(p)) return("p = NA")
  if (p < 0.001) return("p < 0,001")
  paste0("p = ", angka_id(p, 4))
}

# Fungsi bantu: merapikan NIM yang terbaca dalam notasi ilmiah
rapikan_nim <- function(x) {
  x <- trimws(as.character(x))
  x <- gsub("\\s+", "", x)
  perlu <- grepl("[eE]", x)
  if (any(perlu)) {
    x[perlu] <- format(as.numeric(x[perlu]), scientific = FALSE,
                       trim = TRUE, digits = 15)
  }
  x
}

# Fungsi bantu: mengubah jawaban Likert menjadi skor 1-5
skor_likert <- function(x) {
  xb <- tolower(trimws(as.character(x)))
  xb <- gsub("\\s+", " ", xb)

  peta <- c(
    "sangat tidak setuju" = 1, "sts" = 1,
    "tidak setuju"        = 2, "ts"  = 2,
    "netral"              = 3, "n"   = 3,
    "setuju"              = 4, "s"   = 4,
    "sangat setuju"       = 5, "ss"  = 5
  )

  hasil <- unname(peta[xb])

  # Dukungan jika responden/Excel menyimpan jawaban sebagai angka 1-5
  angka <- suppressWarnings(as.numeric(xb))
  isi_angka <- is.na(hasil) & !is.na(angka)
  hasil[isi_angka] <- angka[isi_angka]

  hasil
}

# Fungsi bantu: Cronbach's Alpha
cronbach_alpha <- function(df) {
  k <- ncol(df)
  if (k < 2) return(NA_real_)
  var_total <- stats::var(rowSums(df))
  if (is.na(var_total) || var_total == 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(apply(df, 2, stats::var)) / var_total)
}

# Fungsi bantu: statistik deskriptif
deskriptif <- function(x) {
  c(N = length(x), Mean = mean(x), SD = sd(x),
    Min = min(x), Median = median(x), Max = max(x))
}

# Fungsi bantu: kategori koefisien determinasi
kategori_r2 <- function(r2) {
  if (r2 < 0.20) return("sangat lemah")
  if (r2 < 0.40) return("lemah")
  if (r2 < 0.60) return("sedang")
  if (r2 < 0.80) return("kuat")
  "sangat kuat"
}


# ----------------------------------------------------------------------------
# 2. PROSES ANALISIS (dibungkus fungsi agar sink/file selalu tertutup rapi)
# ----------------------------------------------------------------------------

jalankan_analisis <- function() {

  con <- file(file_hasil, open = "wt", encoding = "UTF-8")
  sink(con, split = TRUE)
  on.exit({ sink(); close(con) }, add = TRUE)

  opsi_lama <- options(width = 120)
  on.exit(options(opsi_lama), add = TRUE)

  # -------------------- 2.1 Membaca dan membersihkan data -------------------
  data_mentah <- read_excel(nama_file, sheet = nama_sheet)

  if (ncol(data_mentah) < max(kolom_item)) {
    stop("Jumlah kolom file Excel tidak sesuai. Periksa konfigurasi kolom_item.",
         call. = FALSE)
  }

  butir <- data_mentah[, kolom_item, drop = FALSE]
  skor <- as.data.frame(lapply(butir, skor_likert))
  names(skor) <- instrumen$kode

  if (ncol(skor) != nrow(instrumen)) {
    stop("Jumlah butir tidak sama dengan jumlah label instrumen (12).",
         call. = FALSE)
  }

  baris_bermasalah <- which(!complete.cases(skor))
  if (length(baris_bermasalah) > 0) {
    stop(
      "Ada jawaban yang tidak dikenali pada baris Excel: ",
      paste(baris_bermasalah + 1, collapse = ", "),
      ". Periksa apakah jawaban hanya berisi: Sangat Tidak Setuju, Tidak Setuju, ",
      "Netral, Setuju, atau Sangat Setuju.",
      call. = FALSE
    )
  }

  if (any(skor < 1 | skor > 5)) {
    stop("Terdapat skor di luar rentang 1-5. Periksa kembali data jawaban.",
         call. = FALSE)
  }

  n <- nrow(skor)
  if (n < 30) {
    warning("Jumlah responden hanya ", n,
            ". Tugas mensyaratkan minimal 30 responden.", call. = FALSE)
  }

  # Identitas responden
  nama     <- trimws(as.character(data_mentah[[2]]))
  angkatan <- suppressWarnings(as.integer(as.numeric(as.character(data_mentah[[3]]))))
  nim      <- rapikan_nim(data_mentah[[4]])

  waktu_mentah <- data_mentah[[1]]
  waktu <- if (inherits(waktu_mentah, "POSIXt")) {
    format(waktu_mentah, "%d-%m-%Y %H:%M", tz = "Asia/Jakarta")
  } else {
    as.character(waktu_mentah)
  }

  # Skor variabel penelitian = rata-rata butir
  # (Jika dosen meminta skor total, ganti rowMeans menjadi rowSums;
  #  nilai R-square dan p-value tidak berubah, hanya skala koefisien.)
  X <- rowMeans(skor[, item_x, drop = FALSE])
  Y <- rowMeans(skor[, item_y, drop = FALSE])

  data_bersih <- data.frame(
    No = seq_len(n),
    Waktu = waktu,
    Nama = nama,
    NIM = nim,
    Angkatan = angkatan,
    X = round(X, 4),
    Y = round(Y, 4),
    skor,
    check.names = FALSE
  )

  # -------------------- 2.2 Judul dan informasi data ------------------------
  cat("====================================================================\n")
  cat("ANALISIS REGRESI LINEAR SEDERHANA\n")
  cat("====================================================================\n\n")
  cat("Judul penelitian:\n")
  cat(strwrap(judul_penelitian, width = 68, prefix = "  "), sep = "\n")
  cat("\n")
  cat("Subjek          : ", subjek_penelitian, "\n\n", sep = "")
  cat("File data       : ", basename(nama_file), "\n", sep = "")
  cat("Jumlah responden: ", n, " orang\n", sep = "")
  cat("Variabel X      : ", label_x, "\n", sep = "")
  cat("Variabel Y      : ", label_y, "\n", sep = "")
  cat("Skor variabel   : rata-rata butir (rentang 1-5)\n")
  cat("Butir X         : ", paste(instrumen$kode[item_x], collapse = ", "), "\n", sep = "")
  cat("Butir Y         : ", paste(instrumen$kode[item_y], collapse = ", "), "\n", sep = "")
  cat("\n")

  # -------------------- 2.3 Hipotesis penelitian ----------------------------
  cat("--------------------------------------------------------------------\n")
  cat("1. HIPOTESIS PENELITIAN\n")
  cat("--------------------------------------------------------------------\n")
  cat("Hipotesis statistik:\n")
  cat("  H0: β = 0  (tidak terdapat pengaruh X terhadap Y)\n")
  cat("  H1: β ≠ 0  (terdapat pengaruh X terhadap Y)\n\n")
  cat("Hipotesis penelitian:\n")
  cat("  H0: Tidak terdapat pengaruh yang signifikan ", nama_x,
      " terhadap ", nama_y, ".\n", sep = "")
  cat("  H1: Terdapat pengaruh yang signifikan ", nama_x,
      " terhadap ", nama_y, ".\n\n", sep = "")
  cat("Kriteria keputusan (α = 0,05):\n")
  cat("  - Jika p < 0,05, maka H0 ditolak dan H1 diterima.\n")
  cat("  - Jika p ≥ 0,05, maka H0 tidak ditolak.\n\n")

  # -------------------- 2.4 Statistik deskriptif ----------------------------
  cat("--------------------------------------------------------------------\n")
  cat("2. STATISTIK DESKRIPTIF\n")
  cat("--------------------------------------------------------------------\n")

  tabel_desc <- rbind(
    X = deskriptif(X),
    Y = deskriptif(Y)
  )
  print(round(tabel_desc, 4))

  cat("\nDeskripsi tiap butir:\n")
  desc_butir <- data.frame(
    Kode = instrumen$kode,
    Butir = instrumen$label,
    Mean = round(sapply(skor, mean), 3),
    SD = round(sapply(skor, sd), 3),
    Min = sapply(skor, min),
    Max = sapply(skor, max),
    check.names = FALSE
  )
  print(desc_butir, row.names = FALSE)

  cat("\n")

  # -------------------- 2.4 Uji reliabilitas (pelengkap) --------------------
  cat("--------------------------------------------------------------------\n")
  cat("3. UJI RELIABILITAS INSTRUMEN (CRONBACH'S ALPHA) - PELENGKAP\n")
  cat("--------------------------------------------------------------------\n")

  alpha_x <- cronbach_alpha(skor[, item_x, drop = FALSE])
  alpha_y <- cronbach_alpha(skor[, item_y, drop = FALSE])

  cat("Alpha variabel X = ", angka_id(alpha_x, 4),
      " (", ifelse(alpha_x >= 0.70, "reliabel", "kurang reliabel"), ")\n", sep = "")
  cat("Alpha variabel Y = ", angka_id(alpha_y, 4),
      " (", ifelse(alpha_y >= 0.70, "reliabel", "kurang reliabel"), ")\n", sep = "")
  cat("Kriteria umum: alpha >= 0,70 dianggap reliabel.\n\n")

  # -------------------- 2.5 Uji korelasi ------------------------------------
  cat("--------------------------------------------------------------------\n")
  cat("4. UJI KORELASI PEARSON X DENGAN Y\n")
  cat("--------------------------------------------------------------------\n")

  uji_kor <- cor.test(X, Y, method = "pearson")
  cat("r     = ", angka_id(uji_kor$estimate, 4), "\n", sep = "")
  cat("t     = ", angka_id(uji_kor$statistic, 4), " (df = ", uji_kor$parameter, ")\n", sep = "")
  cat("p-value: ", p_id(uji_kor$p.value), "\n", sep = "")
  cat("95% CI r: [", angka_id(uji_kor$conf.int[1], 4), "; ",
      angka_id(uji_kor$conf.int[2], 4), "]\n\n", sep = "")

  # -------------------- 2.6 Model regresi -----------------------------------
  model <- lm(Y ~ X)
  sm <- summary(model)

  b0 <- unname(coef(model)[1])
  b1 <- unname(coef(model)[2])
  t_b1 <- sm$coefficients[2, "t value"]
  p_b1 <- sm$coefficients[2, "Pr(>|t|)"]
  r2 <- sm$r.squared
  adj_r2 <- sm$adj.r.squared
  f_stat <- unname(sm$fstatistic[1])
  df1 <- unname(sm$fstatistic[2])
  df2 <- unname(sm$fstatistic[3])
  p_f <- pf(f_stat, df1, df2, lower.tail = FALSE)

  # -------------------- 2.7 Uji asumsi klasik -------------------------------
  cat("--------------------------------------------------------------------\n")
  cat("5. PEMERIKSAAN ASUMSI REGRESI LINEAR SEDERHANA\n")
  cat("--------------------------------------------------------------------\n")

  e <- residuals(model)
  f <- fitted(model)

  # 4.1 Normalitas residual
  cat("5.1 Normalitas Residual (Shapiro-Wilk)\n")
  if (n >= 3 && n <= 5000) {
    uji_shapiro <- shapiro.test(e)
    p_shapiro <- uji_shapiro$p.value
    cat("    W = ", angka_id(uji_shapiro$statistic, 4),
        ", ", p_teks(p_shapiro), "\n", sep = "")
    cat("    Interpretasi: residual ",
        ifelse(p_shapiro > 0.05, "berdistribusi NORMAL", "TIDAK berdistribusi normal"),
        " (", ifelse(p_shapiro > 0.05, "p > 0,05", "p < 0,05"), ").\n\n", sep = "")
  } else {
    p_shapiro <- NA_real_
    cat("    Uji Shapiro-Wilk tidak dapat digunakan untuk n = ", n, ".\n\n", sep = "")
  }

  # 4.2 Linearitas (uji tambahan suku kuadrat)
  cat("5.2 Linearitas (Uji Lack of Fit dengan Suku X^2)\n")
  model_kuadrat <- lm(Y ~ X + I(X^2))
  anova_lin <- anova(model, model_kuadrat)
  p_lin <- anova_lin$`Pr(>F)`[2]
  cat("    F = ", angka_id(anova_lin$F[2], 4),
      ", ", p_teks(p_lin), "\n", sep = "")
  cat("    Interpretasi: hubungan X-Y ",
      ifelse(p_lin > 0.05, "LINEAR", "menunjukkan indikasi TIDAK linear"),
      " (", ifelse(p_lin > 0.05, "p > 0,05", "p < 0,05"), ").\n\n", sep = "")

  # 4.3 Homoskedastisitas (Breusch-Pagan manual)
  cat("5.3 Homoskedastisitas (Breusch-Pagan)\n")
  aux_bp <- lm(I(e^2) ~ X)
  bp_chi <- n * summary(aux_bp)$r.squared
  p_bp <- pchisq(bp_chi, df = 1, lower.tail = FALSE)
  cat("    Chi-square = ", angka_id(bp_chi, 6),
      " (df = 1), ", p_teks(p_bp), "\n", sep = "")
  cat("    Interpretasi: ",
      ifelse(p_bp > 0.05, "HOMOSKEDASTIS (varians residual konstan)",
             "HETEROSKEDASTIS (varians residual tidak konstan)"),
      " (", ifelse(p_bp > 0.05, "p > 0,05", "p < 0,05"), ").\n\n", sep = "")

  # 4.4 Deteksi outlier
  cat("5.4 Deteksi Outlier\n")
  std_res <- rstandard(model)
  cook <- cooks.distance(model)
  batas_cook <- 4 / n
  outlier_std <- which(abs(std_res) > 3)
  outlier_cook <- which(cook > batas_cook)

  cat("    Outlier berdasarkan |standardized residual| > 3: ",
      if (length(outlier_std) == 0) "tidak ada" else
        paste0(length(outlier_std), " data (indeks data: ",
               paste(outlier_std, collapse = ", "), ")"), "\n", sep = "")
  cat("    Outlier berdasarkan Cook's D > 4/n (", angka_id(batas_cook, 4), "): ",
      if (length(outlier_cook) == 0) "tidak ada" else
        paste0(length(outlier_cook), " data (indeks data: ",
               paste(outlier_cook, collapse = ", "), ")"), "\n", sep = "")
  cat("    Catatan: data tetap dianalisis; jika outlier ekstrem, pertimbangkan\n")
  cat("    pengecekan ulang atau analisis sensitivitas.\n\n")

  # 4.5 Multikolinearitas
  cat("5.5 Multikolinearitas\n")
  cat("    Tidak dilakukan karena model hanya memiliki satu variabel bebas (X).\n\n")

  # -------------------- 2.8 Hasil regresi -----------------------------------
  cat("--------------------------------------------------------------------\n")
  cat("6. HASIL ANALISIS REGRESI LINEAR SEDERHANA\n")
  cat("--------------------------------------------------------------------\n")

  cat("Model: Y = b0 + b1 * X\n\n")
  cat("Ringkasan model:\n")
  print(sm)

  cat("\nTabel koefisien:\n")
  tabel_koef <- data.frame(
    Prediktor = c("(Konstanta)", "X"),
    B = unname(coef(model)),
    SE = unname(sm$coefficients[, "Std. Error"]),
    t = unname(sm$coefficients[, "t value"]),
    p = unname(sm$coefficients[, "Pr(>|t|)"]),
    CI_bawah = unname(confint(model)[, 1]),
    CI_atas = unname(confint(model)[, 2]),
    check.names = FALSE
  )
  print(tabel_koef, row.names = FALSE, digits = 5)

  cat("\nUji F (simultan):\n")
  cat("    F(", df1, ", ", df2, ") = ", angka_id(f_stat, 4),
      ", ", p_teks(p_f), "\n", sep = "")

  cat("\nKoefisien determinasi:\n")
  cat("    R-squared        = ", angka_id(r2, 4), "\n", sep = "")
  cat("    Adjusted R-squared = ", angka_id(adj_r2, 4), "\n", sep = "")
  cat("    Artinya: ", angka_id(r2 * 100, 2),
      "% variasi Y dapat dijelaskan oleh X; sisanya ",
      angka_id((1 - r2) * 100, 2), "% dijelaskan faktor lain.\n\n", sep = "")

  tanda <- if (b1 >= 0) "+" else "-"
  persamaan <- paste0("Y = ", angka_id(b0, 4), " ", tanda, " ",
                      angka_id(abs(b1), 4), " X")
  cat("Persamaan regresi:\n")
  cat("    ", persamaan, "\n\n", sep = "")

  # -------------------- 2.9 Interpretasi dan kesimpulan ---------------------
  cat("--------------------------------------------------------------------\n")
  cat("7. INTERPRETASI HASIL\n")
  cat("--------------------------------------------------------------------\n")

  arah <- if (b1 > 0) "positif (searah)" else "negatif (berlawanan arah)"
  kata_arah <- if (b1 > 0) "meningkat" else "menurun"

  cat("a. Konstanta (b0) = ", angka_id(b0, 4), ".\n", sep = "")
  cat("   Jika X = 0, prediksi Y = ", angka_id(b0, 4), ".\n", sep = "")
  cat("   (Dalam konteks skala 1-5, nilai X = 0 berada di luar rentang data,\n")
  cat("    sehingga konstanta lebih bermakna sebagai titik potong matematis.)\n\n")

  cat("b. Koefisien X (b1) = ", angka_id(b1, 4), ".\n", sep = "")
  cat("   Hubungannya ", arah, ". Setiap kenaikan 1 poin pada X,\n", sep = "")
  cat("   Y diprediksi ", kata_arah, " sebesar ", angka_id(abs(b1), 4), " poin.\n\n", sep = "")

  cat("c. Uji signifikansi koefisien X:\n")
  cat("   t = ", angka_id(t_b1, 4), " (df = ", df2, "), ", p_teks(p_b1), ".\n", sep = "")
  if (p_b1 < 0.05) {
    cat("   Karena p < 0,05, H0 ditolak dan H1 diterima. Terdapat pengaruh X\n")
    cat("   terhadap Y yang signifikan secara statistik pada taraf 5%.\n\n")
  } else {
    cat("   Karena p >= 0,05, H0 tidak ditolak (H1 tidak diterima). Tidak\n")
    cat("   terdapat pengaruh X terhadap Y yang signifikan pada taraf 5%.\n\n")
  }

  cat("d. Koefisien determinasi R-squared = ", angka_id(r2, 4),
      " (", kategori_r2(r2), ").\n", sep = "")
  cat("   Kontribusi X terhadap Y sebesar ", angka_id(r2 * 100, 2),
      "%; sisanya dipengaruhi variabel lain.\n\n", sep = "")

  cat("e. Uji F: F(", df1, ", ", df2, ") = ", angka_id(f_stat, 4),
      ", ", p_teks(p_f), ".\n", sep = "")
  cat("   Model regresi ", ifelse(p_f < 0.05, "signifikan", "tidak signifikan"),
      " dalam menjelaskan variasi Y.\n\n", sep = "")

  # Kesimpulan otomatis
  cat("--------------------------------------------------------------------\n")
  cat("8. KESIMPULAN\n")
  cat("--------------------------------------------------------------------\n")

  if (p_b1 < 0.05 && b1 > 0) {
    kesimpulan <- paste0(
      "Terdapat pengaruh positif dan signifikan ", nama_x,
      " terhadap ", nama_y, ". Persamaan regresinya adalah ", persamaan,
      " dengan R-squared sebesar ", angka_id(r2, 4), " (", kategori_r2(r2), "). ",
      "Semakin tinggi ", nama_x_kecil, ", semakin tinggi ", nama_y_kecil, "."
    )
  } else if (p_b1 < 0.05 && b1 < 0) {
    kesimpulan <- paste0(
      "Terdapat pengaruh negatif dan signifikan ", nama_x,
      " terhadap ", nama_y, ". Persamaan regresinya adalah ", persamaan,
      " dengan R-squared sebesar ", angka_id(r2, 4), " (", kategori_r2(r2), ")."
    )
  } else {
    kesimpulan <- paste0(
      "Tidak terdapat pengaruh yang signifikan ", nama_x,
      " terhadap ", nama_y, " (", p_teks(p_b1), "). ",
      "Persamaan regresinya adalah ", persamaan,
      " dengan R-squared sebesar ", angka_id(r2, 4), "."
    )
  }
  cat(kesimpulan, "\n\n")

  if (p_b1 < 0.05) {
    cat("Keputusan uji: H0 ditolak dan H1 diterima (", p_teks(p_b1),
        "; taraf signifikansi 0,05).\n\n", sep = "")
  } else {
    cat("Keputusan uji: H0 tidak ditolak (", p_teks(p_b1),
        "; taraf signifikansi 0,05).\n\n", sep = "")
  }

  # -------------------- 2.10 Grafik -----------------------------------------
  cat("--------------------------------------------------------------------\n")
  cat("9. GRAFIK\n")
  cat("--------------------------------------------------------------------\n")

  # 8.1 Scatter plot + garis regresi
  file_plot1 <- file.path(folder_out, "01_scatter_regresi.png")
  png(file_plot1, width = 1400, height = 1000, res = 150)
  par(mar = c(5, 5, 4, 2) + 0.1)
  plot(X, Y,
       pch = 21, bg = rgb(0.20, 0.45, 0.75, 0.55), col = "white",
       cex = 1.5, xlim = c(1, 5), ylim = c(1, 5),
       xlab = nama_x, ylab = nama_y,
       main = "Hubungan X terhadap Y",
       cex.lab = 0.9, cex.main = 1.1)
  grid(col = "gray88", lty = 1)
  abline(model, col = "red", lwd = 2.5)
  lines(lowess(X, Y), col = "darkgreen", lwd = 2, lty = 2)
  legend("topleft",
         legend = c("Responden", "Garis regresi linear", "Loess (cek linearitas)"),
         pch = c(21, NA, NA), pt.bg = c(rgb(0.20, 0.45, 0.75, 0.55), NA, NA),
         col = c("white", "red", "darkgreen"),
         lty = c(NA, 1, 2), lwd = c(NA, 2.5, 2),
         bty = "n", cex = 0.85)
  dev.off()

  # 8.2 Residual vs fitted
  file_plot2 <- file.path(folder_out, "02_residual_vs_fitted.png")
  png(file_plot2, width = 1400, height = 1000, res = 150)
  par(mar = c(5, 5, 4, 2) + 0.1)
  plot(f, e,
       pch = 21, bg = rgb(0.20, 0.45, 0.75, 0.55), col = "white", cex = 1.4,
       xlab = "Nilai Prediksi (Fitted)", ylab = "Residual",
       main = "Residual vs Fitted (Cek Homoskedastisitas)",
       cex.lab = 0.95)
  grid(col = "gray88")
  abline(h = 0, col = "red", lwd = 2, lty = 2)
  lines(lowess(f, e), col = "darkgreen", lwd = 2)
  dev.off()

  # 8.3 QQ-plot residual
  file_plot3 <- file.path(folder_out, "03_qq_residual.png")
  png(file_plot3, width = 1400, height = 1000, res = 150)
  par(mar = c(5, 5, 4, 2) + 0.1)
  qqnorm(e, pch = 21, bg = rgb(0.20, 0.45, 0.75, 0.55), col = "white",
         cex = 1.4, main = "QQ-Plot Residual (Cek Normalitas)",
         xlab = "Quantile Teoretis", ylab = "Quantile Sampel", cex.lab = 0.95)
  grid(col = "gray88")
  qqline(e, col = "red", lwd = 2)
  dev.off()

  # 8.4 Histogram residual
  file_plot4 <- file.path(folder_out, "04_histogram_residual.png")
  png(file_plot4, width = 1400, height = 1000, res = 150)
  par(mar = c(5, 5, 4, 2) + 0.1)
  hist(e, breaks = "FD", probability = TRUE,
       col = rgb(0.20, 0.45, 0.75, 0.35), border = "white",
       xlab = "Residual", ylab = "Densitas",
       main = "Histogram Residual (Cek Normalitas)", cex.lab = 0.95)
  grid(col = "gray88")
  curve(dnorm(x, mean = mean(e), sd = sd(e)),
        add = TRUE, col = "red", lwd = 2)
  dev.off()

  cat("Grafik disimpan:\n")
  cat("  - ", basename(file_plot1), "\n", sep = "")
  cat("  - ", basename(file_plot2), "\n", sep = "")
  cat("  - ", basename(file_plot3), "\n", sep = "")
  cat("  - ", basename(file_plot4), "\n\n", sep = "")

  # -------------------- 2.11 Menyimpan tabel --------------------------------
  tabel_desc_df <- data.frame(
    Variabel = rownames(tabel_desc),
    tabel_desc,
    check.names = FALSE
  )
  rownames(tabel_desc_df) <- NULL

  rekap <- data.frame(
    No = seq_len(n),
    `Nama Responden` = nama,
    NIM = nim,
    Angkatan = angkatan,
    `X (Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub)` = round(X, 2),
    `Y (Kesiapan Portofolio Digital Mahasiswa)` = round(Y, 2),
    check.names = FALSE
  )

  rekap_docx <- data.frame(
    No = seq_len(n),
    `Nama Responden` = nama,
    `Variabel X (Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub)` = round(X, 2),
    `Variabel Y (Kesiapan Portofolio Digital Mahasiswa)` = round(Y, 2),
    check.names = FALSE
  )

  write.csv(data_bersih, file.path(folder_out, "data_bersih.csv"), row.names = FALSE)
  write.csv(rekap, file.path(folder_out, "rekap_responden.csv"), row.names = FALSE)
  write.csv(rekap_docx, file.path(folder_out, "rekap_untuk_docx.csv"), row.names = FALSE)
  write.csv(tabel_koef, file.path(folder_out, "tabel_koefisien.csv"), row.names = FALSE)
  write.csv(tabel_desc_df, file.path(folder_out, "statistik_deskriptif.csv"), row.names = FALSE)
  write.csv(desc_butir, file.path(folder_out, "deskripsi_butir.csv"), row.names = FALSE)

  cat("--------------------------------------------------------------------\n")
  cat("10. FILE OUTPUT\n")
  cat("--------------------------------------------------------------------\n")
  cat("Semua file tersimpan di: ", normalizePath(folder_out), "\n", sep = "")
  cat("  - hasil_analisis.txt          (laporan lengkap, untuk lampiran)\n")
  cat("  - data_bersih.csv             (data + skor tiap butir + X + Y)\n")
  cat("  - rekap_responden.csv         (rekap responden + NIM + X + Y)\n")
  cat("  - rekap_untuk_docx.csv        (siap tempel ke format rekap docx)\n")
  cat("  - tabel_koefisien.csv         (tabel koefisien regresi)\n")
  cat("  - statistik_deskriptif.csv    (deskriptif X dan Y)\n")
  cat("  - deskripsi_butir.csv         (deskriptif tiap butir)\n")
  cat("  - 01_scatter_regresi.png\n")
  cat("  - 02_residual_vs_fitted.png\n")
  cat("  - 03_qq_residual.png\n")
  cat("  - 04_histogram_residual.png\n\n")

  cat("====================================================================\n")
  cat("SELESAI\n")
  cat("====================================================================\n")
}

jalankan_analisis()
