# Task 4: Multiple Linear Regression - Results & Interpretation

## 1. Dataset Preparation (Deliverable g)
We used `data/train_data.csv` and `data/test_data.csv` (`N = 6,607` total rows, 20 numeric columns) prepared in `01_preprocessing.R` (`set.seed(42)`). Because Multiple Linear Regression is a supervised learning method, we used the 70/30 split:
- **Training Set (70%):** `4,584` observations (used to fit the model)
- **Testing Set (30%):** `2,023` observations (held out to evaluate generalization)

## 2. Justification for Choosing Multiple Linear Regression (Deliverable h)
Multiple Linear Regression (`lm()`) was chosen because the target variable (`Exam_Score`) is continuous and numeric, and EDA showed linear relationships between `Exam_Score` and key predictors such as `Attendance` and `Hours_Studied`. In addition to predicting scores, linear regression provides interpretable coefficients and p-values showing the exact direction and magnitude of each factor's effect.

## 3. Model Evaluation & Performance Measures (Deliverable i)
The model was trained on the 70% training set (`lm(Exam_Score ~ ., data = train_data)`) and evaluated on the 30% testing set:
- **Training Multiple $R^2$:** `0.7026` (Adjusted $R^2 = 0.7013$, $F = 567.4$, $p < 2.2 \times 10^{-16}$)
- **Test $R^2$:** `0.7848` (explains **78.48%** of the variance in unseen test exam scores)
- **Test RMSE:** `1.7807` points
- **Test MAE:** `0.4435` points (predictions are within ~0.44 points on average)

The strong Test $R^2$ (`0.7848`) compared to Training $R^2$ (`0.7026`) confirms there is **no overfitting** and the model generalizes well to unseen students.

## 4. Key Quantified Findings (Deliverable j)
- **Strongest Positive Drivers ($p < 0.001$):**
  - `Hours_Studied`: **+0.30** points per additional hour studied per week ($t = 59.08$).
  - `Attendance`: **+0.20** points per 1% increase in attendance ($t = 76.56$).
  - `Parental_Involvement`: **+1.02** points per level (`Low` $\rightarrow$ `Medium` $\rightarrow$ `High`).
  - `Access_to_Resources`: **+1.01** points per level.
  - `Internet_Access`: **+0.97** points when available.
  - `Tutoring_Sessions`: **+0.49** points per session per month.
- **Negative Drivers ($p < 0.001$):**
  - `Learning_Disabilities`: **-0.99** points when present.
  - `Distance_from_Home`: **-0.46** points per distance level (`Near` $\rightarrow$ `Moderate` $\rightarrow$ `Far`).
- **Non-Significant Factors ($p > 0.05$):**
  - `Sleep_Hours` ($p = 0.930$), `School_Type` ($p = 0.969$), and `Gender` ($p = 0.477$) showed no statistically significant linear effect once other factors were controlled for.

### Generated Charts (`outputs/`)
- `outputs/regression_actual_vs_predicted.png` - Actual vs. Predicted `Exam_Score` on the test set with a 45-degree reference line
- `outputs/regression_residuals.png` - Residuals vs. Predicted values and residual distribution histogram
- `outputs/regression_coefficients.png` - Horizontal barplot of each predictor's estimated effect on `Exam_Score`
