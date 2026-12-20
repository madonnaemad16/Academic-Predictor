# ============================================================
# Academic Predictor - Part 1: Data Preprocessing & Cleaning
# Dataset: Student Performance Factors (Kaggle)
# Run this script with the working directory set to the repo folder
# (open the project in RStudio, or use setwd() below)
# ============================================================

# setwd("C:/ASU/Fall_2026/Big data/Academic-Predictor")
# getwd()

# read data from csv file and insert NA in empty cells
student_data <- read.csv("data/StudentPerformanceFactors.csv", na.strings = "", header = TRUE)

# ---------------- 1. Understand the data ----------------

# view it's dimensions
dim(student_data)

# look at columns names
names(student_data)

# To provide a useful summary of dataset structure
str(student_data)

# Display summary statistics for the dataset
summary(student_data)

# ---------------- 2. Missing values ----------------

# count the NA values in each column
colSums(is.na(student_data))

# look at the values of the columns that have NA before filling them
table(student_data$Teacher_Quality)
table(student_data$Parental_Education_Level)
table(student_data$Distance_from_Home)

# Add a default value = "Medium" (the most common value) in case Teacher_Quality is NULL
student_data$Teacher_Quality[is.na(student_data$Teacher_Quality)] <- "Medium"

# Add a default value = "High School" (the most common value) in case Parental_Education_Level is NULL
student_data$Parental_Education_Level[is.na(student_data$Parental_Education_Level)] <- "High School"

# Add a default value = "Near" (the most common value) in case Distance_from_Home is NULL
student_data$Distance_from_Home[is.na(student_data$Distance_from_Home)] <- "Near"

# If you want to omit rows that contain Null values instead of filling them
# student_data <- na.omit(student_data)

# check that no NA values are left
colSums(is.na(student_data))

# ---------------- 3. Invalid values ----------------

# Exam score should be between 0 and 100, show the rows outside this range
student_data[student_data$Exam_Score > 100, ]

# To replace any exam score above 100 with 100
student_data$Exam_Score[student_data$Exam_Score > 100] <- 100

# Attendance is a percentage so it should be between 0 and 100
student_data[student_data$Attendance < 0 | student_data$Attendance > 100, ]

# Sleep hours should be between 0 and 24
student_data[student_data$Sleep_Hours < 0 | student_data$Sleep_Hours > 24, ]

# To remove negative values from Hours_Studied (if any)
student_data$Hours_Studied[student_data$Hours_Studied < 0] <- student_data$Hours_Studied[student_data$Hours_Studied < 0] * (-1)

# ---------------- 4. Duplicates ----------------

# count the duplicated rows
sum(duplicated(student_data))

# To remove duplicated rows (if any)
student_data <- student_data[!duplicated(student_data), ]

# ---------------- 5. Inconsistent text values ----------------

# To remove extra spaces from the text columns
text_cols <- sapply(student_data, is.character)
student_data[text_cols] <- lapply(student_data[text_cols], trimws)

# To remove inconsistency in Yes/No columns (e.g. "Y" or "N")
student_data$Internet_Access[student_data$Internet_Access == "Y"] <- "Yes"
student_data$Internet_Access[student_data$Internet_Access == "N"] <- "No"
student_data$Extracurricular_Activities[student_data$Extracurricular_Activities == "Y"] <- "Yes"
student_data$Extracurricular_Activities[student_data$Extracurricular_Activities == "N"] <- "No"
student_data$Learning_Disabilities[student_data$Learning_Disabilities == "Y"] <- "Yes"
student_data$Learning_Disabilities[student_data$Learning_Disabilities == "N"] <- "No"

# ---------------- 6. Convert text columns to factors ----------------

# Low / Medium / High columns (ordered levels)
student_data$Parental_Involvement <- factor(student_data$Parental_Involvement, levels = c("Low", "Medium", "High"))
student_data$Access_to_Resources <- factor(student_data$Access_to_Resources, levels = c("Low", "Medium", "High"))
student_data$Motivation_Level <- factor(student_data$Motivation_Level, levels = c("Low", "Medium", "High"))
student_data$Family_Income <- factor(student_data$Family_Income, levels = c("Low", "Medium", "High"))
student_data$Teacher_Quality <- factor(student_data$Teacher_Quality, levels = c("Low", "Medium", "High"))

# Other ordered columns
student_data$Parental_Education_Level <- factor(student_data$Parental_Education_Level, levels = c("High School", "College", "Postgraduate"))
student_data$Distance_from_Home <- factor(student_data$Distance_from_Home, levels = c("Near", "Moderate", "Far"))
student_data$Peer_Influence <- factor(student_data$Peer_Influence, levels = c("Negative", "Neutral", "Positive"))

# Yes / No and other categorical columns
student_data$Extracurricular_Activities <- factor(student_data$Extracurricular_Activities, levels = c("No", "Yes"))
student_data$Internet_Access <- factor(student_data$Internet_Access, levels = c("No", "Yes"))
student_data$Learning_Disabilities <- factor(student_data$Learning_Disabilities, levels = c("No", "Yes"))
student_data$School_Type <- factor(student_data$School_Type)
student_data$Gender <- factor(student_data$Gender)

# ---------------- 7. Encoding (numbers for the models) ----------------

# make a copy of the data where the ordered columns become numbers (Low = 1, Medium = 2, High = 3, ...)
encoded_data <- student_data
ordered_cols <- c("Parental_Involvement", "Access_to_Resources", "Motivation_Level", "Family_Income",
                  "Teacher_Quality", "Parental_Education_Level", "Distance_from_Home", "Peer_Influence")
encoded_data[ordered_cols] <- lapply(encoded_data[ordered_cols], as.numeric)

# Yes = 1, No = 0
encoded_data$Extracurricular_Activities <- ifelse(encoded_data$Extracurricular_Activities == "Yes", 1, 0)
encoded_data$Internet_Access <- ifelse(encoded_data$Internet_Access == "Yes", 1, 0)
encoded_data$Learning_Disabilities <- ifelse(encoded_data$Learning_Disabilities == "Yes", 1, 0)

# Private = 1, Public = 0 / Male = 1, Female = 0
encoded_data$School_Type <- ifelse(encoded_data$School_Type == "Private", 1, 0)
encoded_data$Gender <- ifelse(encoded_data$Gender == "Male", 1, 0)

# ---------------- 8. Feature scaling ----------------

# scale the numeric columns (mean = 0, sd = 1) except the target Exam_Score
scaled_data <- encoded_data
feature_cols <- names(scaled_data)[names(scaled_data) != "Exam_Score"]
scaled_data[feature_cols] <- scale(scaled_data[feature_cols])

# ---------------- 9. Training set and test set (as in Lab 7) ----------------

# 70% of the students are used to train the model and 30% to test it on unseen students

# fix the random seed so the split is the same every time the script runs
set.seed(42)

# give every row the number 1 (70% chance) or 2 (30% chance)
ind <- sample(2, nrow(encoded_data), prob = c(0.7, 0.3), replace = TRUE)

# rows with 1 are the training set, rows with 2 are the test set
train_data <- encoded_data[ind == 1, ]
test_data <- encoded_data[ind == 2, ]

# check the size of each set and that both sets have a similar average exam score
dim(train_data)
dim(test_data)
mean(train_data$Exam_Score)
mean(test_data$Exam_Score)

# ---------------- 10. Final check & export ----------------

# check the cleaned data
dim(student_data)
str(student_data)
summary(student_data)

# Write to csv files
# cleaned_data.csv -> text categories, for EDA and plots
write.csv(student_data, "data/cleaned_data.csv", row.names = FALSE)
# encoded_data.csv -> all columns are numbers, for regression
write.csv(encoded_data, "data/encoded_data.csv", row.names = FALSE)
# scaled_data.csv -> encoded + scaled, for K-Means clustering
write.csv(scaled_data, "data/scaled_data.csv", row.names = FALSE)
# train_data.csv / test_data.csv -> encoded data split 70/30, for regression
write.csv(train_data, "data/train_data.csv", row.names = FALSE)
write.csv(test_data, "data/test_data.csv", row.names = FALSE)
