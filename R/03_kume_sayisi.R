# 03 - Kaç küme? Beş farklı ölçütle k = 2..10 karşılaştırması (k-means)

k_araligi <- 2:10

set.seed(TOHUM)
gap <- clusGap(X, FUNcluster = kmeans, nstart = 25, K.max = 10, B = 50)

olcutler <- map_dfr(k_araligi, function(k) {
  kume <- kmeans_kur(X, k)
  data.frame(
    k          = k,
    silhouette = mean(silhouette(kume, uzaklik)[, "sil_width"]),
    dunn       = clValid::dunn(uzaklik, kume),
    ch         = calinski_harabasz(X, kume),
    gap        = gap$Tab[k, "gap"],
    ari        = adjustedRandIndex(kume, siniflar)   # gerçek sınıflarla uyum
  )
}) %>% mutate(across(-k, ~ round(.x, 4)))

cat("\nKüme sayısı ölçütleri:\n"); print(olcutler, row.names = FALSE)
tablo_kaydet("01_kume_sayisi.csv", olcutler)

ad <- c(silhouette = "Silhouette", ch = "Calinski-Harabasz", dunn = "Dunn",
        ari = "ARI (gerçek sınıflarla uyum)")
g3 <- olcutler %>%
  select(-gap) %>%
  pivot_longer(-k, names_to = "olcut", values_to = "deger") %>%
  mutate(olcut = factor(ad[olcut], levels = ad)) %>%
  ggplot(aes(k, deger)) +
  geom_vline(xintercept = K, colour = GRI, linetype = "dashed") +
  geom_line(colour = MAVI, linewidth = 1) +
  geom_point(colour = MAVI, size = 2.2) +
  facet_wrap(~olcut, scales = "free_y") +
  scale_x_continuous(breaks = k_araligi) +
  labs(title = "k = 4 ve k = 5 başa baş, gerçek sınıflara uyum 5'ten yana",
       subtitle = "Kesikli çizgi: seçilen küme sayısı", x = "Küme sayısı (k)", y = NULL)
grafik_kaydet("03_kume_sayisi.png", g3, 9, 5.8)
