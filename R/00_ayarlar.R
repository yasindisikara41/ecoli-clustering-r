# 00 - Paketler, ortak ayarlar ve yardımcı fonksiyonlar

library(tidyverse)
library(cluster)
library(mclust, exclude = "map")   # mclust::map, purrr::map'i ezmesin

TOHUM <- 123
K     <- 5      # seçilen küme sayısı (gerekçesi 03 ve 06 numaralı adımlarda)

degiskenler <- c("mcg", "gvh", "lip", "aac", "alm1", "alm2")

# Sekiz sınıfın hücredeki beş ana bölgeye karşılığı
bolge <- c(cp = "Sitoplazma", im = "İç zar", imS = "İç zar", imU = "İç zar",
           om = "Dış zar", pp = "Periplazma", imL = "Lipoprotein", omL = "Lipoprotein")

# Renk körlüğüne uygun sabit renkler
MAVI <- "#257de0"
GRI  <- "#b8b8b8"
renkler <- c("Sitoplazma" = "#257de0", "İç zar" = "#f47230", "Periplazma" = "#00b894",
             "Dış zar" = "#f2a600", "Lipoprotein" = "#ee7fac")

theme_set(
  theme_minimal(base_size = 12) +
    theme(
      panel.grid.minor = element_blank(),
      plot.title       = element_text(face = "bold"),
      plot.title.position = "plot",
      plot.subtitle    = element_text(colour = "grey35"),
      strip.text       = element_text(face = "bold"),
      legend.position  = "top",
      plot.background  = element_rect(fill = "white", colour = NA)
    )
)

grafik_kaydet <- function(ad, grafik, en = 8, boy = 5) {
  ggsave(file.path("figures", ad), grafik, width = en, height = boy, dpi = 160)
}

tablo_kaydet <- function(ad, tablo) {
  write.csv(tablo, file.path("results", ad), row.names = FALSE, fileEncoding = "UTF-8")
}

kmeans_kur <- function(veri, k) {
  set.seed(TOHUM)
  kmeans(veri, centers = k, nstart = 25)$cluster
}

# Calinski-Harabasz: kümeler arası / küme içi değişim oranı (yüksek olması iyi)
calinski_harabasz <- function(veri, kume) {
  n <- nrow(veri); k <- length(unique(kume))
  toplam <- sum(scale(veri, scale = FALSE)^2)
  ic <- sum(sapply(split(as.data.frame(veri), kume),
                   function(p) sum(scale(p, scale = FALSE)^2)))
  ((toplam - ic) / (k - 1)) / (ic / (n - k))
}
