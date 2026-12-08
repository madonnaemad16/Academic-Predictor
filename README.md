# Academic Performance Predictor

An end-to-end data analytics and machine learning pipeline built in **R** to predict student exam performance, validate statistical hypotheses, and uncover key academic, behavioral, and socioeconomic drivers.

## Overview

- **Dataset:** [Student Performance Factors (Kaggle)](https://www.kaggle.com/datasets/lainguyn123/student-performance-factors) — ~6,600 records across 20 numerical and categorical attributes.
- **Tech Stack:** R (`tidyverse`, `ggplot2`, `caret`, `rpart`, `cluster`)

## Methodology

1. **Data Preprocessing & Cleaning:** Handling missing values, encoding ordinal/categorical variables, and feature scaling.
2. **Statistical Hypothesis Testing:** Two-sample t-tests and One-way ANOVA to evaluate significant differences across student subgroups (e.g., internet access, parental education).
3. **Exploratory Data Analysis (EDA):** Correlation heatmaps, distributions, scatter plots, and grouped boxplots using `ggplot2`.
4. **Predictive Modeling & Clustering:**
   - **Multiple Linear Regression** for continuous exam score prediction ($R^2$, RMSE, MAE).
   - **Decision Trees (`rpart`)** for interpretable rule-based classification (Accuracy, Precision, Recall, F1-Score).
   - **K-Means Clustering** to segment students into actionable learning profiles using the Elbow Method.

## Repository Structure

```text
academic-performance-predictor/
├── data/       # Raw and cleaned CSV datasets
├── scripts/    # R scripts for cleaning, EDA, hypothesis testing, and modeling
├── outputs/    # Generated plots, charts, and model evaluation summaries
├── docs/       # Project report and methodology documentation
└── README.md
```
