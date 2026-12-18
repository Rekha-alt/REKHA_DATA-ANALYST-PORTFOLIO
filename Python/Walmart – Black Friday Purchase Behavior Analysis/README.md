# Overview

This project analyzes Walmart Black Friday transaction data to understand customer purchasing behavior and identify spending patterns across different demographic and product segments.

The analysis focuses on purchase amounts in relation to gender, marital status, and age groups. It also uses confidence intervals and the Central Limit Theorem (CLT) to evaluate the reliability of estimated average spending.

# Data Source

The dataset contains information on 550,068 Walmart Black Friday transactions. The data includes customer demographics, occupation, city category, product category, and purchase amount.

The data file is stored in this project as:

[walmart_data.csv](Data/walmart_data.csv)

# The Questions

Below are the questions explored in this project:

1. Are women spending more money per transaction than men?
2. What is the distribution of the mean purchase amount for male and female customers?
3. Do the confidence intervals of average male and female spending overlap?
4. How can Walmart use these results to improve marketing and customer engagement?
5. Do married and unmarried customers have significantly different average purchase amounts?
6. How does average purchase amount vary across age groups?

# Tools Used

For this analysis, I used the following tools and libraries:

- **Python:** Used for data loading, cleaning, analysis, and visualization.
- **Pandas:** Used to manipulate and explore the dataset.
- **NumPy:** Used for numerical calculations and sampling.
- **Matplotlib:** Used to create charts and plots.
- **Seaborn:** Used to create distribution and statistical visualizations.
- **SciPy:** Used for confidence interval calculations and hypothesis testing.
- **Jupyter Notebook:** Used to run and document the analysis.
- **Visual Studio Code:** Used to execute and manage the Python project.

# Notebook Link

View my notebook with detailed steps here:

[Walmart_Black_Friday_Analysis.ipynb](Walmart_Black_Friday_Analysis.ipynb)

# Data Preparation and Cleanup

This section outlines the steps taken to prepare the data for analysis.

## Import and Load the Data

I started by importing the required libraries and loading the dataset.

```python
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
```

```python
df = pd.read_csv("Data/walmart_data.csv")
df.head()
```

The dataset contains 550,068 rows and 10 columns.

## Initial Data Inspection

I used the following checks to understand the structure and quality of the data:

- `df.shape`
- `df.info()`
- `df.isnull().sum()`
- `df.nunique()`
- `df.columns`

The data contained no missing values.

## Data Cleanup

The column names were standardized by converting them to lowercase and replacing spaces with underscores.

```python
df.columns = df.columns.str.strip().str.lower().str.replace(" ", "_")
```

The categorical variables were converted to the `category` data type.

```python
categorical_cols = [
    "gender",
    "age",
    "occupation",
    "city_category",
    "stay_in_current_city_years",
    "marital_status",
    "product_category"
]

df[categorical_cols] = df[categorical_cols].astype("category")
```

# The Analysis

The analysis below is divided into the key business questions explored in the notebook.

## 1. Are women spending more money per transaction than men?

To answer this question, I compared the average, median, standard deviation, minimum, maximum, and quartiles of purchase amounts for male and female customers.

```python
df.groupby("gender", observed=True)["purchase"].describe()
```

### Results

- Male average purchase amount: `9437.53`
- Female average purchase amount: `8734.57`
- Male median purchase amount: `8098`
- Female median purchase amount: `7914`
- Male customers show slightly greater variability in purchase amounts.

The difference in average purchase amount is approximately `₹702.96`.

### Hypothesis Test

I used Welch's independent two-sample t-test to check whether the difference in average purchase amounts is statistically significant.

- T-statistic: approximately `46.36`
- P-value: `< 0.001`
- Significance level: `0.05`

Since the p-value is below 0.05, the null hypothesis is rejected. There is a statistically significant difference between the average purchase amounts of male and female transactions.

### Insights

- Male customers spend more per transaction on average than female customers.
- The median purchase amounts are relatively close, but the male average is higher.
- The higher male average is not sufficient by itself to establish a statistically significant difference, so confidence intervals and a hypothesis test were used.

## 2. What is the distribution of the mean purchase amount for male and female customers?

I used random sampling and 1,000 repeated samples to estimate the sampling distribution for each gender. The analysis was repeated using sample sizes of 100, 500, and 1,000 transactions. The code below illustrates the procedure for a sample size of 100; the same procedure was repeated for the other two sample sizes.

```python
female_sample_means = []

for i in range(1000):
    sample = df[df["gender"] == "Female"]["purchase"].sample(
        n=100,
        random_state=42 + i
    )
    female_sample_means.append(sample.mean())

male_sample_means = []

for i in range(1000):
    sample = df[df["gender"] == "Male"]["purchase"].sample(
        n=100,
        random_state=42 + i
    )
    male_sample_means.append(sample.mean())
```

### Results

For female customers:

- Mean of sample means: approximately `8739.18`
- Standard deviation of sample means with sample size 100: approximately `466.21`
- Standard deviation of sample means with sample size 500: approximately `219.09`
- Standard deviation of sample means with sample size 1000: approximately `155.32`

For male customers:

- Mean of sample means: approximately `9445.94`
- Standard deviation of sample means with sample size 100: approximately `498.81`
- Standard deviation of sample means with sample size 500: approximately `219.80`
- Standard deviation of sample means with sample size 1000: approximately `154.76`

### Insights

- As sample size increases, the standard deviation of sample means decreases.
- The sampling distributions are approximately bell-shaped and support the Central Limit Theorem.
- The sample means are concentrated close to the corresponding overall group averages.

## 3. Do the confidence intervals of average male and female spending overlap?

I calculated the 90%, 95%, and 99% confidence intervals for male and female average purchase amounts.

### Results

For female customers:

- 90% confidence interval: approximately `8713.29` to `8755.84`
- 95% confidence interval: approximately `8709.21` to `8759.92`
- 99% confidence interval: approximately `8701.24` to `8767.89`

For male customers:

- 90% confidence interval: approximately `9424.51` to `9450.54`
- 95% confidence interval: approximately `9422.02` to `9453.03`
- 99% confidence interval: approximately `9417.15` to `9457.91`

### Insights

- The male and female confidence intervals do not overlap.
- This supports the conclusion that the two groups have different average purchase amounts.
- As confidence level increases, the intervals become wider.

## 4. How can Walmart use these results to improve marketing and customer engagement?

The gender, age, and product-category findings can support customer targeting and promotion planning.

### Results

- Male customers have the higher average purchase amount.
- The 51+ age group has the highest average purchase amount.
- The 26-35 age group contributes the largest share of transactions.
- Product categories 5, 1, and 8 account for a large proportion of transactions.

### Insights

- Walmart can develop separate promotional campaigns for male and female customer segments.
- Walmart can design targeted campaigns for the 51+ and 26-35 age groups.
- Popular product categories should be prioritized for inventory planning.
- High-value customer segments can be analyzed further for personalized offers.
- Customer purchase history can be used to improve product recommendations.

## 5. Do married and unmarried customers have significantly different average purchase amounts?

I compared the average purchase amount for married and unmarried customers and performed Welch's two-sample t-test.

```python
married_data = df[df["marital_status"] == "Married"]
unmarried_data = df[df["marital_status"] == "Unmarried"]
```

### Results

- Married average purchase amount: approximately `9261.17`
- Unmarried average purchase amount: approximately `9265.91`
- Difference: approximately `₹4.73`
- T-statistic: approximately `-0.344`
- P-value: approximately `0.731`

The p-value is greater than the 0.05 significance level.

### Insights

- The null hypothesis is not rejected.
- There is no statistically significant difference between average purchase amounts of married and unmarried customers.
- Walmart should not rely heavily on marital status for purchase behavior segmentation.

## 6. How does average purchase amount vary across age groups?

I regrouped the original age categories into five broader groups:

- 0–17
- 18–25
- 26–35
- 36–50
- 51+

```python
df["age_group"] = df["age"].astype(str).replace({
    "36-45": "36-50",
    "46-50": "36-50",
    "51-55": "51+",
    "55+": "51+"
})
```

### Results

| Age Group | Average Purchase |
| --- | ---: |
| 0–17 | 8,933.46 |
| 18–25 | 9,169.66 |
| 26–35 | 9,252.69 |
| 36–50 | 9,295.33 |
| 51+ | 9,463.66 |

ANOVA results:

- F-statistic: approximately `50.65`
- P-value: approximately `1.06 × 10^-42`

The p-value is less than the 0.05 significance level.

### Insights

- Average purchase amount generally increases with age.
- The 51+ age group has the highest average purchase amount.
- The ANOVA test shows a statistically significant difference across age groups.
- The 26-35 age group contributes the largest number of transactions.

# Key Findings

- The average purchase amount is approximately `9263.97`, while the median is `8047`.
- Male transactions account for approximately `75.31%` of all transactions.
- Male customers have a higher average purchase amount than female customers.
- The male and female confidence intervals do not overlap.
- The test for gender differences produces a statistically significant result.
- There is no statistically significant difference between married and unmarried spending.
- Average purchase amounts increase gradually across age groups.
- The 51+ group has the highest average purchase amount.
- Product categories 5, 1 and 8 account for a large share of all transactions.

# Limitations

- The dataset contains transaction-level records, and a customer may have made multiple purchases. Therefore, this analysis compares purchase amounts per transaction rather than total spending per individual customer.
- Repeated transactions from the same customer may affect the independence assumption used by statistical tests and confidence intervals.

# Recommendations

1. **Gender-based marketing:** Test separate promotional campaigns for male and female customers.
2. **Age-based targeting:** Develop targeted campaigns for the 26-35 and 51+ groups.
3. **Popular product categories:** Prioritize inventory and promotions for product categories 5, 1 and 8.
4. **Marital status:** Do not rely heavily on marital status for purchasing behavior segmentation.
5. **High-value purchases:** Study high-value transactions to understand product preferences and customer segments.
6. **Personalized campaigns:** Use transaction history to improve recommendations and marketing offers.

# Conclusion

The analysis identifies meaningful patterns in Walmart Black Friday transaction behavior. Male customers spend more per transaction than female customers, and the difference is statistically significant. Married and unmarried customers have nearly identical spending averages. Age groups show a gradual increase in average purchase amount. The 51+ group has the highest average, while the 26-35 group contributes the largest number of transactions. These findings can help Walmart improve customer segmentation, campaign planning, product recommendations, and inventory decisions.