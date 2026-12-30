# Clustering E. coli Proteins (R)

[Türkçe](README.md) | **English**

Can we tell where a protein sits in the cell from scores computed on its sequence alone? This project clusters 336 *E. coli* proteins **without using their location labels**, then compares the clusters with the true locations.

## Key results

- **307 of 335 proteins (91.6%) landed in the cluster of their true location** (ARI: 0.81 against 5 locations, 0.73 against the 8 detailed classes).
- **Three methods found the same structure.** K-means, k-medoids and Ward agree with the true classes almost equally well (ARI 0.73-0.74).
- **A single column can change the answer.** `chg` has the same value for 335 of 336 proteins. Leaving it in makes the Calinski-Harabasz index suggest a different number of clusters.

![Clusters against true locations](figures/09_dogrulama.png)

*Rows: true location, columns: cluster. Order: cytoplasm, inner membrane, periplasm, outer membrane, lipoprotein.*

## Choosing the number of clusters

| k | Silhouette | Dunn | Calinski-Harabasz | Gap | ARI |
|---|---|---|---|---|---|
| 3 | 0.386 | 0.071 | 146.2 | 0.762 | 0.676 |
| 4 | 0.407 | 0.043 | **185.0** | 0.810 | 0.696 |
| **5** | 0.407 | **0.088** | 171.7 | 0.822 | 0.726 |
| 6 | 0.356 | 0.051 | 162.5 | 0.837 | 0.729 |

The indices do not agree on one number. Calinski-Harabasz favours 4, Dunn favours 5, Silhouette is tied, and Gap keeps rising. **k = 5 was chosen** because it is the first point where outer membrane and periplasmic proteins separate.

## Method comparison (k = 5)

| Method | Silhouette | Dunn | Calinski-Harabasz | ARI | Smallest cluster |
|---|---|---|---|---|---|
| **K-means** | **0.407** | 0.088 | **171.7** | 0.726 | 9 |
| K-medoids (PAM) | 0.402 | 0.094 | 170.4 | **0.737** | 9 |
| Ward | 0.402 | 0.086 | 168.4 | 0.731 | 9 |
| Average | 0.350 | **0.097** | 96.4 | 0.511 | 2 |

Average linkage preserves the original distances best (cophenetic correlation 0.86, against 0.62 for Ward) but produces a cluster of only 2 proteins.

## Run it yourself

1. Clone the repository and open `ecoli-clustering-r.Rproj` in RStudio.
2. Install the packages once: `source("paketler.R", encoding = "UTF-8")`
3. Run the analysis: `source("calistir.R", encoding = "UTF-8")`

It takes under a minute. Code comments and figure labels are in Turkish.

## Limitations

- Agreement with the true classes also informed the choice of k. Without labels, k = 4 would be defensible too.
- For the 91.6% figure, the eight classes were grouped into five locations and each cluster was named after its majority. It is not the accuracy of a classifier.
- Some classes are tiny: `imL` and `imS` have two proteins each.

## Source

Nakai, K. (1996). *Ecoli* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5388M ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/))

*Started as a course project. In this version the code was restructured, the indices were corrected, and the results were validated against the true classes.*

**Yasin Dişikara** · [GitHub](https://github.com/yasindisikara41)
