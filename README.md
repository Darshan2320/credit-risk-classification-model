# Credit Risk Analysis: Luxury Loan Portfolio

A credit risk classification project that analyzes a portfolio of luxury loans (boats, planes, and real estate over $1M) in New York City, using linear regression, logistic regression, and decision trees to identify high-risk loans with up to 98.3% accuracy.


---

## Problem Statement

Credit risk analysis helps financial institutions assess the likelihood that a borrower will default, informing lending decisions and risk management strategy. Luxury loans carry elevated risk due to high loan amounts and the potential for collateral value to decline. This project builds and compares multiple models to classify loans as high-risk or low-risk based on funding, payment, and duration characteristics.

---

## Dataset

**Source:** [Luxury Loan Portfolio (Kaggle)](https://www.kaggle.com/datasets/anandaramg/luxury-loan-portfolio)

Loans issued in NYC for properties valued over $1M, with variables including funded amount, loan balance, interest rate, payment history, and loan duration. After cleaning and outlier removal, funded amounts ranged from $440,000 to $2,976,000 (mean $1,358,969), with loan balances ranging from $197,850 to $2,582,290.

---

## Approach

**Data Cleaning**
- Handled missing values, converted date formats, and removed outliers using IQR-based filtering
- Verified data quality with summary statistics before and after cleaning

**Linear Regression** (predicting loan balance)
- Built 3 progressive models; the final model (funded amount, total past payments, duration years) achieved an adjusted R² of 0.958
- Checked for multicollinearity (all VIF < 5) and validated residual diagnostics

**Logistic Regression** (classifying high-risk vs. low-risk loans, defined as loan balance > $500,000)
- Split data 80/20 train/test
- Achieved 97.6% accuracy with an AUC of 0.998

**Decision Tree** (same classification task)
- Achieved 98.3% accuracy, with funded amount and total past payments as the most influential predictors

---

## Results

| Model | Accuracy | Sensitivity | Specificity | AUC |
|---|---|---|---|---|
| Logistic Regression | 97.6% | 96.0% | 97.8% | 0.998 |
| Decision Tree | 98.3% | 92.0% | 98.9% | 0.97 |

Both models showed strong ability to distinguish high-risk from low-risk loans, with funded amount, total past payments, and loan duration as the most predictive features.

---

## Business Implications

- Lenders can use these models to automate initial risk classification, tightening credit evaluation for high-risk applicants
- High-risk loans tend to have shorter durations and lower funded amounts, informing tailored loan terms or pricing
- Integrating models into lending platforms could improve portfolio risk management and reduce default exposure

---

## Repository Structure

```
credit-risk-luxury-loan-portfolio/
├── Project.R              # Full analysis: cleaning, regression, classification models
├── LuxuryLoanPortfolio.csv # Source dataset
├── Project_Report.pdf     # Full written report with methodology and results
└── README.md
```

---

## Tools

R (tidyverse, caret, pROC, rpart, rpart.plot, car), Tableau (visualization)

---

## Skills Demonstrated

- **Data Cleaning & Validation** — Handling missing values, outlier detection (IQR method), and data type conversion
- **Statistical Modeling** — Multiple linear regression with multicollinearity and residual diagnostics
- **Classification Modeling** — Logistic regression and decision trees with train/test validation
- **Model Evaluation** — Confusion matrices, ROC/AUC analysis, sensitivity/specificity tradeoffs
- **Business Translation** — Connecting statistical results to lending and risk management recommendations

---

## License

MIT — use freely, attribution appreciated.
