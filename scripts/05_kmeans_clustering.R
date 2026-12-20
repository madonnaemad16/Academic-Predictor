# Task 5: K-Means Clustering
# Dataset: Student Performance Factors

# 1. Load the datasets
scaled_data <- read.csv("data/scaled_data.csv", na.strings = "", header = TRUE)
cleaned_data <- read.csv("data/cleaned_data.csv", na.strings = "", header = TRUE)
dir.create("outputs", showWarnings = FALSE)

dim(scaled_data)
str(scaled_data)

# 2. Prepare the data for K-Means
# Copy the scaled data and remove Exam_Score (target column)
new_data <- scaled_data
new_data$Exam_Score <- NULL

# Select the main numeric study/performance columns so 0/1 columns don't dominate
new_data <- new_data[, c("Hours_Studied", "Attendance", "Previous_Scores", "Tutoring_Sessions")]

# 3. Elbow Method to find the best number of clusters (k)
set.seed(123)
wss <- c()

for (k in 1:10) {
  temp_model <- kmeans(new_data, k, iter.max = 50, nstart = 10)
  wss[k] <- temp_model$tot.withinss
}

png("outputs/kmeans_elbow.png", width = 800, height = 600)
plot(1:10, wss,
     type = "b",
     pch = 16,
     col = "blue",
     main = "Elbow Method for Optimal k",
     xlab = "Number of Clusters (k)",
     ylab = "Total Within-Cluster Sum of Squares")
dev.off()

# 4. Run K-Means with k = 3
set.seed(123)
kc <- kmeans(new_data, 3, iter.max = 50, nstart = 10)

# View cluster sizes, centers, and first 30 assignments
kc$size
kc$centers
head(kc$cluster, 30)

# 4b. Clustering evaluation metrics (Variance Explained & Silhouette Score)
variance_explained <- kc$betweenss / kc$totss
print(paste("Variance Explained (betweenss / totss):", round(variance_explained * 100, 2), "%"))

library(cluster)
set.seed(123)
sil_idx <- sample(nrow(new_data), 2000)
dist_matrix <- dist(new_data[sil_idx, ])
sil <- silhouette(kc$cluster[sil_idx], dist_matrix)
avg_sil <- mean(sil[, "sil_width"])
print(paste("Average Silhouette Score (2,000-row sample, k = 3):", round(avg_sil, 4)))

# 5. Compare clusters with student Exam_Score levels (Low, Medium, High)
cleaned_data$Performance_Level <- ifelse(cleaned_data$Exam_Score < 65, "Low",
                                  ifelse(cleaned_data$Exam_Score < 70, "Medium", "High"))

table(cleaned_data$Performance_Level, kc$cluster)

# 6. Check the average values of each cluster (using original unscaled data)
cleaned_data$Cluster <- kc$cluster

cluster_means <- aggregate(
  cleaned_data[, c("Hours_Studied", "Attendance", "Previous_Scores",
                   "Sleep_Hours", "Tutoring_Sessions", "Physical_Activity", "Exam_Score")],
  by = list(Cluster = cleaned_data$Cluster),
  FUN = mean
)

print("Cluster Averages:")
print(cluster_means)

# 6b. Statistical validation: ANOVA & TukeyHSD on Exam_Score across clusters
cluster_anova <- aov(Exam_Score ~ factor(Cluster), data = cleaned_data)
print("ANOVA of Exam_Score across Clusters:")
print(summary(cluster_anova))
print("Tukey HSD Pairwise Comparisons:")
print(TukeyHSD(cluster_anova))

# 6c. Save cluster summary tables to CSV for reproducibility
write.csv(cluster_means, "outputs/kmeans_cluster_means.csv", row.names = FALSE)
perf_crosstab <- as.data.frame.matrix(table(cleaned_data$Performance_Level, kc$cluster))
perf_crosstab$Performance_Level <- rownames(perf_crosstab)
perf_crosstab <- perf_crosstab[, c("Performance_Level", "1", "2", "3")]
write.csv(perf_crosstab, "outputs/kmeans_performance_crosstab.csv", row.names = FALSE)

# 7. Plot the clusters and their centers
colors <- c("red", "blue", "darkgreen")

# Plot using scaled values (like the lab example)
png("outputs/kmeans_clusters_scaled.png", width = 800, height = 600)
plot(new_data$Hours_Studied, new_data$Attendance,
     col = colors[kc$cluster],
     pch = 16,
     main = "K-Means Clusters (Scaled)",
     xlab = "Hours Studied (Scaled)",
     ylab = "Attendance (Scaled)")
points(kc$centers[, c("Hours_Studied", "Attendance")],
       col = colors,
       pch = 8,
       cex = 2)
legend("bottomright",
       legend = c("Cluster 1", "Cluster 2", "Cluster 3"),
       col = colors,
       pch = 16)
dev.off()

# Plot using original values (easier to read)
png("outputs/kmeans_clusters.png", width = 800, height = 600)
plot(cleaned_data$Hours_Studied, cleaned_data$Attendance,
     col = colors[kc$cluster],
     pch = 16,
     main = "Student Clusters: Hours Studied vs Attendance",
     xlab = "Hours Studied per Week",
     ylab = "Attendance (%)")
points(cluster_means$Hours_Studied, cluster_means$Attendance,
       col = colors,
       pch = 8,
       cex = 2)
legend("bottomright",
       legend = c("Cluster 1", "Cluster 2", "Cluster 3"),
       col = colors,
       pch = 16)
dev.off()

# 8. Plot Attendance vs Tutoring Sessions (shows Cluster 3 separation clearly)
cluster_labels <- rep("", 3)
cluster_labels[which.max(cluster_means$Attendance)] <- "High Attendance"
cluster_labels[which.min(cluster_means$Attendance)] <- "Low Attendance"
cluster_labels[which.max(cluster_means$Tutoring_Sessions)] <- "High Tutoring"
legend_labels <- paste0("Cluster ", cluster_means$Cluster, " (", cluster_labels, ")")

png("outputs/kmeans_attendance_vs_tutoring.png", width = 800, height = 600)
plot(cleaned_data$Tutoring_Sessions, cleaned_data$Attendance,
     col = colors[kc$cluster],
     pch = 16,
     main = "Student Clusters: Tutoring Sessions vs Attendance",
     xlab = "Tutoring Sessions per Month",
     ylab = "Attendance (%)")
points(cluster_means$Tutoring_Sessions, cluster_means$Attendance,
       col = colors,
       pch = 8,
       cex = 2)
legend("bottomright",
       legend = legend_labels,
       col = colors,
       pch = 16)
dev.off()

# 9. Barplot of average Exam_Score for each cluster
png("outputs/kmeans_exam_scores.png", width = 800, height = 600)
barplot(cluster_means$Exam_Score,
        names.arg = c("Cluster 1", "Cluster 2", "Cluster 3"),
        main = "Average Exam Score per Cluster",
        xlab = "Cluster",
        ylab = "Average Exam Score",
        col = c("lightblue", "lightgreen", "gold"),
        ylim = c(0, 80))
dev.off()
