# Bütün analizi baştan sona çalıştırır (1 dakikadan kısa sürer).
# Önce ecoli-clustering-r.Rproj dosyasını aç, sonra: source("calistir.R", encoding = "UTF-8")

adimlar <- c(
  "R/00_ayarlar.R",
  "R/01_veri_hazirlama.R",
  "R/02_kesifsel_analiz.R",
  "R/03_kume_sayisi.R",
  "R/04_kumeleme.R",
  "R/05_hiyerarsik.R",
  "R/06_dogrulama.R"
)

for (adim in adimlar) {
  message("\n>>> ", adim)
  source(adim, encoding = "UTF-8")
}

writeLines(capture.output(sessionInfo()), "results/oturum_bilgisi.txt")
message("\nBitti. Grafikler figures/, tablolar results/ klasöründe.")
