# 02 - Değişkenlerin dağılımı ve korelasyonu

library(corrplot)

uzun <- temiz %>%
  mutate(bolge = factor(bolge[class], levels = names(renkler))) %>%
  pivot_longer(all_of(degiskenler), names_to = "degisken", values_to = "deger") %>%
  mutate(degisken = factor(degisken, levels = degiskenler))

g1 <- ggplot(uzun, aes(bolge, deger, fill = bolge)) +
  geom_boxplot(outlier.size = 0.6, outlier.alpha = 0.4, width = 0.65) +
  facet_wrap(~degisken) +
  scale_fill_manual(values = renkler, name = NULL) +
  labs(title = "Her bölgenin kendine özgü bir profili var",
       subtitle = "alm1 ve alm2 iç zarı, aac dış zarı, lip lipoproteinleri ayırıyor",
       x = NULL, y = "Değer") +
  theme(axis.text.x = element_blank(), panel.grid.major.x = element_blank())
grafik_kaydet("01_bolgelere_gore_degiskenler.png", g1, 9, 6)

png("figures/02_korelasyon.png", width = 1000, height = 900, res = 160)
corrplot(cor(temiz[degiskenler]), method = "color", type = "upper", diag = FALSE,
         addCoef.col = "black", tl.col = "black", tl.srt = 0, tl.offset = 0.8, mar = c(0, 0, 2, 0),
         col = colorRampPalette(c("#ec4647", "#efefef", "#519ced"))(200))
dev.off()
