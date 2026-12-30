# 06 - Kümeler gerçek biyolojik bölgelere karşılık geliyor mu?
# Sınıf etiketleri kümelemede hiç kullanılmadı, yalnızca burada karşılaştırma için var.

capraz <- table(gercek = factor(gercek_bolge, levels = names(renkler)), kume = kume)
cat("\nGerçek bölge x küme:\n"); print(unname(capraz))
uyum <- sum(diag(capraz)) / sum(capraz)
cat("\nKümesi gerçek bölgesiyle eşleşen:", sum(diag(capraz)), "/", sum(capraz),
    "( %", round(uyum * 100, 1), ")\n")
cat("ARI, 8 sınıf:", round(adjustedRandIndex(kume_335, siniflar), 3),
    "| ARI, 5 bölge:", round(adjustedRandIndex(kume_335, gercek_bolge), 3), "\n")

dogrulama <- data.frame(
  bolge     = names(renkler),
  gercek    = as.integer(rowSums(capraz)),
  kumede    = as.integer(colSums(capraz)),
  eslesen   = as.integer(diag(capraz))
) %>% mutate(yakalama = round(eslesen / gercek, 3), saflik = round(eslesen / kumede, 3))
print(dogrulama[, -1])
tablo_kaydet("05_dogrulama.csv", dogrulama)

g9 <- as.data.frame(capraz) %>%
  group_by(gercek) %>%
  mutate(oran = Freq / sum(Freq)) %>%
  ungroup() %>%
  ggplot(aes(kume, fct_rev(gercek), fill = oran)) +
  geom_tile(colour = "white", linewidth = 1.5) +
  geom_text(aes(label = Freq, colour = oran > 0.6), size = 5, fontface = "bold") +
  scale_fill_gradient(low = "#f3f7fc", high = "#1b64be", guide = "none") +
  scale_colour_manual(values = c("black", "white"), guide = "none") +
  labs(title = sprintf("Proteinlerin %%%.1f'i doğru bölgenin kümesinde", uyum * 100),
       subtitle = "Protein sayıları. Koyu renk: o bölgenin büyük kısmı bu kümede.",
       x = "Bulunan küme", y = "Gerçek bölge") +
  theme(panel.grid = element_blank())
grafik_kaydet("09_dogrulama.png", g9, 8, 5)

# Uzaklık haritası: kümeler sıralı, köşegendeki koyu bloklar benzer proteinler
sirali <- order(kume)
D <- as.matrix(uzaklik)[sirali, sirali]
png("figures/10_uzaklik_haritasi.png", width = 1200, height = 1250, res = 160)
par(mar = c(1, 1, 4, 1))
image(D[, ncol(D):1], col = colorRampPalette(c("#0e3d7e", "#6aabf1", "#ffffff"))(100),
      axes = FALSE, main = "Uzaklık haritası (koyu = benzer)")
sinir <- cumsum(table(kume)) / length(kume)
abline(v = sinir[-K], h = 1 - sinir[-K], col = "#f47230", lwd = 1.5)
orta <- (c(0, sinir[-K]) + sinir) / 2
genis <- table(kume) > 15
mtext(names(renkler)[genis], side = 3, at = orta[genis], line = 0.2, cex = 0.75)
dev.off()
