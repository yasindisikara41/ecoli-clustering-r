# 05 - Aşamalı kümeleme: Ward ve Average yöntemleri

library(dendextend)

hc_ward <- hclust(uzaklik, "ward.D2")
hc_avg  <- hclust(uzaklik, "average")
dend_ward <- as.dendrogram(hc_ward)
dend_avg  <- as.dendrogram(hc_avg)

# Kofenetik korelasyon: ağaç, gerçek uzaklıkları ne kadar koruyor?
kofenetik <- c(Ward = cor(uzaklik, cophenetic(hc_ward)),
               Average = cor(uzaklik, cophenetic(hc_avg)))
dolasiklik <- entanglement(dendlist(dend_ward, dend_avg))
cat("\nKofenetik korelasyon:\n"); print(round(kofenetik, 3))
cat("Entanglement (0 = aynı sıralama):", round(dolasiklik, 2), "\n")
tablo_kaydet("04_hiyerarsik.csv", data.frame(
  olcut = c("kofenetik_ward", "kofenetik_average", "entanglement"),
  deger = round(c(kofenetik, dolasiklik), 3)))

# Dalları, o dalda çoğunlukta olan bölgenin rengiyle boya
kesim <- cutree(hc_ward, k = K)
dal_adi <- tapply(gercek_bolge, kesim, function(b) names(which.max(table(b))))
sira <- unique(kesim[hc_ward$order])
boyali <- dend_ward %>%
  color_branches(k = K, col = unname(renkler[dal_adi[as.character(sira)]]))

png("figures/06_dendrogram_ward.png", width = 1800, height = 1000, res = 170)
par(mar = c(1, 4, 3, 1))
plot(boyali, leaflab = "none", main = "Ward dendrogramı (k = 5)", ylab = "Yükseklik")
legend("topright", legend = names(renkler), col = renkler, lwd = 3, bty = "n")
dev.off()

png("figures/07_dairesel_dendrogram.png", width = 1300, height = 1300, res = 170)
par(mar = c(0, 0, 2, 0))
circlize_dendrogram(boyali, labels = FALSE, dend_track_height = 0.85)
title("Ward dendrogramı, dairesel görünüm")
dev.off()

png("figures/08_kofenetik.png", width = 1800, height = 900, res = 170)
par(mfrow = c(1, 2))
for (ad in names(kofenetik)) {
  agac <- if (ad == "Ward") hc_ward else hc_avg
  plot(uzaklik, cophenetic(agac), pch = 16, cex = 0.3, col = rgb(0.15, 0.49, 0.88, 0.15),
       xlab = "Gerçek uzaklık", ylab = "Ağaçtaki uzaklık",
       main = paste0(ad, " (korelasyon = ", round(kofenetik[ad], 2), ")"))
  abline(0, 1, col = "#ec4647", lwd = 2)
}
dev.off()
