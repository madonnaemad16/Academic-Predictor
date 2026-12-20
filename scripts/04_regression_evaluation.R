# ============================================================
# Academic Predictor - Part 4: Multiple Linear Regression & Evaluation
# Target: Exam_Score   |   Dataset: Student Performance Factors (Kaggle)
#
# Follows the course material:
#   - Lecture 8 (Linear Regression): scatterplot matrix with pairs(),
#     lm(), reading coefficients, m-1 dummy variables for categories,
#     warning about the intercept.
#   - Lab "Regression Models": cor(), lm(), summary(fit),
#     prediction by hand (coefficients) and with predict().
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
# Lecture: a category with m values is represented by m-1 binary (0/1)
# variables; the left-out category is the REFERENCE case.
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

# ---------------- 3. Look at the data before modelling (as in the lecture/lab) ----------------
# The basic assumption of linear regression is a linear relationship
# between the outcome and the inputs -> scatterplot matrix with pairs()
# and correlations with cor().

num_cols <- c("Hours_Studied", "Attendance", "Sleep_Hours", "Previous_Scores",
              "Tutoring_Sessions", "Physical_Activity")

# correlation of each numeric predictor with Exam_Score
print(round(cor(df[, num_cols], df$Exam_Score), 3))

png("outputs/regression_pairs.png", width = 1000, height = 1000)
pairs(df[, c(num_cols, "Exam_Score")], pch = 20, cex = 0.3, col = "blue",
      main = "Scatterplot Matrix: Numeric Predictors and Exam_Score")
dev.off()

# Lecture warning: the intercept is the estimate for ALL numeric inputs = 0
# and the reference category. Check whether such students exist in the data.
print(sapply(df[, num_cols], range))

# ---------------- 4. Train / test split (80 / 20) ----------------

set.seed(123)                                   # reproducible split
n <- nrow(df)
train_idx <- sample(seq_len(n), size = floor(0.8 * n))
train <- df[train_idx, ]
test  <- df[-train_idx, ]

cat("Training rows:", nrow(train), " | Testing rows:", nrow(test), "\n")

# ---------------- 5. Fit the model (training data ONLY) ----------------
# Exam_Score = c0 + c1*x1 + c2*x2 + ...   (all other columns are predictors)

model <- lm(Exam_Score ~ ., data = train)
model_summary <- summary(model)
print(model_summary)    # coefficients, std. errors, t-values, p-values, R2, adj. R2, F-test

# A missing coefficient (NA) would mean a factor level is absent from the training data
if (any(is.na(coef(model)))) warning("Some coefficients are NA - check factor levels")

# ---------------- 6. Prediction: by hand and with predict() (as in the lab) ----------------

# (a) By hand: intercept + sum(coefficient * value) for the first test student
first_student <- test[1, ]
x_row <- model.matrix(delete.response(terms(model)), first_student, xlev = model$xlevels)
manual_pred <- sum(coef(model) * x_row[1, ])

# (b) With predict()
predict_one <- predict(model, newdata = first_student)
cat("Prediction by hand:", round(manual_pred, 4), "| with predict():", round(predict_one, 4), "\n")

# predictions for the whole training and test sets
train_pred <- predict(model, newdata = train)
test_pred  <- predict(model, newdata = test)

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

# Adjusted R2 comes from summary(model) (it belongs to the fitted model)
adj_r2_train <- model_summary$adj.r.squared

# Reference point: always predicting the training-set mean score
baseline_pred    <- rep(mean(train$Exam_Score), nrow(test))
baseline_metrics <- evaluate(test$Exam_Score, baseline_pred)

p <- length(coef(model)) - 1                    # slope terms, dummy variables included

# ---------------- 8. Residual checks ----------------

res <- residuals(model)     # actual - fitted (training set)
fit <- fitted(model)

# Share of training students predicted within +/- 1 point
share_within_1 <- mean(abs(res) <= 1)

# Multicollinearity: correlation between the predictor columns used by lm()
# (dummy variables included). Values close to +1 / -1 would be a warning.
# Dummy columns that come from the SAME variable (e.g. Teacher_QualityMedium
# and Teacher_QualityHigh) are always correlated by construction, so those
# pairs are ignored.
X_full   <- model.matrix(model)
var_id   <- attr(X_full, "assign")[-1]          # which original variable each column belongs to
X        <- X_full[, -1]
cor_X    <- cor(X)
cor_X[outer(var_id, var_id, "==")] <- 0         # ignores the diagonal and same-variable pairs
max_abs_cor <- max(abs(cor_X))
max_pair <- which(abs(cor_X) == max_abs_cor, arr.ind = TRUE)[1, ]
max_pair_names <- colnames(cor_X)[max_pair]

# ---------------- 9. Students with very large errors ----------------
# A prediction error is: actual score - predicted score.
# We flag |error| > 5 points. The check below prints the gap between the
# largest error that is NOT flagged and the smallest one that is, so you can
# see the choice of 5 is not critical.

cut_off    <- 5
err_train  <- res
err_test   <- test$Exam_Score - test_pred
flag_train <- abs(err_train) > cut_off
flag_test  <- abs(err_test)  > cut_off

all_err <- abs(c(err_train, err_test))
all_flag <- c(flag_train, flag_test)
largest_not_flagged  <- max(all_err[!all_flag])
smallest_flagged     <- min(all_err[all_flag])

# which rows of the original data are flagged
flag_all <- rep(FALSE, nrow(df))
flag_all[as.integer(rownames(train))[flag_train]] <- TRUE
flag_all[as.integer(rownames(test))[flag_test]]   <- TRUE

# How do the flagged students look compared with the others?
top_score_others <- max(df$Exam_Score[!flag_all])
n_above_others   <- sum(df$Exam_Score > top_score_others)
profile <- rbind(flagged = colMeans(df[flag_all, num_cols]),
                 others  = colMeans(df[!flag_all, num_cols]))

# Save them so they can be inspected (the dataset itself is NOT changed)
make_rows <- function(d, pred, set_name) {
  data.frame(Row = as.integer(rownames(d)), Set = set_name, d,
             Predicted = round(unname(pred), 2),
             Error = round(d$Exam_Score - unname(pred), 2))
}
flagged_rows <- rbind(make_rows(train[flag_train, ], train_pred[flag_train], "train"),
                      make_rows(test[flag_test, ],   test_pred[flag_test],   "test"))
flagged_rows <- flagged_rows[order(flagged_rows$Row), ]
write.csv(flagged_rows, "outputs/regression_large_residuals.csv", row.names = FALSE)

# How much of the squared test error comes from the flagged test students?
share_sse_flagged <- sum(err_test[flag_test]^2) / sum(err_test^2)

# Sensitivity check (NOT a replacement model): the same lm() refitted on the
# training rows WITHOUT the flagged students, to see what they do to the
# coefficients. Both versions are evaluated on the same test set.
model_b <- lm(Exam_Score ~ ., data = train[!flag_train, ])
pred_b  <- predict(model_b, newdata = test)

m_a_all  <- evaluate(test$Exam_Score, test_pred)
m_a_keep <- evaluate(test$Exam_Score[!flag_test], test_pred[!flag_test])
m_b_all  <- evaluate(test$Exam_Score, pred_b)
m_b_keep <- evaluate(test$Exam_Score[!flag_test], pred_b[!flag_test])

sens_table <- data.frame(
  Model = c("A: all training rows (main model)", "B: without flagged training rows"),
  Training_rows = c(nrow(train), sum(!flag_train)),
  Test_R2_all = round(c(m_a_all["R2"], m_b_all["R2"]), 4),
  Test_RMSE_all = round(c(m_a_all["RMSE"], m_b_all["RMSE"]), 4),
  Test_MAE_all = round(c(m_a_all["MAE"], m_b_all["MAE"]), 4),
  Test_R2_without_flagged = round(c(m_a_keep["R2"], m_b_keep["R2"]), 4),
  Test_RMSE_without_flagged = round(c(m_a_keep["RMSE"], m_b_keep["RMSE"]), 4),
  Test_MAE_without_flagged = round(c(m_a_keep["MAE"], m_b_keep["MAE"]), 4),
  row.names = NULL
)
write.csv(sens_table, "outputs/regression_sensitivity.csv", row.names = FALSE)

# ---------------- 10. Plots (saved in outputs/) ----------------

# 10.1 Actual vs predicted (TEST set); red = error larger than 5 points
png("outputs/regression_actual_vs_predicted.png", width = 800, height = 600)
plot(test$Exam_Score, test_pred,
     pch = 16, col = ifelse(flag_test, "red", "blue"),
     main = "Actual vs Predicted Exam Score (Test Set)",
     xlab = "Actual Exam Score", ylab = "Predicted Exam Score")
abline(0, 1, col = "darkgreen", lwd = 2)     # perfect prediction line
legend("topleft", legend = c("|error| <= 5 points", "|error| > 5 points"),
       col = c("blue", "red"), pch = 16)
dev.off()

# 10.2 Residuals vs fitted (linearity + constant spread)
png("outputs/regression_residuals_vs_fitted.png", width = 800, height = 600)
plot(fit, res,
     pch = 16, col = ifelse(flag_train, "red", "blue"),
     main = "Residuals vs Fitted (Training Set)",
     xlab = "Fitted values", ylab = "Residuals")
abline(h = 0, col = "darkgreen", lwd = 2)
dev.off()

# 10.3 Normal Q-Q plot of the residuals
png("outputs/regression_qqplot.png", width = 800, height = 600)
qqnorm(res, pch = 16, col = "blue", main = "Normal Q-Q Plot of Residuals (Training Set)")
qqline(res, col = "red", lwd = 2)
dev.off()

# 10.4 Histogram of residuals
png("outputs/regression_residual_hist.png", width = 800, height = 600)
hist(res, prob = TRUE, col = "grey", breaks = 40,
     main = "Distribution of Residuals (Training Set)",
     xlab = "Residuals")
curve(dnorm(x, mean = mean(res), sd = sd(res)), add = TRUE, col = "red", lwd = 2)
dev.off()

# ---------------- 11. Save tables ----------------

cm <- coef(model_summary)
cm_b <- coef(summary(model_b))
coef_table <- data.frame(
  Term = rownames(cm),
  Estimate = round(cm[, "Estimate"], 4),
  Std_Error = round(cm[, "Std. Error"], 4),
  t_value = round(cm[, "t value"], 4),
  p_value = signif(cm[, "Pr(>|t|)"], 4),
  Estimate_without_flagged = round(cm_b[, "Estimate"], 4),
  Difference = round(cm_b[, "Estimate"] - cm[, "Estimate"], 4),
  p_value_without_flagged = signif(cm_b[, "Pr(>|t|)"], 4),
  row.names = NULL
)
write.csv(coef_table, "outputs/regression_coefficients.csv", row.names = FALSE)

metrics_table <- data.frame(
  Metric   = c("R2", "RMSE", "MAE"),
  Training = round(unname(train_metrics), 4),
  Testing  = round(unname(test_metrics), 4),
  Baseline_mean_predictor_test = round(unname(baseline_metrics), 4)
)
write.csv(metrics_table, "outputs/regression_metrics.csv", row.names = FALSE)

# ---------------- 12. Results summary ----------------

print_summary <- function() {
  cat("\n================ REGRESSION RESULTS SUMMARY ================\n")
  cat("Target: Exam_Score | Predictors:", ncol(df) - 1,
      "| Model terms (slopes, incl. dummies):", p, "\n")
  cat("Training rows:", nrow(train), "| Testing rows:", nrow(test), "| seed = 123\n\n")

  cat("--- Performance (main model, all rows) ---\n")
  print(metrics_table, row.names = FALSE)
  cat("\nAdjusted R2 (training model):", round(adj_r2_train, 4), "\n")
  cat("Residual standard error (training):", round(model_summary$sigma, 4), "\n")
  cat("Overall F-test p-value:",
      format.pval(pf(model_summary$fstatistic[1], model_summary$fstatistic[2],
                     model_summary$fstatistic[3], lower.tail = FALSE)), "\n")
  cat("Test predictions above 100:", sum(test_pred > 100), "\n")
  cat("Prediction check, first test student: by hand =", round(manual_pred, 4),
      "| predict() =", round(predict_one, 4), "\n")

  cat("\n--- Residual checks (see plots) ---\n")
  cat("Training residuals within +/- 1 point:", round(100 * share_within_1, 1), "%\n")
  cat("Largest |correlation| between predictors of DIFFERENT variables:", round(max_abs_cor, 3),
      "(", max_pair_names[1], "&", max_pair_names[2], ")\n")

  cat("\n--- Students with |error| >", cut_off, "points ---\n")
  cat("Flagged: training =", sum(flag_train), "| testing =", sum(flag_test),
      "| total =", sum(flag_all), "of", nrow(df), "\n")
  cat("Direction: actual score ABOVE prediction: training =", sum(err_train[flag_train] > 0),
      "| testing =", sum(err_test[flag_test] > 0), "\n")
  cat("Largest |error| of a NOT flagged student:", round(largest_not_flagged, 2),
      "| smallest |error| of a flagged student:", round(smallest_flagged, 2), "\n")
  cat("Highest Exam_Score among the other students:", top_score_others,
      "| students scoring higher:", n_above_others,
      "| of them flagged:", sum(df$Exam_Score > top_score_others & flag_all), "\n")
  cat("Flagged students' Exam_Score: min", min(df$Exam_Score[flag_all]),
      "| median", median(df$Exam_Score[flag_all]),
      "| max", max(df$Exam_Score[flag_all]), "\n")
  cat("Average of numeric predictors, flagged vs others:\n")
  print(round(profile, 2))
  cat("Share of the squared TEST error coming from the flagged test students:",
      round(100 * share_sse_flagged, 1), "%\n")

  cat("\n--- Sensitivity check: model without the flagged training rows ---\n")
  print(sens_table, row.names = FALSE)
  cat("Model B training R2:", round(summary(model_b)$r.squared, 4),
      "| residual standard error:", round(summary(model_b)$sigma, 4), "\n")

  cat("\n--- Significant predictors (p < 0.05), main model, sorted by |t| ---\n")
  ct <- cm[rownames(cm) != "(Intercept)", , drop = FALSE]
  sig <- ct[ct[, "Pr(>|t|)"] < 0.05, , drop = FALSE]
  sig <- sig[order(-abs(sig[, "t value"])), , drop = FALSE]
  print(round(sig[, c("Estimate", "Std. Error", "t value", "Pr(>|t|)")], 4))

  cat("\n--- NOT significant (p >= 0.05), main model ---\n")
  nonsig <- ct[ct[, "Pr(>|t|)"] >= 0.05, , drop = FALSE]
  print(round(nonsig[, c("Estimate", "Std. Error", "t value", "Pr(>|t|)")], 4))
  cat("============================================================\n")
}

print_summary()                                    # show in the console

sink("outputs/regression_summary.txt")             # and save to a text file
print_summary()
sink()
