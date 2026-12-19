

# ---------- 0. Load and check the data ----------------------
df <- read.csv("data/cleaned_data.csv", header = TRUE)
dir.create("plots", showWarnings = FALSE)

dim(df)                          
names(df)               
str(df)                          
summary(df)                      
colSums(is.na(df))               

# Put Low / Medium / High in a logical order
df$Parental_Involvement <- factor(df$Parental_Involvement, levels = c("Low", "Medium", "High"))
df$Access_to_Resources  <- factor(df$Access_to_Resources,  levels = c("Low", "Medium", "High"))

num_cols <- c("Hours_Studied", "Attendance", "Sleep_Hours", "Previous_Scores",
              "Tutoring_Sessions", "Physical_Activity", "Exam_Score")

png("plots/01_hist_density_exam_score.png", width = 1000, height = 700)
hist(df$Exam_Score, prob = TRUE, col = "grey",
     main = "Distribution of Exam Score",
     xlab = "Exam Score", ylab = "Density",
     breaks = seq(50, 105, by = 2))
lines(density(df$Exam_Score), col = "red", lwd = 2)
dev.off()

png("plots/02_boxplot_exam_score.png", width = 1000, height = 700)
boxplot(df$Exam_Score, col = "orange",
        main = "Exam Score Boxplot", ylab = "Exam Score")
rug(df$Exam_Score, side = 2)
dev.off()


png("plots/03_hist_predictors.png", width = 1000, height = 800)
par(mfrow = c(2, 2))
hist(df$Hours_Studied,   main = "Hours Studied",   xlab = "Hours",        col = "blue")
hist(df$Attendance,      main = "Attendance",      xlab = "Attendance %", col = "blue")
hist(df$Previous_Scores, main = "Previous Scores", xlab = "Score",        col = "blue")
hist(df$Sleep_Hours,     main = "Sleep Hours",     xlab = "Hours",        col = "blue")
dev.off()


cm <- cor(df[, num_cols])
print(round(cm, 2))
cor_score <- cm[num_cols[num_cols != "Exam_Score"], "Exam_Score"]
png("plots/04_dotplot_correlation.png", width = 1000, height = 700)
dotchart(sort(cor_score),
         main = "Correlation of Each Variable with Exam Score",
         xlab = "Correlation", cex = 1.2)
dev.off()


png("plots/05_scatter_attendance.png", width = 1000, height = 700)
plot(df$Attendance, df$Exam_Score,
     main = "Attendance vs Exam Score",
     xlab = "Attendance %", ylab = "Exam Score")
abline(lm(Exam_Score ~ Attendance, data = df), col = "red", lwd = 2)
dev.off()


png("plots/06_scatter_hours.png", width = 1000, height = 700)
plot(df$Hours_Studied, df$Exam_Score,
     main = "Hours Studied vs Exam Score",
     xlab = "Hours Studied", ylab = "Exam Score")
abline(lm(Exam_Score ~ Hours_Studied, data = df), col = "red", lwd = 2)
dev.off()


png("plots/07_pairs.png", width = 1000, height = 1000)
pairs(df[, c("Hours_Studied", "Attendance", "Previous_Scores", "Exam_Score")],
      main = "Pairwise Scatter Plots of Key Variables",
      pch = 20, cex = 0.4, col = "blue")
dev.off()


png("plots/08_boxplots_by_group.png", width = 1200, height = 700)
par(mfrow = c(1, 2))
boxplot(Exam_Score ~ Access_to_Resources, data = df,
        main = "Score by Access to Resources",
        xlab = "Access to Resources", ylab = "Exam Score",
        col = rainbow(3))
boxplot(Exam_Score ~ Parental_Involvement, data = df,
        main = "Score by Parental Involvement",
        xlab = "Parental Involvement", ylab = "Exam Score",
        col = rainbow(3))
dev.off()


avg_tutor <- aggregate(Exam_Score ~ Tutoring_Sessions, data = df, FUN = mean)
print(avg_tutor)
png("plots/09_bar_tutoring.png", width = 1000, height = 700)
barplot(avg_tutor$Exam_Score,
        names.arg = avg_tutor$Tutoring_Sessions,
        main = "Average Exam Score by Tutoring Sessions",
        xlab = "Tutoring Sessions", ylab = "Average Exam Score",
        col = "tomato")
dev.off()


lmh <- c("Low", "Medium", "High")
png("plots/10_bar_category_counts.png", width = 1400, height = 1000)
par(mfrow = c(3, 3))
barplot(table(df$Gender),                     main = "Gender",                col = rainbow(2))
barplot(table(df$School_Type),                main = "School Type",           col = rainbow(2))
barplot(table(df$Internet_Access),            main = "Internet Access",       col = rainbow(2))
barplot(table(df$Extracurricular_Activities), main = "Extracurricular",       col = rainbow(2))
barplot(table(df$Learning_Disabilities),      main = "Learning Disabilities", col = rainbow(2))
barplot(table(factor(df$Family_Income,   levels = lmh)), main = "Family Income",   col = rainbow(3))
barplot(table(factor(df$Teacher_Quality, levels = lmh)), main = "Teacher Quality", col = rainbow(3))
barplot(table(df$Peer_Influence),             main = "Peer Influence",        col = rainbow(3))
barplot(table(factor(df$Distance_from_Home, levels = c("Near", "Moderate", "Far"))),
        main = "Distance from Home", col = rainbow(3))
dev.off()

# Extreme study hours (outside the boxplot whiskers 4 and 36)
print(sum(df$Hours_Studied < 4 | df$Hours_Studied > 36))

print(table(df$Tutoring_Sessions))     

print(aggregate(Exam_Score ~ Access_to_Resources,  data = df, FUN = mean))
print(aggregate(Exam_Score ~ Parental_Involvement, data = df, FUN = mean))
print(table(df$Tutoring_Sessions))      # group sizes (6+ sessions are tiny)
print(aggregate(Exam_Score ~ Motivation_Level,      data = df, FUN = mean))
print(aggregate(Exam_Score ~ Family_Income,         data = df, FUN = mean))
print(aggregate(Exam_Score ~ Teacher_Quality,       data = df, FUN = mean))
print(aggregate(Exam_Score ~ Peer_Influence,        data = df, FUN = mean))
print(aggregate(Exam_Score ~ Learning_Disabilities, data = df, FUN = mean))
print(aggregate(Exam_Score ~ Internet_Access,       data = df, FUN = mean))
print(aggregate(Exam_Score ~ Extracurricular_Activities, data = df, FUN = mean))
print(aggregate(Exam_Score ~ Parental_Education_Level,   data = df, FUN = mean))
print(aggregate(Exam_Score ~ Distance_from_Home,         data = df, FUN = mean))
print(aggregate(Exam_Score ~ Gender,                data = df, FUN = mean))
print(aggregate(Exam_Score ~ School_Type,           data = df, FUN = mean))