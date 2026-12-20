# Task 4: Multiple Linear Regression
# Dataset: Student Performance Factors

# 1. Load the encoded dataset (prepared for regression in 01_preprocessing.R)
encoded_data <- read.csv("data/encoded_data.csv", na.strings = "", header = TRUE)
dir.create("outputs", showWarnings = FALSE)

dim(encoded_data)
str(encoded_data)

# 2. Split the dataset into Training (70%) and Testing (30%) sets
set.seed(123)
ind <- sample(2, nrow(encoded_data), prob = c(0.7, 0.3), replace = TRUE)
train_data <- encoded_data[ind == 1, ]
test_data  <- encoded_data[ind == 2, ]

print(paste("Training rows:", nrow(train_data)))
print(paste("Testing rows:", nrow(test_data)))

# 3. Build the Multiple Linear Regression model on the training set
lm_model <- lm(Exam_Score ~ ., data = train_data)

# View model summary (coefficients, p-values, R-squared)
summary(lm_model)

# 4. Predict Exam_Score on the testing set
predictions <- predict(lm_model, newdata = test_data)

# 5. Evaluate model performance on the testing set
actual <- test_data$Exam_Score
errors <- actual - predictions

rmse <- sqrt(mean(errors^2))
mae  <- mean(abs(errors))
sst  <- sum((actual - mean(actual))^2)
sse  <- sum(errors^2)
test_r2 <- 1 - (sse / sst)

print(paste("Test RMSE:", round(rmse, 4)))
print(paste("Test MAE:", round(mae, 4)))
print(paste("Test R-squared:", round(test_r2, 4)))

# 6. Plot Actual vs Predicted Exam Scores
png("outputs/regression_actual_vs_predicted.png", width = 800, height = 600)
plot(actual, predictions,
     col = "blue",
     pch = 16,
     main = "Multiple Linear Regression: Actual vs Predicted Exam Score",
     xlab = "Actual Exam Score",
     ylab = "Predicted Exam Score")
abline(0, 1, col = "red", lwd = 2)
dev.off()

# 7. Plot Residuals (Predicted vs Residuals and Residual Distribution)
png("outputs/regression_residuals.png", width = 1000, height = 500)
par(mfrow = c(1, 2))
plot(predictions, errors,
     col = "darkgreen",
     pch = 16,
     main = "Residuals vs Predicted Values",
     xlab = "Predicted Exam Score",
     ylab = "Residuals (Actual - Predicted)")
abline(h = 0, col = "red", lwd = 2)

hist(errors,
     col = "lightblue",
     main = "Distribution of Residuals",
     xlab = "Residuals")
dev.off()

# 8. Plot Predictor Coefficients (excluding Intercept)
coefs <- coef(lm_model)[-1]
coefs_sorted <- sort(coefs)

png("outputs/regression_coefficients.png", width = 900, height = 700)
par(mar = c(5, 13, 4, 2))
barplot(coefs_sorted,
        horiz = TRUE,
        las = 1,
        col = ifelse(coefs_sorted >= 0, "lightgreen", "tomato"),
        main = "Linear Regression Feature Effects on Exam Score",
        xlab = "Coefficient (Change in Exam Score per 1-Unit Increase)")
abline(v = 0, col = "black", lwd = 1)
dev.off()
