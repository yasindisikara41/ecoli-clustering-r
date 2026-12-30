# E. coli Proteinlerini Kümeleme (R)

**Türkçe** | [English](README.en.md)

Bir proteinin hücrenin neresinde bulunduğu, yalnızca dizisinden hesaplanan skorlara bakılarak anlaşılabilir mi? Bu projede *E. coli* bakterisine ait 336 protein, **yer bilgisi hiç kullanılmadan** kümelendi. Ardından bulunan kümeler gerçek bölgelerle karşılaştırıldı.

## Öne çıkan sonuçlar

- **335 proteinin 307'si (%91,6) doğru bölgenin kümesine düştü** (ARI: 5 bölgeyle 0,81, 8 ayrıntılı sınıfla 0,73).
- **Üç yöntem aynı yapıyı buldu.** K-means, k-medoids ve Ward'ın gerçek sınıflarla uyumu birbirine çok yakın (ARI 0,73-0,74).
- **Tek bir sütun sonucu değiştirebiliyor.** 336 proteinin 335'inde aynı değeri alan `chg` veride bırakılınca Calinski-Harabasz ölçütü farklı bir küme sayısı öneriyor.

![Kümelerin gerçek bölgelerle karşılaştırması](figures/09_dogrulama.png)

## Veri

[UCI Ecoli](https://doi.org/10.24432/C5388M) (Nakai, 1996): 336 protein, 7 skor, 8 sınıf.

| Değişken | Anlamı |
|---|---|
| `mcg` | Sinyal dizisi skoru (McGeoch yöntemi) |
| `gvh` | Sinyal dizisi skoru (von Heijne yöntemi) |
| `lip` | Lipoproteinlere özgü kesim bölgesi skoru (iki değerli) |
| `chg` | Öngörülen lipoproteinlerin N-ucunda yük olup olmadığı (iki değerli) |
| `aac` | Dış zar ve periplazma proteinlerinin amino asit içeriğine dayalı skor |
| `alm1` | Zarı geçen bölge skoru (ALOM programı) |
| `alm2` | Aynı skorun, kesilebilir sinyal bölgeleri çıkarılmış hali |

**Temizlik:** `chg` yalnızca bir proteinde (223. satır, NLPA_ECOLI) farklı. Ölçekleme bu tek değeri dev bir uzaklığa dönüştürdüğü için o satır ve sütun çıkarıldı. Satır tutulup yalnızca sütun çıkarıldığında da diğer 335 proteinin kümeleri hiç değişmiyor.

## Kaç küme?

![Küme sayısı ölçütleri](figures/03_kume_sayisi.png)

| k | Silhouette | Dunn | Calinski-Harabasz | Gap | ARI |
|---|---|---|---|---|---|
| 3 | 0,386 | 0,071 | 146,2 | 0,762 | 0,676 |
| 4 | 0,407 | 0,043 | **185,0** | 0,810 | 0,696 |
| **5** | 0,407 | **0,088** | 171,7 | 0,822 | 0,726 |
| 6 | 0,356 | 0,051 | 162,5 | 0,837 | 0,729 |

Ölçütler tek bir sayıda birleşmiyor. Calinski-Harabasz 4'ü, Dunn 5'i öneriyor; Silhouette ikisinde aynı, Gap ise k arttıkça yükselmeye devam ediyor. **k = 5 seçildi**, çünkü dış zar ile periplazma proteinlerini ancak bu noktada ayırıyor.

## Kümeler ne anlatıyor?

![Kümelerin temel bileşenlerle görünümü](figures/04_kumeler_pca.png)

| Küme | Protein | Ayırt edici özelliği | Kümenin saflığı |
|---|---|---|---|
| Sitoplazma | 149 | Sinyal ve zar skorları düşük | %92,6 |
| İç zar | 102 | `alm1` ve `alm2` çok yüksek (0,76 ve 0,78) | %98,0 |
| Periplazma | 55 | `mcg` ve `gvh` yüksek, `aac` düşük | %83,6 |
| Dış zar | 20 | `aac` en yüksek (0,74) | %85,0 |
| Lipoprotein | 9 | `lip` = 1 | %66,7 |

Lipoprotein kümesi, verideki 6 lipoproteinin hepsini yakalıyor. Yanlarında `lip` değeri yine 1 olan üç zar proteini de var; yani bu skor tek başına kesin bir ayraç değil.

## Yöntemlerin karşılaştırması (k = 5)

| Yöntem | Silhouette | Dunn | Calinski-Harabasz | ARI | En küçük küme |
|---|---|---|---|---|---|
| **K-means** | **0,407** | 0,088 | **171,7** | 0,726 | 9 |
| K-medoids (PAM) | 0,402 | 0,094 | 170,4 | **0,737** | 9 |
| Ward | 0,402 | 0,086 | 168,4 | 0,731 | 9 |
| Average | 0,350 | **0,097** | 96,4 | 0,511 | 2 |

Average yöntemi uzaklıkları ağaçta en iyi koruyan yöntem (kofenetik korelasyon 0,86; Ward 0,62), ama kümelerinden biri yalnızca 2 proteinlik. Uzaklıkları iyi temsil etmek, iyi kümeler bulmak anlamına gelmiyor.

![Ward dendrogramı](figures/06_dendrogram_ward.png)

## Kendin çalıştır

1. Repoyu indir ve `ecoli-clustering-r.Rproj` dosyasını RStudio ile aç.
2. Paketleri kur (bir kere): `source("paketler.R", encoding = "UTF-8")`
3. Analizi çalıştır: `source("calistir.R", encoding = "UTF-8")`

Bir dakikadan kısa sürer. Kullanılan sürümler `results/oturum_bilgisi.txt` dosyasında.

```
├── calistir.R        Bütün analizi çalıştırır
├── paketler.R        Gerekli paketleri kurar
├── R/                00-06 numaralı analiz adımları
├── data/             Veri seti
├── figures/          Grafikler
└── results/          Sonuç tabloları (CSV)
```

## Sınırlılıklar

- Küme sayısı seçilirken gerçek sınıflarla uyuma da bakıldı. Etiketlerin olmadığı bir veride k = 4 de savunulabilirdi.
- %91,6 hesaplanırken sekiz sınıf beş ana bölgede toplandı ve her kümeye çoğunluktaki bölgenin adı verildi. Bu bir sınıflandırma modelinin doğruluğu değildir.
- Bazı sınıflar çok küçük: `imL` ve `imS` sınıflarında ikişer protein var.

## Kaynak

Nakai, K. (1996). *Ecoli* [Veri seti]. UCI Machine Learning Repository. https://doi.org/10.24432/C5388M ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/))

*Ders projesi olarak başladı. Bu sürümde kod yeniden düzenlendi, ölçütler düzeltildi ve sonuçlar gerçek sınıflarla doğrulandı.*

**Yasin Dişikara** · [GitHub](https://github.com/yasindisikara41)
