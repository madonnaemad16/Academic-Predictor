# Task 5: K-Means Clustering - Results & Interpretation

## 1. Objective & Feature Selection
To segment students into distinct behavioral and academic profiles without using the target variable (`Exam_Score`), we applied **K-Means clustering** (`kmeans()`) on the standardized (`mean = 0, sd = 1`) continuous features from `data/scaled_data.csv`:
- `Hours_Studied`
- `Attendance`
- `Previous_Scores`
- `Tutoring_Sessions`

*(Continuous features were selected so binary `0/1` encoded attributes do not dominate Euclidean distance.)*

## 2. Optimal Number of Clusters (k = 3)
Using the **Elbow Method** (`outputs/kmeans_elbow.png`), we evaluated Total Within-Cluster Sum of Squares for `k = 1` to `10` (`set.seed(123)`, `iter.max = 50`, `nstart = 10`). We selected **k = 3** to segment students into three clear profiles.

## 3. Cluster Profiles (Original Units)

| Cluster | Size | Avg. Hours Studied | Avg. Attendance (%) | Avg. Previous Scores | Avg. Tutoring Sessions | Avg. Exam Score | Profile Label |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Cluster 1** | 2,502 | 20.05 | **90.61%** | 74.67 | 1.02 | **69.08** | High-Attendance / Top Performers |
| **Cluster 2** | 2,602 | 20.32 | **69.79%** | 76.99 | 0.96 | **65.17** | Low-Attendance / At-Risk |
| **Cluster 3** | 1,503 | 19.25 | 79.91% | 72.41 | **3.22** | **67.73** | High-Tutoring / Supported Learners |

## 4. Comparison with Exam Score Tiers (`table(Performance_Level, kc$cluster)`)

| Performance Level | Cluster 1 | Cluster 2 | Cluster 3 |
| :--- | :---: | :---: | :---: |
| **High (`70+`)** | **1,061** | 155 | 409 |
| **Medium (`65-69`)** | 1,316 | 1,363 | 851 |
| **Low (`<65`)** | 125 | **1,084** | 243 |

## 5. Key Takeaways & Visualizations
- **Attendance is the strongest separator:** Cluster 1 (90.61% attendance) captures **65%** of all High (`70+`) scorers (`1,061 / 1,625`) and achieves the highest mean `Exam_Score` (**69.08**).
- **Tutoring compensates for lower prior scores:** Cluster 3 students have the lowest average `Previous_Scores` (72.41) and slightly fewer study hours (19.25), yet with **3.22** tutoring sessions/month and ~80% attendance they outperform Cluster 2 by **+2.56 points** (`67.73` vs. `65.17`).
- **Low attendance hurts even strong prior performers:** Cluster 2 has the highest `Previous_Scores` (76.99) and study hours (20.32), but their low attendance (69.79%) results in the lowest `Exam_Score` (**65.17**) and **75%** of all Low (`<65`) exam scores (`1,084 / 1,452`).

### Generated Charts (`outputs/`)
- `outputs/kmeans_elbow.png` - Elbow Method WSS curve (k = 1..10)
- `outputs/kmeans_clusters_scaled.png` - Scaled `Hours_Studied` vs. `Attendance` with cluster centers
- `outputs/kmeans_clusters.png` - Unscaled `Hours_Studied` vs. `Attendance` with cluster centers
- `outputs/kmeans_exam_scores.png` - Average `Exam_Score` barplot across the 3 clusters
