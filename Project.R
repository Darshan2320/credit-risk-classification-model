#Installing the required packages
library(tidyverse) #installing data set reading package
library(lubridate) # To play with date and times efficiently in data set
library(ggplot2) #To create elegant data visualizations
library(dbplyr) #For data manipulation
library(car) #Statistical Toolkit
library(caret) # Splitting data
library(pROC) # To Visualize ROC Curve( Logistic Regression)
library(rpart) # Library used for decision trees
library(rpart.plot) # Visualize the plot of decision trees
#Set working directory
#Reading the data set
portfolio<-read_csv("LuxuryLoanPortfolio.csv")
portfolio

#To view some rows in the data set
head(portfolio)

#Getting the summary statistics of the data set
summary(portfolio)

# Checking the data types
str(portfolio)

#Identifying the missing values
colSums(is.na(portfolio))

#Clean the data
#Handling missing values
portfolio<-portfolio %>%
mutate(
  title=replace_na(title,"Unknown")
  )
colSums(is.na(portfolio))

#Converting the data type
head(portfolio$funded_date)
portfolio<-portfolio %>%
mutate(
  funded_date=dmy(funded_date)
)  
print(portfolio$funded_date)

# Remove Outliers
#Visualize outliers using boxplots
boxplot(portfolio$funded_amount, main="Boxplot of funded amount")
boxplot(portfolio$`loan balance`, main="Boxplot of Loan Balance")

#Remove outliers
remove_outliers <- function(x) {
  Q1 <- quantile(x, 0.25)
  Q3 <- quantile(x, 0.75)
  IQR <- Q3 - Q1
  lower_bound <- Q1 - 1.5 * IQR
  upper_bound <- Q3 + 1.5 * IQR
  return(x >= lower_bound & x <= upper_bound)
}

# Apply the function to both variables and filter out the outliers
cleaned_portfolio <- portfolio %>%
  filter(remove_outliers(funded_amount) & remove_outliers(`loan balance`))

#Visualized boxplots after filtering
boxplot(cleaned_portfolio$funded_amount, main="Boxplot of funded amount")
boxplot(cleaned_portfolio$`loan balance`, main="Boxplot of Loan Balance")

# Summary of the cleaned dataset
summary(cleaned_portfolio)

# Multiple Linear Regression Model 1
multiple_model <- lm(`loan balance` ~ funded_amount + `payments`, data = cleaned_portfolio)
summary(multiple_model)
# Multiple Linear Regression Model 2
multiple_model <- lm(`loan balance` ~ funded_amount + `total past payments`+`interest rate`, data = cleaned_portfolio)
summary(multiple_model)
# Multiple Linear Regression Model 3
multiple_model <- lm(`loan balance` ~ funded_amount + `total past payments`+`duration years`, data = cleaned_portfolio)
summary(multiple_model)


# Checking for multicollinearity Model 3
vif(multiple_model)
#VIF < 5: No multicollinearity issues.
#VIF >= 5: Consider removing or combining variables.

# Performing Residual analysis for multiple regression model 3
par(mfrow = c(2, 2))
plot(multiple_model)

# Checking if interactions improve model Performance
interaction_model <- lm(`loan balance` ~ funded_amount * `duration years` + `total past payments`, data = cleaned_portfolio)
summary(interaction_model)

# Logistic Regression Analysis 

# To perform logistic regression, we first have to find a binary dependent 
#variable

# Assuming a binary variable `high_risk`,i.e. classifying loans is at "high risk"
# if loan balance is greater than 500000
cleaned_portfolio <- cleaned_portfolio %>%
  mutate(
    high_risk = ifelse(`loan balance` > 500000, 1, 0)
  )

# Check the balance of the binary variable
table(cleaned_portfolio$high_risk)

# Splitting the dataset into 80% training and 20% testing data
set.seed(123)
split <- createDataPartition(cleaned_portfolio$high_risk, p = 0.8, list = FALSE)
train_data <- cleaned_portfolio[split, ]
test_data <- cleaned_portfolio[-split, ]

# Performing Logistic Regression Model on Training data
logistic_model<- glm(
  high_risk~ funded_amount+`total past payments`+ `duration years`,
  data=train_data,
  family=binomial
)

#Summary of the logistic training data model
summary(logistic_model)

# Predicting on test data
test_data <- test_data %>%
  mutate(
    predicted_risk = predict(logistic_model, newdata = ., type = "response")
  )

# Evaluating Logistic Model Performance

# Confusion Matrix
confusionMatrix(
  as.factor(ifelse(test_data$predicted_risk>0.5,1,0)),
  as.factor(test_data$high_risk)
)

# Visualizing the ROC Curve
roc_curve<- roc(test_data$high_risk,test_data$predicted_risk)
plot(roc_curve, main = "ROC Curve for Logistic Regression")
auc(roc_curve)

#Decision Trees

# Creating the decision tree model to predict the high_risk
decision_tree_model<-rpart(
  high_risk ~ funded_amount + `total past payments` + `duration years`,
  data = train_data,
  method = "class",
  control = rpart.control(minsplit = 20, cp = 0.01)
)

# Summary of the model 
summary(decision_tree_model)

# Visualize the decision tree model plot
rpart.plot(decision_tree_model,main="Decision tree for Credit risk analysis")

# Evaluating the data on test_data
test_data <- test_data %>%
  mutate(
    predicted_risk_tree = predict(decision_tree_model, newdata = ., type = "class")
  )

# Confusion Matrix for Decision Tree
confusionMatrix(
  as.factor(test_data$predicted_risk_tree),
  as.factor(test_data$high_risk)
)

# Saving the cleaned dataset into the working directory
write.csv(cleaned_portfolio,"cleaned_dataset.csv")

trainControl(
  method = "repeatedcv",
  number = 5,
  repeats = 3,
  classProbs = TRUE,
  summaryFunction = twoClassSummary
)

# Convert outcome to factor for caret
train_data$high_risk_factor <- factor(ifelse(train_data$high_risk == 1, "High", "Low"),
                                      levels = c("Low", "High"))

test_data$high_risk_factor <- factor(ifelse(test_data$high_risk == 1, "High", "Low"),
                                     levels = c("Low", "High"))

# TrainControl for repeated cross-validation with ROC metric
set.seed(123)
ctrl <- trainControl(
  method = "repeatedcv",
  number = 5,
  repeats = 3,
  classProbs = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

# Logistic Regression with CV
logit_cv <- train(
  high_risk_factor ~ funded_amount + `total past payments` + `duration years`,
  data = train_data,
  method = "glm",
  family = binomial,
  metric = "ROC",
  trControl = ctrl
)

logit_cv

library(randomForest)

# Grid for mtry values
rf_grid <- expand.grid(
  mtry = c(2, 3, 4)
)

set.seed(123)
rf_model <- train(
  high_risk_factor ~ funded_amount + `total past payments` + `duration years`,
  data = train_data,
  method = "rf",
  metric = "ROC",
  trControl = ctrl,
  tuneGrid = rf_grid,
  importance = TRUE
)

rf_model
plot(rf_model)

# Ensure test_data has high_risk_factor
test_data$high_risk_factor <- factor(
  ifelse(test_data$high_risk == 1, "High", "Low"),
  levels = c("Low", "High")
)

# Predict probabilities
test_data$logit_prob <- predict(logit_cv, newdata = test_data, type = "prob")[, "High"]

# Convert probabilities → predicted class
test_data$logit_pred <- ifelse(test_data$logit_prob > 0.5, "High", "Low")

# Convert to factor WITH SAME LEVELS
test_data$logit_pred <- factor(test_data$logit_pred, levels = c("Low", "High"))

str(test_data[, c("logit_pred", "high_risk_factor")])

confusionMatrix(
  test_data$logit_pred,
  test_data$high_risk_factor,
  positive = "High"
)

library(caret)
library(pROC)
library(dplyr)

## 1. Ensure outcome factor is correct ---------------------------

test_data$high_risk_factor <- factor(
  ifelse(test_data$high_risk == 1, "High", "Low"),
  levels = c("Low", "High")
)

## 2. LOGISTIC REGRESSION predictions ---------------------------

# Probabilities
test_data$logit_prob <- predict(logit_cv, newdata = test_data, type = "prob")[, "High"]

# Class labels (0.5 cutoff)
test_data$logit_pred <- ifelse(test_data$logit_prob > 0.5, "High", "Low")
test_data$logit_pred <- factor(test_data$logit_pred, levels = c("Low", "High"))

## 3. RANDOM FOREST predictions --------------------------------

# Probabilities
test_data$rf_prob <- predict(rf_model, newdata = test_data, type = "prob")[, "High"]

# Class labels
test_data$rf_pred <- ifelse(test_data$rf_prob > 0.5, "High", "Low")
test_data$rf_pred <- factor(test_data$rf_pred, levels = c("Low", "High"))

## 4. Quick sanity check ---------------------------------------

str(test_data[, c("high_risk_factor", "logit_pred", "rf_pred")])

# Logistic Regression
logit_cm <- confusionMatrix(
  test_data$logit_pred,
  test_data$high_risk_factor,
  positive = "High"
)
logit_cm

# Random Forest
rf_cm <- confusionMatrix(
  test_data$rf_pred,
  test_data$high_risk_factor,
  positive = "High"
)
rf_cm

## LOGIT metrics
logit_accuracy    <- logit_cm$overall["Accuracy"]
logit_sensitivity <- logit_cm$byClass["Sensitivity"]
logit_specificity <- logit_cm$byClass["Specificity"]
logit_auc <- auc(roc(
  test_data$high_risk_factor,
  test_data$logit_prob,
  levels = c("Low", "High")
))

## RF metrics
rf_accuracy    <- rf_cm$overall["Accuracy"]
rf_sensitivity <- rf_cm$byClass["Sensitivity"]
rf_specificity <- rf_cm$byClass["Specificity"]
rf_auc <- auc(roc(
  test_data$high_risk_factor,
  test_data$rf_prob,
  levels = c("Low", "High")
))

## Comparison table
model_comparison <- data.frame(
  Model       = c("Logistic Regression", "Random Forest"),
  Accuracy    = c(logit_accuracy, rf_accuracy),
  Sensitivity = c(logit_sensitivity, rf_sensitivity),
  Specificity = c(logit_specificity, rf_specificity),
  AUC         = c(logit_auc, rf_auc)
)

model_comparison <- model_comparison %>%
  mutate(
    Accuracy    = round(Accuracy, 4),
    Sensitivity = round(Sensitivity, 4),
    Specificity = round(Specificity, 4),
    AUC         = round(AUC, 4)
  )

model_comparison

