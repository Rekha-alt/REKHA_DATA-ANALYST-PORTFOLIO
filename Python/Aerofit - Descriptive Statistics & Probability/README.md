# AeroFit Treadmill Customer Analysis

## Project Overview

AeroFit is a fitness equipment company offering products such as treadmills, exercise bikes, gym equipment, and fitness accessories.

This project analyzes customer characteristics associated with three AeroFit treadmill models — **KP281, KP481, and KP781** — to understand differences in customer profiles and product preferences.

The analysis focuses on **Exploratory Data Analysis (EDA), customer profiling, correlation analysis, and probability analysis** to identify patterns that can support customer targeting and product positioning.

---

## Business Problem

The AeroFit market research team wants to understand the characteristics of customers purchasing each treadmill model.

The key objectives are to:

* Create customer profiles for each treadmill product.
* Understand how customer characteristics vary across products.
* Analyze relationships between demographic and behavioral variables.
* Calculate marginal, conditional, and joint probabilities.
* Identify customer segments associated with different treadmill models.
* Generate business insights from the analysis.

---

## Dataset

The dataset contains information about **180 customers** who purchased an AeroFit treadmill.

| Feature       | Description                                                              |
| ------------- | ------------------------------------------------------------------------ |
| Product       | Treadmill purchased: KP281, KP481, or KP781                              |
| Age           | Customer age in years                                                    |
| Gender        | Male or Female                                                           |
| Education     | Years of education                                                       |
| MaritalStatus | Single or Partnered                                                      |
| Usage         | Average number of times the customer plans to use the treadmill per week |
| Fitness       | Self-rated fitness level from 1 to 5                                     |
| Income        | Annual income in USD                                                     |
| Miles         | Average miles the customer expects to walk/run per week                  |

### Product Portfolio

| Product | Positioning           |  Price |
| ------- | --------------------- | -----: |
| KP281   | Entry-level treadmill | $1,500 |
| KP481   | Mid-level treadmill   | $1,750 |
| KP781   | Advanced treadmill    | $2,500 |

---

## Tools & Libraries

* Python
* Pandas
* NumPy
* Matplotlib
* Seaborn

---

## Analysis Performed

### 1. Data Understanding

* Loaded the dataset using Pandas.
* Checked dataset dimensions and data types.
* Examined descriptive statistics.
* Checked for missing values.
* Checked for duplicate records.
* Converted categorical columns to the `category` data type.

**Dataset size:** 180 rows × 9 columns

**Missing values:** None

**Duplicate records:** None

---

### 2. Outlier Analysis

Boxplots and descriptive statistics were used to identify unusual observations in:

* Age
* Usage
* Income
* Fitness
* Miles

Income showed the most noticeable variation, with several high-income observations. Usage and Miles also contained high-value observations representing highly active customers.

---

## Questions Explored

### 1. What does the overall customer base look like?

The analysis examined customer distributions across:

* Product
* Age
* Gender
* Education
* Marital Status
* Usage
* Income
* Fitness
* Miles

**Key findings:**

* KP281 has the highest number of purchases with **80 customers**.
* KP481 has **60 customers**.
* KP781 has **40 customers**.
* There are **104 male** and **76 female** customers.
* There are **107 partnered** and **73 single** customers.
* Fitness rating 3 is the most common rating.
* Most customers use the treadmill around **3–4 times per week**.

---

### 2. How are customers distributed across products?

```python
df['Product'].value_counts(normalize=True)*100
```

### Result

The marginal probabilities of product purchase are:

| Product | Probability |
| ------- | ----------: |
| KP281   |       44.4% |
| KP481   |       33.3% |
| KP781   |       22.2% |

KP281 accounts for the largest share of purchases, followed by KP481 and KP781.

---

### 3. What factors are correlated with each other?

A Pearson correlation analysis was performed on the numerical variables.
```python
numeric_df = df.select_dtypes(include='number')
plt.figure(figsize=(10,5))
sns.heatmap(numeric_df.corr(), annot=True, cmap='rainbow')
plt.title("Correlation Heatmap (Numerical Features Only)")
plt.show()
```

### Result
Important positive correlations identified include:

| Variables          | Correlation |
| ------------------ | ----------: |
| Fitness & Miles    |        0.79 |
| Usage & Miles      |        0.76 |
| Education & Income |        0.63 |
| Usage & Fitness    |        0.67 |
| Age & Income       |        0.51 |
| Usage & Income     |        0.52 |
| Fitness & Income   |        0.54 |
| Income & Miles     |        0.54 |

The strongest relationships are between **Fitness & Miles** and **Usage & Miles**, indicating that more frequent treadmill users tend to report higher fitness levels and higher expected weekly mileage.

---

### 4. Does gender influence product preference?

Conditional probabilities were calculated using gender.

| Gender | KP281 | KP481 | KP781 |
| ------ | ----: | ----: | ----: |
| Female | 52.6% | 38.2% |  9.2% |
| Male   | 38.5% | 29.8% | 31.7% |

KP281 is the most common choice among female customers, while male customers are more evenly distributed across the three models.

Among KP781 buyers, approximately **82% are male and 18% are female**.

---

### 5. Does marital status influence product preference?

| Marital Status | KP281 | KP481 | KP781 |
| -------------- | ----: | ----: | ----: |
| Single         | 43.8% | 32.9% | 23.3% |
| Partnered      | 44.9% | 33.6% | 21.5% |

Product preference is relatively similar between single and partnered customers, with KP281 being the most common choice for both groups.

---

### 6. Does fitness level relate to product choice?

Fitness level shows a noticeable relationship with product preference.

Among customers with a fitness rating of **5**, approximately **94% purchased KP781**.

In comparison:

* Customers with fitness ratings of 1 or 2 did not purchase KP781.
* Customers with fitness rating 3 primarily purchased KP281 or KP481.
* KP781 is much more common among customers with higher fitness ratings.

This suggests that fitness level is an important characteristic for differentiating the customer profiles of the three products.

---

### 7. How does income vary across treadmill products?

Average customer income by product:

| Product | Average Income |
| ------- | -------------: |
| KP281   |        $46,418 |
| KP481   |        $48,974 |
| KP781   |        $75,442 |

KP781 customers have a substantially higher average income than customers purchasing KP281 and KP481.

The analysis also showed that KP781 customers generally have higher usage and fitness levels.

---

### 8. How does treadmill usage differ across products?

Average weekly usage:

| Product | Average Usage |
| ------- | ------------: |
| KP281   |    3.09 times |
| KP481   |    3.07 times |
| KP781   |    4.78 times |

KP781 customers report considerably higher expected weekly usage compared with KP281 and KP481 customers.

---

### 9. How does fitness level differ across products?

Average fitness rating:

| Product | Average Fitness |
| ------- | --------------: |
| KP281   |            2.96 |
| KP481   |            2.90 |
| KP781   |            4.63 |

KP781 customers have a much higher average self-rated fitness level than customers purchasing the other two models.

---

### 10. How does expected weekly mileage differ across products?

The analysis found:

* KP281 customers generally report lower weekly mileage.
* KP481 customers show moderate expected usage.
* KP781 customers report the highest weekly mileage and the widest variation.

The IQR of weekly miles is:

| Product |      IQR |
| ------- | -------: |
| KP281   | 28 miles |
| KP481   | 42 miles |
| KP781   | 80 miles |

---

## Customer Profiles

Based on the analysis, the three products show different customer characteristics.

### KP281

* Most purchased model.
* Attracts a broad customer base.
* Common among customers with moderate fitness levels.
* Customers generally have lower income compared with KP781 buyers.
* Lower expected weekly mileage and usage compared with KP781.

### KP481

* Mid-level product with the second-highest number of purchases.
* Primarily purchased by customers with moderate fitness levels.
* Customer income and usage are similar to KP281 customers.
* Shows moderate expected weekly mileage.

### KP781

* Least purchased model in the dataset.
* Customers have substantially higher average income.
* Highest average usage.
* Highest average fitness rating.
* Highest expected weekly mileage.
* Strongly associated with customers reporting higher fitness levels.

---

## Key Business Insights

1. **KP281 is the most popular model**, accounting for approximately 44% of purchases.

2. **KP781 customers differ noticeably from KP281 and KP481 customers**, particularly in income, usage, fitness, and expected weekly mileage.

3. **Fitness and treadmill usage are strongly related to expected weekly mileage**, with correlations of 0.79 and 0.76 respectively.

4. **Income is higher among KP781 customers**, with an average income of approximately $75.4K compared with approximately $46.4K for KP281 customers.

5. **KP781 is strongly associated with highly fit customers.** About 94% of customers with a fitness rating of 5 purchased KP781.

6. **Gender differences are visible in product preference.** KP781 buyers are predominantly male, while KP281 has a more balanced gender distribution.

7. **Marital status shows relatively similar product preferences**, with both single and partnered customers showing the highest preference for KP281.

8. **Customer usage is generally moderate**, with 3 and 4 times per week being the most common usage levels.

---

## Business Recommendations

* Position **KP281 and KP481** toward customers looking for entry-level and mid-level treadmill options.
* Position **KP781** toward customers with higher fitness levels, higher expected usage, and higher income.
* Use customer characteristics such as **fitness, income, usage, and expected mileage** when developing product-specific marketing campaigns.
* Consider gender-specific messaging where the analysis shows meaningful differences in product preference.
* Use customer profiling to recommend treadmill models based on individual customer characteristics.

---

## Conclusion

The analysis shows that AeroFit's treadmill customers are not homogeneous across the three products.

**KP281** has the broadest customer appeal and the highest purchase volume, while **KP781** is associated with customers who report higher income, fitness, usage, and expected weekly mileage. **KP481** occupies an intermediate position across several customer characteristics.

Overall, **customer profiling and probability analysis provide useful ways to understand product preferences and identify characteristics associated with different treadmill models.**

---


