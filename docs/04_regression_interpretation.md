# Member 4 — Multiple Linear Regression & Evaluation

All numbers come from running `scripts/04_regression_evaluation.R` on the original, unmodified `data/cleaned_data.csv` (R 4.6.2, base R only, `set.seed(123)`). Raw output: `outputs/regression_summary.txt` and the other files in `outputs/` (section 11).

Course references: **Lecture 8 (Linear Regression)** and the **"Regression Models" lab**. Section 10 shows how each step of the script maps to them.

## 1. Why multiple linear regression?

- Lecture 8: linear regression is used when the **outcome is continuous** and the inputs can be **continuous or discrete**. `Exam_Score` is a continuous score (55–100), and our 19 predictors are a mix of numeric and categorical variables, so this is exactly the case it was designed for. (Logistic regression, also in the lecture, is for categorical outcomes, so it does not apply to this target.)
- The model output is a set of **coefficients showing the impact of each input on the outcome** plus a linear expression to estimate the outcome. This answers the project objective directly: which factors are associated with exam performance, and how well can the score be estimated.
- Only this one technique is used here; the decision tree and k-means belong to other members.

## 2. Data preparation and variable handling

- **Input:** `data/cleaned_data.csv` (Member 1's output): **6,607 rows × 20 columns, 0 missing values**. The file is read only; the script never writes to it.
- **Target:** `Exam_Score`. **Predictors:** the other 19 columns.
  - **6 numeric:** `Hours_Studied`, `Attendance`, `Sleep_Hours`, `Previous_Scores`, `Tutoring_Sessions`, `Physical_Activity`.
  - **13 categorical, converted to factors:** `Parental_Involvement`, `Access_to_Resources`, `Motivation_Level`, `Family_Income`, `Teacher_Quality`, `Parental_Education_Level`, `Distance_from_Home`, `Peer_Influence`, `Extracurricular_Activities`, `Internet_Access`, `Learning_Disabilities`, `School_Type`, `Gender`.
- **Categorical variables (lecture):** a category with *m* values is represented by **m−1 binary (0/1) variables**; the left-out category is the **reference case**, and each coefficient is the difference from it. `lm()` does this automatically for factors. We do not use the 1/2/3 codes of `encoded_data.csv`, because those would force equal steps between Low, Medium and High.
- **Reference levels:** `Low`, `High School`, `Near`, `Negative`, `No`, `Public`, `Female`.
- This gives **27 slope coefficients + the intercept** (6 numeric + 21 dummy variables).
- No scaling is applied, so coefficients are in real units (points per hour, per attendance point, …).

## 3. Looking at the data before modelling (as in the lecture and lab)

The lecture states that the basic assumption is a **linear relationship between the outcome and the inputs** and checks it with a scatterplot matrix (`pairs()`); the lab uses `cor()`.

- Correlation of each numeric predictor with `Exam_Score` (whole dataset): `Attendance` 0.581, `Hours_Studied` 0.446, `Previous_Scores` 0.175, `Tutoring_Sessions` 0.156, `Physical_Activity` 0.028, `Sleep_Hours` −0.017.
- `outputs/regression_pairs.png`: `Exam_Score` increases roughly linearly with `Hours_Studied` and `Attendance`, with much weaker trends for `Previous_Scores` and `Tutoring_Sessions` (correlations 0.18 and 0.16) and almost none for `Sleep_Hours` and `Physical_Activity`. The same plot also shows a small group of students whose scores (about 80–100) lie far above the main band; they are examined in section 7.
- **Intercept warning (lecture):** the intercept estimates the score when *all numeric inputs are 0* and all categories are at their reference level. In our data `Attendance` ranges 60–100, `Previous_Scores` 50–100, `Hours_Studied` 1–44 and `Sleep_Hours` 4–10, so no such student exists. The intercept (35.10) is therefore only a baseline of the equation, **not** a meaningful estimate for a real student.

## 4. Training / testing split

- **80 % training / 20 % testing**, random split with `set.seed(123)`: **5,285 training rows and 1,322 testing rows**.
- The model is fitted **only on the training rows**; the test rows are used only to compute the final metrics, so they measure performance on unseen students.
- Limitation: one random split, so the metrics have some sampling variation (an example is in section 6).

## 5. Model

```
Exam_Score = c0 + c1·Hours_Studied + c2·Attendance + ... + (dummy variables)     fitted with lm(Exam_Score ~ ., data = train)
```

- `lm()` uses ordinary least squares (lecture): it picks the line that minimises the sum of squared vertical differences between the points and the fit.
- All predictors are kept; no variable selection.
- As in the lab, a prediction can be obtained **by hand** (intercept + Σ coefficient × value) or with **`predict()`**. The script does both for the first test student: **74.1639** with each method.
- The overall F-test is highly significant (F = 495.6 on 27 and 5,257 degrees of freedom, p < 2.2e-16).

## 6. Evaluation metrics and results

| Metric | Meaning |
| :--- | :--- |
| **R²** | Share of the variance of `Exam_Score` explained (1 − SSE/SST on each set). |
| **Adjusted R²** | R² penalised for the number of predictors; reported from `summary(model)` for the fitted (training) model. |
| **RMSE** | Typical error in score points; squares the errors, so large errors weigh a lot. |
| **MAE** | Average absolute error in score points; every error weighs the same. |
| **Baseline** | Predicting the training mean for every student. |

| Metric | Training | Testing | Baseline (test) |
| :--- | :---: | :---: | :---: |
| R² | 0.7180 | 0.7674 | −0.0005 |
| RMSE | 2.0754 | 1.8382 | 3.8121 |
| MAE | 0.4971 | 0.4607 | 2.8454 |

Adjusted R² (training model) = **0.7165**; residual standard error = 2.0809. No test prediction exceeded 100.

**Interpretation**

- On unseen students the model explains about **77 % of the variance**, is off by **0.46 points on average (MAE)** and by **1.84 points in RMSE**; the baseline errors are 2.85 and 3.81.
- Test results are not worse than training results, so there is no sign of overfitting. The test R² being *higher* is not evidence of better generalisation: the very large errors described in section 7 are 0.79 % of the training rows (42 of 5,285) but only 0.61 % of the test rows (8 of 1,322), and those rows lower R² in whichever set they fall.
- **The unusual MAE:** MAE (0.46) is far below RMSE (1.84), which is about four times larger. Section 7 explains why.

## 7. The 50 students with very large errors (and the unusual MAE)

A prediction error is *actual score − predicted score*. The script flags students whose error is larger than 5 points and saves them in `outputs/regression_large_residuals.csv`.

| Check | Result |
| :--- | :--- |
| Training residuals within ±1 point | **98.8 %** |
| Students flagged (error > 5 points) | **50 of 6,607** (42 training, 8 testing) |
| Direction | **All 50 are above their prediction** (actual score 15–30 points higher) |
| Largest error of a student who is *not* flagged | 1.68 points |
| Smallest error of a flagged student | 14.67 points |
| Their Exam_Score | min 78, median 88.5, max 100 |
| Highest score among the other 6,557 students | 79 |
| Students scoring above 79 | 48, **and all 48 are flagged** |
| Share of the squared test error caused by the 8 flagged test students | **95.2 %** |

What this shows:

1. **The flagging is not arbitrary.** No student has an error between 1.68 and 14.67 points, so any cut-off between those values selects the same 50.
2. **The predictors do not explain them.** The flagged students look like everyone else on the numeric predictors (average hours studied 19.4 vs 20.0, attendance 78.9 vs 80.0, previous scores 73.6 vs 75.1, tutoring 1.46 vs 1.49, sleep 6.84 vs 7.03, physical activity 2.64 vs 2.97), yet they hold essentially the whole top of the score range. The data do not show what makes them different; possible reasons (data-entry problems, unrecorded factors) cannot be checked with this dataset.
3. **Why MAE is small but RMSE is large.** For 99.2 % of the students the model is almost exact, so the *average absolute* error is small (0.46). The 50 students have errors of 15–30 points, and RMSE squares errors, so a handful of them dominates it (95.2 % of the test squared error from 8 students). R² (0.77) is pulled down for the same reason.
4. **The near-perfect fit of the other students is itself unusual.** Fitting the same `lm()` without the flagged training rows (sensitivity check, model B) gives training R² = 0.9905 and a residual standard error of only 0.33 points, with most coefficients within about 0.025 of round numbers (about 0.30 per hour studied, 0.20 per attendance point, 0.50 per tutoring session, ±0.5 / 1 / 2 points for category levels). A fit this clean would be unusual for real exam data. This suggests the scores may have been produced by a formula plus rounding, but that is an **inference from the numbers, not something the data prove**; the dataset's source documentation should be checked. Either way, it means the R²/MAE of this model describe this dataset and should not be read as how accurately real exam scores can be predicted from such factors.

**Sensitivity check** (the main model is *not* replaced; it is the all-rows model A):

| Model | Test R² (all test rows) | Test RMSE | Test MAE | Test R² / RMSE / MAE without the 8 flagged test students |
| :--- | :---: | :---: | :---: | :---: |
| **A: all training rows (main model)** | 0.7674 | 1.8382 | 0.4607 | 0.9856 / 0.4020 / 0.3267 |
| B: without the 42 flagged training rows | 0.7681 | 1.8353 | 0.4099 | 0.9904 / 0.3276 / 0.2746 |

- On all test rows, A and B have almost the same RMSE and R²: the error is caused by the flagged test students, which no model built from these predictors can explain. The last column is only a diagnostic; removing hard rows after seeing them is not a fair test, so the headline results are those of section 6.
- The 42 flagged training students **bias model A slightly**: they pull the intercept up by 0.67 (35.10 vs 34.43) and shift other coefficients by at most 0.17 (the `Learning_Disabilities` effect goes from −0.83 to −1.00; `Physical_Activity` from 0.19 to 0.24). All other differences are smaller, see section 9.
- The students were **not removed** from the dataset or from the main model: deciding whether to remove them is a cleaning decision for the whole team (Member 1's step), and the course material does not cover outlier removal.

## 8. Residual checks

Plots are in `outputs/`. The course material does not prescribe formal tests, so assumptions are judged from the plots and simple numbers.

| Assumption | Evidence | Reading |
| :--- | :--- | :--- |
| Linearity | `regression_pairs.png` (section 3), `regression_residuals_vs_fitted.png` | For the 99.2 % of students in the main band the residuals stay within about ±1.7 points with no curve; the diagonal stripes only reflect that scores are whole numbers. The 50 flagged students (red) lie far above. No sign of non-linearity for the main band. That band sits slightly below 0 because the 50 high residuals pull the fitted line up (see the intercept shift above). |
| Normal residuals | `regression_qqplot.png`, `regression_residual_hist.png` | **Not satisfied.** The Q-Q plot follows the line for most points, then the upper tail leaves it sharply; the histogram is very narrow with a long right tail up to 30. |
| Constant spread of errors | `regression_residuals_vs_fitted.png` | The band of ordinary residuals has a similar width at all fitted values; the extra spread comes only from the flagged students. This was judged visually only. |
| No multicollinearity | Correlations between the 27 predictor columns (`cor()` on the design matrix), ignoring dummies of the same variable, which are related by construction | The largest |r| between predictors of different variables is **0.041** (`Physical_Activity` and `Family_IncomeHigh`), so predictors are essentially unrelated. This pairwise check cannot detect relations involving three or more predictors. |
| Independence | Not tested | Rows are different students with no time order; independence is assumed from the data design. |

**Overall:** the coefficient estimates (least squares) do not need normal errors, and multicollinearity is not a problem. The non-normal errors come from the same 50 students, so **standard errors, t-values and p-values are approximate** and were not re-checked with a robust method. With t-values up to 79 the main conclusions are unlikely to change (the sensitivity check, where the flagged rows are removed, gives the same significant predictors plus `Sleep_Hours`, see section 9).

## 9. Findings

Coefficients: points of `Exam_Score` per unit, others held fixed. "Main" is model A; "Without 50" is the sensitivity model B. Full table (standard errors, t- and p-values for both): `outputs/regression_coefficients.csv`.

| Predictor | Main | Without 50 | p-value (main) |
| :--- | ---: | ---: | :--- |
| (Intercept, see section 3) | 35.10 | 34.43 | < 0.001 |
| Hours_Studied (per hour) | +0.294 | +0.299 | < 0.001 |
| Attendance (per % point) | +0.198 | +0.200 | < 0.001 |
| Previous_Scores (per point) | +0.048 | +0.049 | < 0.001 |
| Tutoring_Sessions (per session) | +0.510 | +0.502 | < 0.001 |
| Physical_Activity (per unit) | +0.188 | +0.236 | < 0.001 |
| Access_to_Resources: Medium / High vs Low | +1.10 / +2.08 | +1.02 / +2.00 | < 0.001 |
| Parental_Involvement: Medium / High vs Low | +0.88 / +1.98 | +0.99 / +1.99 | < 0.001 |
| Teacher_Quality: Medium / High vs Low | +0.54 / +1.12 | +0.50 / +1.01 | < 0.001 |
| Family_Income: Medium / High vs Low | +0.50 / +1.09 | +0.50 / +0.98 | < 0.001 |
| Motivation_Level: Medium / High vs Low | +0.54 / +1.06 | +0.51 / +1.01 | < 0.001 |
| Peer_Influence: Neutral / Positive vs Negative | +0.50 / +1.02 | +0.50 / +1.00 | < 0.001 |
| Parental_Education_Level: College / Postgraduate vs High School | +0.48 / +0.96 | +0.49 / +1.00 | < 0.001 |
| Internet_Access: Yes vs No | +0.94 | +1.00 | < 0.001 |
| Extracurricular_Activities: Yes vs No | +0.58 | +0.50 | < 0.001 |
| Distance_from_Home: Moderate / Far vs Near | −0.50 / −0.91 | −0.50 / −0.99 | < 0.001 |
| Learning_Disabilities: Yes vs No | −0.83 | −1.00 | < 0.001 |
| Sleep_Hours (per hour) | +0.002 | +0.016 | **0.910** (main) |
| School_Type: Private vs Public | −0.021 | +0.005 | **0.737** (main) |
| Gender: Male vs Female | −0.046 | −0.013 | **0.427** (main) |

How to read a coefficient (as in the lecture): for `Hours_Studied`, one more hour is associated with +0.294 points on average, other inputs fixed; for a dummy such as `Access_to_Resources` High, students with High access score on average 2.08 points more than students with Low access, other inputs fixed.

1. **Predictive performance:** test R² = 0.767, RMSE = 1.84, MAE = 0.46 points (baseline RMSE 3.81); 98.8 % of training residuals are within ±1 point. See section 7 for what drives the gap between MAE and RMSE.
2. **Strongest effects** (largest t-values): `Attendance` (t = 79) and `Hours_Studied` (t = 61), then `Access_to_Resources` High, `Previous_Scores`, `Parental_Involvement` High and `Tutoring_Sessions` (t ≈ 22–25).
3. **Size in points** (coefficient × observed range, main model): `Hours_Studied` 1→44 h ≈ +12.6; `Attendance` 60→100 % ≈ +7.9; `Tutoring_Sessions` 0→8 ≈ +4.1; `Previous_Scores` 50→100 ≈ +2.4; `Physical_Activity` 0→6 ≈ +1.1. Among categories, `Access_to_Resources` High and `Parental_Involvement` High have the largest gaps (about +2 each).
4. **Direction:** better resources, parental involvement, teacher quality, income, motivation, positive peers, more educated parents, internet access and extracurricular activities go with higher scores; greater distance from home and a learning disability go with lower scores.
5. **No relevant effect:** `School_Type` and `Gender` are not significant in either version. `Sleep_Hours` is not significant in the main model (p = 0.910) but becomes significant when the 50 students are left out (p < 0.001); its effect is tiny either way (+0.016 points per hour, about 0.1 points across the whole 4–10 hour range), so it has no practical importance.
6. **Other coefficients are stable:** apart from the intercept, no coefficient changes by more than 0.17 points when the 50 students are left out, and every predictor that was significant stays significant.
7. These are **associations**, not proof of cause and effect.

## 10. Alignment with the course material

| Course item | In our work |
| :--- | :--- |
| Lecture: outcome continuous, inputs continuous or discrete | Section 1 |
| Lecture: read the data and display its first rows | `head(df)`, `str(df)` |
| Lecture: scatterplot matrix `pairs()` to check the linear relationship | `regression_pairs.png` |
| Lab: `cor()` between inputs and outcome | Section 3 |
| Lecture/lab: fit with `lm()`, look at `summary()` | `lm(Exam_Score ~ ., data = train)` and `summary(model)` |
| Lecture: interpret numeric coefficients and 0/1 dummy coefficients against the reference case | Section 9 |
| Lecture: m−1 binary variables per category | Factors with explicit reference levels (section 2) |
| Lecture: caution about the intercept and values outside the data | Section 3 |
| Lab: prediction by hand with the coefficients and with `predict()` | Script section 6 (both give 74.1639) |
| *Not in the course files, but required by the project description / README:* training/testing split, R², RMSE, MAE, residual plots | Sections 4, 6 and 8 |
| *Our addition for the 50 students:* flagging by prediction error and one extra `lm()` refit (sensitivity check) | Section 7; uses only `lm()` and `predict()` |

Notes on this alignment: the lab slides 7–8 and the R-output pages of the lecture (pp. 28–32) are screenshots that could not be read here; they were matched from their captions and the text around them, so the interpretation steps should be checked against those images. The previous version of the script also used the `car` package, VIF, a Shapiro-Wilk test, a non-constant-variance test, Cook's distance and a "test adjusted R²"; none of these are in the course material and they were removed.

## 11. Limitations

- **Association, not causation:** the data are observational.
- **50 unexplained students (0.76 %)** with scores 15–30 points above their predictions. They lower R², raise RMSE, slightly bias the main model and make the error distribution non-normal. They were kept in the main model; any decision to remove them should be taken for the whole project.
- **p-values and confidence intervals are approximate** because the residuals are not normal; no robust method was used.
- **The data look unusually regular** (section 7, point 4), so the model's accuracy should not be generalised to real exam results; the origin of the data should be checked.
- **Linearity and additivity:** straight-line effects and no interactions, none were added, to keep the model simple.
- **Dummy coding** treats Low/Medium/High as unordered categories (more parameters, no assumption about spacing).
- **Bounded target:** `Exam_Score` is capped at 100 (values above 100 were set to 100 in preprocessing); the raw file was not available here, so the number of capped rows is unknown. A linear model can predict outside 0–100, but no test prediction exceeded 100.
- **Imputed values:** `Teacher_Quality`, `Parental_Education_Level` and `Distance_from_Home` had missing values replaced by their most frequent category in preprocessing.
- **Single split:** a different seed would give slightly different metrics.
- **Multicollinearity** was checked only with pairwise correlations; **independence** was not tested.

## 12. Output files

| File | Content |
| :--- | :--- |
| `scripts/04_regression_evaluation.R` | Full script (base R only) |
| `outputs/regression_summary.txt` | Printed results summary |
| `outputs/regression_metrics.csv` | R², RMSE, MAE (training, testing, baseline) |
| `outputs/regression_coefficients.csv` | Coefficients of the main model, plus the sensitivity-model estimates and p-values |
| `outputs/regression_sensitivity.csv` | Models A and B compared on the test set |
| `outputs/regression_large_residuals.csv` | The 50 flagged students (row number, all variables, prediction, error) |
| `outputs/regression_pairs.png` | Scatterplot matrix of numeric variables |
| `outputs/regression_actual_vs_predicted.png` | Actual vs predicted, test set (flagged students in red) |
| `outputs/regression_residuals_vs_fitted.png` | Residuals vs fitted (flagged students in red) |
| `outputs/regression_qqplot.png`, `outputs/regression_residual_hist.png` | Normality of residuals |
