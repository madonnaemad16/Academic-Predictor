# ============================================================
# Academic Predictor - Part 4: Multiple Linear Regression & Evaluation
# Target: Exam_Score   |   Dataset: Student Performance Factors (Kaggle)
#
# Follows the course material:
#   - Lecture 8 (Linear Regression): scatterplot matrix with pairs(),
#     lm(), reading coefficients, m-1 dummy variables for categories.
#   - Lab "Regression Models": cor(), lm(), summary(fit),
#     prediction by hand (coefficients) and with predict().
#   - Lab 7: 70% / 30% training / test split with sample().
#   - Project requirements: training/testing split, R2, RMSE, MAE.
#
# Only base R is used (no extra packages).
# Run with the working directory set to the repo folder
# (same convention as the other scripts: data/ , outputs/)
# ============================================================

dir.create("outputs", showWarnings = FALSE)

# ---------------- 1. Load the data ----------------

df <- read.csv("data/cleaned_data.csv", header = TRUE, stringsAsFactors = FALSE)

dim(df)
head(df)
str(df)
colSums(is.na(df))        # every column should be 0

# ---------------- 2. Categorical variables -> factors ----------------
# A category with m values is represented by m-1 binary (0/1) variables;
# the left-out category is the REFERENCE case.
# lm() does this automatically for factors. The FIRST level listed is
# the reference level.

lmh_cols <- c("Parental_Involvement", "Access_to_Resources", "Motivation_Level",
              "Family_Income", "Teacher_Quality")
for (col in lmh_cols) {
  df[[col]] <- factor(df[[col]], levels = c("Low", "Medium", "High"))
}

df$Parental_Education_Level <- factor(df$Parental_Education_Level,
                                      levels = c("High School", "College", "Postgraduate"))
df$Distance_from_Home <- factor(df$Distance_from_Home, levels = c("Near", "Moderate", "Far"))
df$Peer_Influence <- factor(df$Peer_Influence, levels = c("Negative", "Neutral", "Positive"))

df$Extracurricular_Activities <- factor(df$Extracurricular_Activities, levels = c("No", "Yes"))
df$Internet_Access <- factor(df$Internet_Access, levels = c("No", "Yes"))
df$Learning_Disabilities <- factor(df$Learning_Disabilities, levels = c("No", "Yes"))
df$School_Type <- factor(df$School_Type, levels = c("Public", "Private"))
df$Gender <- factor(df$Gender, levels = c("Female", "Male"))

# If a level name did not match, factor() would create NA -> stop here
stopifnot(sum(is.na(df)) == 0)

str(df)

# ---------------- 3. Look at the data before modelling ----------------
# The basic assumption of linear regression is a linear relationship
# between the outcome and the inputs -> scatterplot matrix with pairs()
# and correlations with cor().

num_cols <- c("Hours_Studied", "Attendance", "Sleep_Hours", "Previous_Scores",
              "Tutoring_Sessions", "Physical_Activity")

# correlation of each numeric predictor with Exam_Score
cor(df[, num_cols], df$Exam_Score)

png("outputs/regression_pairs.png", width = 1000, height = 1000)
pairs(df[, c(num_cols, "Exam_Score")], pch = 20, cex = 0.3, col = "blue",
      main = "Scatterplot Matrix: Numeric Predictors and Exam_Score")
dev.off()

# ---------------- 4. Training set and test set (as in Lab 7) ----------------

# 70% of the students are used to train the model and 30% to test it on unseen students

# fix the random seed so the split is the same every time the script runs
# (same seed and same call as in 01_preprocessing.R, so the rows are the same
#  as in data/train_data.csv and data/test_data.csv)
set.seed(42)

# give every row the number 1 (70% chance) or 2 (30% chance)
ind <- sample(2, nrow(df), prob = c(0.7, 0.3), replace = TRUE)

# rows with 1 are the training set, rows with 2 are the test set
train <- df[ind == 1, ]
test  <- df[ind == 2, ]

dim(train)
dim(test)

# ---------------- 5. Fit the model (training data ONLY) ----------------
# Exam_Score = c0 + c1*x1 + c2*x2 + ...   (all other columns are predictors)

fit <- lm(Exam_Score ~ ., data = train)
summary(fit)    # coefficients, std. errors, t-values, p-values, R2, adj. R2, F-test

# ---------------- 6. Prediction: by hand and with predict() ----------------

# (a) By hand: intercept + sum(coefficient * value) for the first test student
first_student <- test[1, ]
x_row <- model.matrix(delete.response(terms(fit)), first_student, xlev = fit$xlevels)
manual_pred <- sum(coef(fit) * x_row[1, ])

# (b) With predict()
predict_one <- predict(fit, newdata = first_student)

manual_pred
predict_one

# predictions for the whole training and test sets
train_pred <- predict(fit, newdata = train)
test_pred  <- predict(fit, newdata = test)

# ---------------- 7. Evaluation ----------------

# R2 = 1 - SSE/SST, RMSE = sqrt(mean squared error), MAE = mean absolute error
evaluate <- function(actual, predicted) {
  sse <- sum((actual - predicted)^2)
  sst <- sum((actual - mean(actual))^2)
  c(R2   = 1 - sse / sst,
    RMSE = sqrt(mean((actual - predicted)^2)),
    MAE  = mean(abs(actual - predicted)))
}

train_metrics <- evaluate(train$Exam_Score, train_pred)
test_metrics  <- evaluate(test$Exam_Score,  test_pred)

metrics_table <- data.frame(
  Metric   = c("R2", "RMSE", "MAE"),
  Training = round(unname(train_metrics), 4),
  Testing  = round(unname(test_metrics), 4)
)
print(metrics_table)

# Adjusted R2 and the overall F-test come from summary(fit)
fit_summary <- summary(fit)
fit_summary$adj.r.squared
fit_summary$fstatistic

# ---------------- 8. Plots (saved in outputs/) ----------------

# 8.1 Actual vs predicted (TEST set)
png("outputs/regression_actual_vs_predicted.png", width = 800, height = 600)
plot(test$Exam_Score, test_pred, pch = 16, col = "blue",
     main = "Actual vs Predicted Exam Score (Test Set)",
     xlab = "Actual Exam Score", ylab = "Predicted Exam Score")
abline(0, 1, col = "darkgreen", lwd = 2)     # perfect prediction line
dev.off()

# 8.2 Residuals vs fitted (linearity + constant spread)
res <- residuals(fit)       # actual - fitted (training set)

png("outputs/regression_residuals_vs_fitted.png", width = 800, height = 600)
plot(fitted(fit), res, pch = 16, col = "blue",
     main = "Residuals vs Fitted (Training Set)",
     xlab = "Fitted values", ylab = "Residuals")
abline(h = 0, col = "darkgreen", lwd = 2)
dev.off()

# 8.3 Histogram of residuals
png("outputs/regression_residual_hist.png", width = 800, height = 600)
hist(res, prob = TRUE, col = "grey", breaks = 40,
     main = "Distribution of Residuals (Training Set)",
     xlab = "Residuals")
lines(density(res), col = "red", lwd = 2)
dev.off()

# ---------------- 9. Save tables ----------------

coef_table <- data.frame(Term = rownames(coef(fit_summary)),
                         round(coef(fit_summary), 4),
                         row.names = NULL)
write.csv(coef_table, "outputs/regression_coefficients.csv", row.names = FALSE)
write.csv(metrics_table, "outputs/regression_metrics.csv", row.names = FALSE)
