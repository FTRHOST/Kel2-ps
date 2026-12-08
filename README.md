# Analisis Regresi Linear Sederhana

**Judul penelitian:** Pengaruh Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub terhadap Kesiapan Portofolio Digital Mahasiswa pada Mahasiswa TI UIN Salatiga

| Keterangan       | Isi                                                      |
| ---------------- | -------------------------------------------------------- |
| Subjek           | Mahasiswa Program Studi Teknologi Informasi UIN Salatiga |
| File data        | Penelitian Kelompok 2 (Responses).xlsx                   |
| Jumlah responden | 44 orang                                                 |
| Variabel X       | Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub    |
| Variabel Y       | Kesiapan Portofolio Digital Mahasiswa                    |
| Skor variabel    | Rata-rata butir (rentang 1–5)                            |
| Butir X          | X1, X2, X3, X4, X5, X6                                   |
| Butir Y          | Y1, Y2, Y3, Y4, Y5, Y6                                   |

---

## 1. Hipotesis Penelitian

**Hipotesis statistik**

- H₀: β = 0 (tidak terdapat pengaruh X terhadap Y)
- H₁: β ≠ 0 (terdapat pengaruh X terhadap Y)

**Hipotesis penelitian**

- **H₀:** Tidak terdapat pengaruh yang signifikan Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub terhadap Kesiapan Portofolio Digital Mahasiswa.
- **H₁:** Terdapat pengaruh yang signifikan Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub terhadap Kesiapan Portofolio Digital Mahasiswa.

**Kriteria keputusan (α = 0,05)**

- Jika p < 0,05, maka H₀ ditolak dan H₁ diterima.
- Jika p ≥ 0,05, maka H₀ tidak ditolak.

---

## 2. Statistik Deskriptif

### 2.1 Variabel X dan Y

| Variabel |   N |   Mean |     SD |    Min | Median | Max |
| -------- | --: | -----: | -----: | -----: | -----: | --: |
| X        |  44 | 3,4621 | 0,6847 | 1,0000 | 3,4167 |   5 |
| Y        |  44 | 3,2311 | 0,7307 | 1,3333 | 3,0000 |   5 |

### 2.2 Deskripsi Tiap Butir

| Kode | Butir                                              |  Mean |    SD | Min | Max |
| ---- | -------------------------------------------------- | ----: | ----: | --: | --: |
| X1   | Push kode sumber tugas secara rutin                | 3,386 | 0,970 |   1 |   5 |
| X2   | README.md lengkap (deskripsi & cara menjalankan)   | 3,318 | 1,052 |   1 |   5 |
| X3   | Pesan commit jelas dan terstruktur                 | 3,523 | 0,902 |   1 |   5 |
| X4   | Struktur folder rapi & visibilitas repositori      | 3,773 | 0,803 |   1 |   5 |
| X5   | Screenshot hasil program & info bahasa/framework   | 3,364 | 0,865 |   1 |   5 |
| X6   | Update dokumentasi setelah mata kuliah selesai     | 3,409 | 0,871 |   1 |   5 |
| Y1   | Profil GitHub rapi dan siap masuk CV               | 3,114 | 0,868 |   1 |   5 |
| Y2   | Pin proyek tugas terbaik di halaman utama          | 3,091 | 0,910 |   1 |   5 |
| Y3   | Koleksi proyek siap didemokan saat wawancara       | 3,136 | 1,002 |   1 |   5 |
| Y4   | Percaya diri saat proyek ditinjau dosen/perekrut   | 3,136 | 0,955 |   1 |   5 |
| Y5   | Dokumentasi membantu menjelaskan alur & arsitektur | 3,455 | 0,975 |   1 |   5 |
| Y6   | Portofolio siap bersaing untuk magang/kerja        | 3,455 | 0,820 |   2 |   5 |

---

## 3. Uji Reliabilitas Instrumen (Cronbach's Alpha) — Pelengkap

| Variabel |  Alpha | Keterangan |
| -------- | -----: | ---------- |
| X        | 0,8437 | Reliabel   |
| Y        | 0,8802 | Reliabel   |

_Kriteria umum: alpha ≥ 0,70 dianggap reliabel._

---

## 4. Uji Korelasi Pearson X dengan Y

| Statistik | Nilai            |
| --------- | ---------------- |
| r         | 0,7397           |
| t         | 7,1239 (df = 42) |
| p-value   | < 0,001          |
| 95% CI r  | [0,5674; 0,8499] |

---

## 5. Pemeriksaan Asumsi Regresi Linear Sederhana

| No  | Asumsi              | Uji                   | Statistik              | p-value | Interpretasi                                           |
| --- | ------------------- | --------------------- | ---------------------- | ------: | ------------------------------------------------------ |
| 5.1 | Normalitas residual | Shapiro-Wilk          | W = 0,9849             |  0,8258 | Residual berdistribusi **normal** (p > 0,05)           |
| 5.2 | Linearitas          | Lack of Fit (suku X²) | F = 0,6383             |  0,4289 | Hubungan X–Y **linear** (p > 0,05)                     |
| 5.3 | Homoskedastisitas   | Breusch-Pagan         | χ² = 0,000046 (df = 1) |  0,9946 | **Homoskedastis**, varians residual konstan (p > 0,05) |

### 5.4 Deteksi Outlier

- Berdasarkan |standardized residual| > 3: **tidak ada**.
- Berdasarkan Cook's D > 4/n (0,0909): **4 data** (indeks data: 2, 5, 7, 44).

> **Catatan:** data tetap dianalisis; jika outlier ekstrem, pertimbangkan pengecekan ulang atau analisis sensitivitas.

### 5.5 Multikolinearitas

Tidak dilakukan karena model hanya memiliki satu variabel bebas (X).

---

## 6. Hasil Analisis Regresi Linear Sederhana

**Model:** Y = b₀ + b₁X

### Ringkasan Model (output R)

```
Call:
lm(formula = Y ~ X)

Residuals:
     Min       1Q   Median       3Q      Max
-1.13826 -0.32674 -0.04164  0.28948  1.03727

Coefficients:
            Estimate Std. Error t value Pr(>|t|)
(Intercept)   0.4982     0.3909   1.275    0.209
X             0.7894     0.1108   7.124 9.67e-09 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 0.4975 on 42 degrees of freedom
Multiple R-squared:  0.5472,	Adjusted R-squared:  0.5364
F-statistic: 50.75 on 1 and 42 DF,  p-value: 9.671e-09
```

### Tabel Koefisien

| Prediktor   |       B |      SE |      t |          p | CI bawah | CI atas |
| ----------- | ------: | ------: | -----: | ---------: | -------: | ------: |
| (Konstanta) | 0,49818 | 0,39088 | 1,2745 | 2,0949e-01 | −0,29065 |   1,287 |
| X           | 0,78936 | 0,11081 | 7,1239 | 9,6713e-09 |  0,56575 |   1,013 |

### Uji F (Simultan)

F(1, 42) = 50,75, p < 0,001

### Koefisien Determinasi

| Ukuran      |  Nilai |
| ----------- | -----: |
| R²          | 0,5472 |
| Adjusted R² | 0,5364 |

Artinya, 54,72% variasi Y dapat dijelaskan oleh X; sisanya 45,28% dijelaskan faktor lain.

### Persamaan Regresi

$$Y = 0{,}4982 + 0{,}7894\,X$$

---

## 7. Interpretasi Hasil

**a. Konstanta (b₀) = 0,4982.**
Jika X = 0, prediksi Y = 0,4982. Dalam konteks skala 1–5, nilai X = 0 berada di luar rentang data, sehingga konstanta lebih bermakna sebagai titik potong matematis.

**b. Koefisien X (b₁) = 0,7894.**
Hubungannya positif (searah). Setiap kenaikan 1 poin pada X, Y diprediksi meningkat sebesar 0,7894 poin.

**c. Uji signifikansi koefisien X.**
t = 7,1239 (df = 42), p < 0,001. Karena p < 0,05, H₀ ditolak dan H₁ diterima. Terdapat pengaruh X terhadap Y yang signifikan secara statistik pada taraf 5%.

**d. Koefisien determinasi R² = 0,5472 (sedang).**
Kontribusi X terhadap Y sebesar 54,72%; sisanya dipengaruhi variabel lain.

**e. Uji F.**
F(1, 42) = 50,75, p < 0,001. Model regresi signifikan dalam menjelaskan variasi Y.

---

## 8. Kesimpulan

Terdapat pengaruh **positif dan signifikan** Kebiasaan Dokumentasi Tugas Kuliah Menggunakan GitHub terhadap Kesiapan Portofolio Digital Mahasiswa. Persamaan regresinya adalah **Y = 0,4982 + 0,7894X** dengan R² sebesar 0,5472 (sedang). Semakin tinggi kebiasaan dokumentasi tugas kuliah menggunakan GitHub, semakin tinggi kesiapan portofolio digital mahasiswa.

**Keputusan uji:** H₀ ditolak dan H₁ diterima (p < 0,001; taraf signifikansi 0,05).

---

## 9. Grafik

- `01_scatter_regresi.png`
- `02_residual_vs_fitted.png`
- `03_qq_residual.png`
- `04_histogram_residual.png`

---

## 10. File Output

Semua file tersimpan di: `/home/petwirkepo/TI/pns/Kel2/output_analisis`

| File                        | Keterangan                       |
| --------------------------- | -------------------------------- |
| `hasil_analisis.txt`        | Laporan lengkap, untuk lampiran  |
| `data_bersih.csv`           | Data + skor tiap butir + X + Y   |
| `rekap_responden.csv`       | Rekap responden + NIM + X + Y    |
| `rekap_untuk_docx.csv`      | Siap tempel ke format rekap docx |
| `tabel_koefisien.csv`       | Tabel koefisien regresi          |
| `statistik_deskriptif.csv`  | Deskriptif X dan Y               |
| `deskripsi_butir.csv`       | Deskriptif tiap butir            |
| `01_scatter_regresi.png`    | Grafik scatter regresi           |
| `02_residual_vs_fitted.png` | Grafik residual vs fitted        |
| `03_qq_residual.png`        | Q-Q plot residual                |
| `04_histogram_residual.png` | Histogram residual               |
