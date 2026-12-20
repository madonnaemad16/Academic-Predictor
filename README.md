# Academic Predictor

An end-to-end data analytics and machine learning pipeline built in **R** to predict student exam performance, validate statistical hypotheses, and uncover key academic, behavioral, and socioeconomic drivers.

## Overview

- **Dataset:** [Student Performance Factors (Kaggle)](https://www.kaggle.com/datasets/lainguyn123/student-performance-factors) — ~6,600 records across 20 numerical and categorical attributes.
- **Tech Stack:** R, following the course labs (base R graphics, `lattice`, `cluster`)
- **Methodology:** the six phases of the Data Analytics Lifecycle (Discovery → Data Preparation → Model Planning → Model Building → Communicate Results → Operationalize)

## Methodology

1. **Data Preprocessing & Cleaning:** Handling missing values, encoding ordinal/categorical variables, feature scaling, and a 70/30 train/test split.
2. **Statistical Hypothesis Testing:** Welch two-sample t-tests, one-way ANOVA with Tukey's HSD, and a correlation test (internet access, learning disabilities, school type, parental involvement, motivation, hours studied).
3. **Exploratory Data Analysis (EDA):** Distributions, correlation dot chart, scatter plots, pairs plot, grouped boxplots and bar charts using base R graphics.
4. **Predictive Modeling & Clustering:**
   - **Multiple Linear Regression** for continuous exam score prediction ($R^2$, RMSE, MAE).
   - **K-Means Clustering** to segment students into actionable learning profiles using the Elbow Method.

## Repository Structure

```text
academic-predictor/
├── data/       # Raw, cleaned, encoded, scaled CSVs and the train/test split
├── scripts/    # R scripts (run in the order below)
├── plots/      # EDA charts
├── outputs/    # Hypothesis-test and K-Means charts
├── docs/       # Project documentation and presentation
└── README.md
```

## How to Run

Open `Academic-Predictor.Rproj` in RStudio and run the scripts in this order:

| Script | Step |
|---|---|
| `scripts/01_preprocessing.R` | Cleaning, encoding, scaling, train/test split |
| `scripts/EDA_member2.R` | Exploratory data analysis |
| `scripts/03_hypothesis_tests.R` | t-tests, ANOVA + Tukey, correlation test |
| `scripts/04_linear_regression.R` | Multiple linear regression (`lm`) and evaluation |
| `scripts/05_kmeans_clustering.R` | K-Means clustering |

Packages: `lattice` (hypothesis tests), `cluster` (K-Means silhouette score).

## Train/Test Split (for the regression part)

`scripts/01_preprocessing.R` splits the students 70/30 at random, as in Lab 7, with `set.seed(42)`:

- `data/train_data.csv`: 4,584 students (70%), to fit `lm(Exam_Score ~ ., data = train_data)`
- `data/test_data.csv`: 2,023 students (30%), to report R², RMSE and MAE on students the model has not seen

Both files contain the encoded data (all columns are numbers, not scaled).
