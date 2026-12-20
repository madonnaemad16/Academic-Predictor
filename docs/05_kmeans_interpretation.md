# Task 5: K-Means Clustering - Results & Interpretation

## 1. Dataset Preparation (Deliverable g)
Because **K-Means clustering** is an unsupervised learning method, we did not split the data into training and testing sets; instead, we used the full standardized dataset (`N = 6,607` observations) from `data/scaled_data.csv` (`mean = 0, sd = 1`). Before clustering, we removed the target variable (`Exam_Score`) so that clusters are formed purely from student behavioral and academic inputs:
- `Hours_Studied`
- `Attendance`
- `Previous_Scores`
- `Tutoring_Sessions`

*(Continuous features were selected so binary `0/1` encoded attributes do not dominate Euclidean distance.)*

## 2. Justification for Choosing K-Means (Deliverable h)
K-Means was chosen for this task because all selected clustering features are numeric and standardized, and the goal is unsupervised student segmentation rather than predicting a specific target label. Using Euclidean distance, K-Means efficiently partitions a large dataset (`6,607` students) into distinct, interpretable student profiles that can guide targeted academic support.

## 3. Choosing k = 3
Using the **Elbow Method** (`outputs/kmeans_elbow.png`), we evaluated Total Within-Cluster Sum of Squares for `k = 1` to `10` (`set.seed(123)`, `iter.max = 50`, `nstart = 10`). Because the elbow curve decreases gradually without a sharp bend, we selected **k = 3** for interpretability (segmenting students into three actionable profiles) while capturing **30.65%** of the total variance (`betweenss / totss = 0.3065`).

## 4. Performance Measures & Evaluation (Deliverable i)
To evaluate clustering quality, we computed three validation checks in `scripts/05_kmeans_clustering.R`:
- **Variance Explained (`kc$betweenss / kc$totss`):** **30.65%** of total variance is explained by the 3 cluster centroids.
- **Average Silhouette Score (`cluster::silhouette`):** **0.188** across all `6,607` students.
- **External Validation via One-Way ANOVA (`aov(Exam_Score ~ factor(Cluster))`):** **`F(2, 6604) = 825.4, p < 2e-16`**, confirming statistically significant exam score differences across all 3 clusters. **Tukey's HSD** shows every pair differs significantly (`p adj = 0`): Cluster 1 (`69.08`) > Cluster 3 (`67.73`, `-1.36`) > Cluster 2 (`65.17`, `-3.91` vs. Cluster 1, `+2.55` for Cluster 3 vs. Cluster 2).

An average silhouette score of `0.188` indicates a **weak-to-moderate cluster structure**, which is expected for real-world student behavior data where students fall along a continuous spectrum rather than completely isolated groups. Even with moderate overlap, ANOVA (`F = 825.4`) and cross-tabulation against `Exam_Score` tiers confirm that the clusters separate high-performing and at-risk students meaningfully.

## 5. Cluster Profiles (Original Units)

| Cluster | Size | Avg. Hours Studied | Avg. Attendance (%) | Avg. Previous Scores | Avg. Tutoring Sessions | Avg. Exam Score | Profile Label |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Cluster 1** | 2,502 | 20.05 | **90.61%** | 74.67 | 1.02 | **69.08** | High-Attendance / Top Performers |
| **Cluster 2** | 2,602 | 20.32 | **69.79%** | 76.99 | 0.96 | **65.17** | Low-Attendance / At-Risk |
| **Cluster 3** | 1,503 | 19.25 | 79.91% | 72.41 | **3.22** | **67.73** | High-Tutoring / Supported Learners |

## 6. Comparison with Exam Score Tiers (`table(Performance_Level, kc$cluster)`)

| Performance Level | Cluster 1 | Cluster 2 | Cluster 3 |
| :--- | :---: | :---: | :---: |
| **High (`70+`)** | **1,061** | 155 | 409 |
| **Medium (`65-69`)** | 1,316 | 1,363 | 851 |
| **Low (`<65`)** | 125 | **1,084** | 243 |

## 7. Key Takeaways & Visualizations
- **Attendance is the strongest separator:** Cluster 1 (`90.61%` attendance) captures **65%** of all High (`70+`) scorers (`1,061 / 1,625`) and achieves the highest mean `Exam_Score` (**69.08**).
- **Higher attendance and tutoring are associated with better scores despite lower prior scores:** Cluster 3 students have the lowest average `Previous_Scores` (`72.41`) and slightly fewer study hours (`19.25`), yet they average **+2.56 points** higher than Cluster 2 (`67.73` vs. `65.17`). Both their higher tutoring frequency (**3.22** vs. `0.96` sessions/month) and higher attendance (**79.91%** vs. `69.79%`) are associated with this gap.
- **Low attendance hurts even strong prior performers:** Cluster 2 has the highest `Previous_Scores` (`76.99`) and study hours (`20.32`), but their low attendance (`69.79%`) is associated with the lowest mean `Exam_Score` (**65.17**) and **75%** of all Low (`<65`) exam scores (`1,084 / 1,452`).

### Generated Charts & Tables (`outputs/`)
- `outputs/kmeans_elbow.png` - Elbow Method WSS curve (k = 1..10)
- `outputs/kmeans_clusters_scaled.png` - Scaled `Hours_Studied` vs. `Attendance` with cluster centers
- `outputs/kmeans_clusters.png` - Unscaled `Hours_Studied` vs. `Attendance` with cluster centers
- `outputs/kmeans_attendance_vs_tutoring.png` - Unscaled `Tutoring_Sessions` vs. `Attendance` with cluster centers (**Observation:** Cluster 3 clearly separates along the tutoring axis at `3.22` sessions/month, while Cluster 1 and Cluster 2 separate vertically by attendance at `90.61%` vs. `69.79%`. **Interpretation:** Tutoring frequency and attendance are the two primary axes defining the three student profiles.)
- `outputs/kmeans_exam_scores.png` - Average `Exam_Score` barplot across the 3 clusters
- `outputs/kmeans_cluster_means.csv` - Cluster mean profiles exported for reproducibility
- `outputs/kmeans_performance_crosstab.csv` - Cross-tabulation of `Performance_Level` vs. Cluster exported for reproducibility
