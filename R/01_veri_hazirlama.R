# 01 - Veriyi okuma, temizleme ve ölçekleme

ecoli <- read.csv("data/ecoli.csv")
names(ecoli) <- c("seq_name", "mcg", "gvh", "lip", "chg", "aac", "alm1", "alm2", "class")
stopifnot(nrow(ecoli) == 336, !anyNA(ecoli), !any(duplicated(ecoli$seq_name)))

cat("\nSınıf dağılımı:\n"); print(sort(table(ecoli$class), decreasing = TRUE))

# chg 336 proteinin 335'inde 0.5; tek farklı değer 223. satırda (NLPA_ECOLI, chg = 1).
# Ölçekleme yapılınca bu tek değer devasa bir uzaklığa dönüşür ve sonuçları bozar.
# Bu yüzden 223. satır ve bilgi taşımayan chg sütunu çıkarılır.
cat("\nchg değerleri:\n"); print(table(ecoli$chg))
print(ecoli[ecoli$chg != 0.5, ])

temiz    <- ecoli[-223, ]
siniflar <- temiz$class
X        <- scale(temiz[degiskenler])
uzaklik  <- dist(X)

# Duyarlılık kontrolü: yalnızca chg çıkarılıp 223. satır tutulsaydı ne olurdu?
kume_335 <- kmeans_kur(X, K)
kume_336 <- kmeans_kur(scale(ecoli[degiskenler]), K)
cat("\n223. satır silinse de kalsa da diğer 335 proteinin kümelenmesi (ARI, 1 = aynı):",
    adjustedRandIndex(kume_335, kume_336[-223]), "\n")
