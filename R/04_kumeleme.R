# 04 - K-means, k-medoids (PAM) ve Ward karşılaştırması, kümelerin profili

yontemler <- list(
  "K-means"         = kume_335,
  "K-medoids (PAM)" = pam(X, k = K)$clustering,
  "Ward"            = cutree(hclust(uzaklik, "ward.D2"), k = K),
  "Average"         = cutree(hclust(uzaklik, "average"), k = K)
)

yontem_tablosu <- imap_dfr(yontemler, function(kume, ad) {
  data.frame(yontem = ad,
             silhouette = mean(silhouette(kume, uzaklik)[, "sil_width"]),
             dunn = clValid::dunn(uzaklik, kume),
             ch   = calinski_harabasz(X, kume),
             ari  = adjustedRandIndex(kume, siniflar),
             en_kucuk_kume = min(table(kume)))
}) %>% mutate(across(where(is.numeric), ~ round(.x, 4)))
cat("\nYöntemler (k = 5):\n"); print(yontem_tablosu, row.names = FALSE)
tablo_kaydet("02_yontem_karsilastirma.csv", yontem_tablosu)

# Küme numaraları rastgeledir. Her kümeye, içinde en çok bulunan bölgenin adı verilir.
gercek_bolge <- unname(bolge[siniflar])
kume_adi <- tapply(gercek_bolge, kume_335, function(b) names(which.max(table(b))))
stopifnot(!anyDuplicated(kume_adi))
kume <- factor(unname(kume_adi[as.character(kume_335)]), levels = names(renkler))

profil <- temiz %>%
  mutate(kume = kume) %>%
  group_by(kume) %>%
  summarise(protein = n(), across(all_of(degiskenler), ~ round(mean(.x), 2)))
cat("\nKüme profilleri:\n"); print(as.data.frame(profil))
tablo_kaydet("03_kume_profilleri.csv", profil)

# Kümeleri iki boyutta görmek için temel bileşenler
pca <- prcomp(X)
pay <- round(summary(pca)$importance[2, 1:2] * 100, 1)
g4 <- data.frame(pca$x[, 1:2], kume = kume) %>%
  ggplot(aes(PC1, PC2, colour = kume, shape = kume)) +
  geom_point(size = 2.2, alpha = 0.85) +
  scale_colour_manual(values = renkler, name = NULL) +
  scale_shape_manual(values = c(16, 17, 15, 18, 8), name = NULL) +
  labs(title = "K-means kümeleri (k = 5)",
       subtitle = "İlk iki temel bileşen. Küme adları, içindeki çoğunluk bölgesinden geliyor.",
       x = paste0("PC1 (%", pay[1], ")"), y = paste0("PC2 (%", pay[2], ")"))
grafik_kaydet("04_kumeler_pca.png", g4, 8, 5.8)

# Silhouette: 1'e yakınsa protein kendi kümesine iyi oturuyor, eksiyse yanlış kümede olabilir
sil <- silhouette(as.integer(kume), uzaklik)[, "sil_width"]
cat("\nSilhouette değeri eksi olan protein:", sum(sil < 0), "\n")
g5 <- data.frame(kume = kume, sil = sil) %>%
  arrange(kume, desc(sil)) %>%
  mutate(sira = row_number()) %>%
  ggplot(aes(sira, sil, fill = kume)) +
  geom_col(width = 1) +
  geom_hline(yintercept = mean(sil), linetype = "dashed", colour = "grey30") +
  scale_fill_manual(values = renkler, name = NULL) +
  labs(title = "Silhouette grafiği (k-means, k = 5)",
       subtitle = sprintf("Kesikli çizgi: ortalama (%.2f)", mean(sil)),
       x = "Proteinler (kümeye göre sıralı)", y = "Silhouette değeri") +
  theme(axis.text.x = element_blank(), panel.grid.major.x = element_blank())
grafik_kaydet("05_silhouette.png", g5, 8, 4.5)
