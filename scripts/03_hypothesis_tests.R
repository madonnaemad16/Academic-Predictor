# ============================================================
# Academic Predictor - Part 3: Hypothesis Testing
# Uses t-test, ANOVA and Tukey's test from Lab 8
# Run 01_preprocessing.R first
# Significance level: alpha = 0.05
#   p-value < 0.05  -> reject H0 (there is a difference)
#   p-value >= 0.05 -> we cannot reject H0 (no significant difference)
# ============================================================

# read the cleaned data (text categories)
student_data <- read.csv("data/cleaned_data.csv", header = TRUE)

# put the categories back in the right order (Low -> Medium -> High)
student_data$Parental_Involvement <- factor(student_data$Parental_Involvement, levels = c("Low", "Medium", "High"))
student_data$Motivation_Level <- factor(student_data$Motivation_Level, levels = c("Low", "Medium", "High"))

dir.create("outputs/hypothesis", recursive = TRUE, showWarnings = FALSE)

# ---------------- H1: Internet access (two-sample t-test) ----------------
# H0: students with and without internet access have the same mean exam score
# H1: the mean exam scores are different

# average score in each group
aggregate(x = student_data$Exam_Score, by = list(student_data$Internet_Access), FUN = "mean")

# Welch's t-test (does not assume equal variances)
t.test(Exam_Score ~ Internet_Access, data = student_data)

# Student's t-test (assumes equal variances), as in the lab
t.test(Exam_Score ~ Internet_Access, data = student_data, var.equal = TRUE)

# ---------------- H2: Learning disabilities (two-sample t-test) ----------------
# H0: students with and without learning disabilities have the same mean exam score
# H1: the mean exam scores are different

aggregate(x = student_data$Exam_Score, by = list(student_data$Learning_Disabilities), FUN = "mean")
t.test(Exam_Score ~ Learning_Disabilities, data = student_data)

# ---------------- H3: School type (two-sample t-test) ----------------
# H0: students in public and private schools have the same mean exam score
# H1: the mean exam scores are different

aggregate(x = student_data$Exam_Score, by = list(student_data$School_Type), FUN = "mean")
t.test(Exam_Score ~ School_Type, data = student_data)

# boxplots of the three t-test groups side by side (y axis cut at 75 to see the boxes)
png("outputs/hypothesis/h1_h3_ttest_groups.png", width = 1200, height = 500)
par(mfrow = c(1, 3), cex = 1)
boxplot(Exam_Score ~ Internet_Access, data = student_data, col = rainbow(2), ylim = c(55, 75),
        xlab = "Internet Access", ylab = "Exam Score", main = "H1: Internet Access")
boxplot(Exam_Score ~ Learning_Disabilities, data = student_data, col = rainbow(2), ylim = c(55, 75),
        xlab = "Learning Disabilities", ylab = "Exam Score", main = "H2: Learning Disabilities")
boxplot(Exam_Score ~ School_Type, data = student_data, col = rainbow(2), ylim = c(55, 75),
        xlab = "School Type", ylab = "Exam Score", main = "H3: School Type")
par(mfrow = c(1, 1))
dev.off()

# ---------------- H4: Parental involvement (one-way ANOVA + Tukey) ----------------
# H0: the mean exam score is the same for Low, Medium and High parental involvement
# H1: at least one group mean is different

aggregate(x = student_data$Exam_Score, by = list(student_data$Parental_Involvement), FUN = "mean")

png("outputs/hypothesis/h4_parental_involvement.png", width = 900, height = 600)
boxplot(Exam_Score ~ Parental_Involvement, data = student_data, col = rainbow(3),
        xlab = "Parental Involvement", ylab = "Exam Score", main = "Exam Score by Parental Involvement")
dev.off()

model_involvement <- aov(Exam_Score ~ Parental_Involvement, data = student_data)
summary(model_involvement)

# Tukey's test: which pairs of groups are different
TukeyHSD(model_involvement)

# ---------------- H5: Motivation level (one-way ANOVA + Tukey) ----------------
# H0: the mean exam score is the same for Low, Medium and High motivation
# H1: at least one group mean is different

aggregate(x = student_data$Exam_Score, by = list(student_data$Motivation_Level), FUN = "mean")

model_motivation <- aov(Exam_Score ~ Motivation_Level, data = student_data)
summary(model_motivation)
TukeyHSD(model_motivation)

# density plot of the three motivation groups (lattice, as in Lab 8)
library(lattice)
png("outputs/hypothesis/h5_motivation_density.png", width = 900, height = 600)
print(densityplot(~ Exam_Score, group = Motivation_Level, data = student_data, auto.key = T,
                  plot.points = FALSE, main = "Exam Score Density by Motivation Level"))
dev.off()

# ---------------- H6: Hours studied (correlation test) ----------------
# H0: there is no linear relationship between hours studied and exam score (correlation = 0)
# H1: the correlation is not 0

cor.test(student_data$Hours_Studied, student_data$Exam_Score)
