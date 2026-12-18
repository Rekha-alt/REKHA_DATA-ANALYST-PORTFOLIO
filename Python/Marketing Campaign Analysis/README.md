# Overview

This project analyzes marketing campaign data from **2,240 customers of Maven Marketing**. The analysis explores customer profiles, product spending, purchasing channels, and marketing campaign responses to understand customer behavior and identify key patterns in the data.

# Data Source

The dataset is sourced from [Maven Analytics](https://mavenanalytics.io/data-playground) and is included in this project as `marketing_campaign.csv`. It contains information about customer profiles, product spending, purchasing channels, and marketing campaign responses for 2,240 customers.

# The Questions

Below are the business questions explored in this project:

1. What factors are significantly related to the number of web purchases?
2. Which marketing campaign is most successful?
3. What does the average customer look like for this company?
4. Which product categories have the highest average customer spending?
5. Which channels are underperforming?

# Tools & Libraries

For this analysis, I used the following tools and Python libraries:

* **Python:** Used for data analysis and exploration.
* **Pandas:** Used for data manipulation, cleaning, and analysis.
* **NumPy:** Used for numerical operations and data cleaning.
* **Matplotlib:** Used for creating visualizations.
* **Seaborn:** Used for creating statistical visualizations.
* **Jupyter Notebook:** Used to perform and document the analysis.
* **Visual Studio Code:** Used to develop and run the notebook.

# Notebook Link

View the complete analysis here:

[marketing_campaign_analysis.ipynb](marketing_campaign_analysis.ipynb)

# Data Preparation and Cleanup

This section covers the steps taken to inspect and prepare the dataset before analysis.

## Import & Load Data

I started by importing the required Python libraries and loading the marketing campaign dataset.

## Initial Data Exploration

The dataset was examined using basic Pandas functions to understand its structure and characteristics, including:

* Number of rows and columns
* Data types
* Summary statistics
* Missing values
* Duplicate records

The dataset contains **2,240 customers and 28 columns**.

## Data Cleaning

The following data preparation steps were performed:

* Standardized column names by converting them to lowercase and removing unnecessary spaces.
* Converted `Dt_Customer` to a datetime format.
* Created an `age` column from `year_birth`.
* Checked for duplicate records.
* Investigated missing values in `income`.
* Identified `666666` as a suspicious income value(outlier) and replaced it with `NaN`.
* Investigated unusual income and age values during the outlier analysis.

# The Analysis

The analysis focuses on five business questions related to customer behavior, campaign performance, product spending, and purchasing channels.

## 1. What factors are significantly related to the number of web purchases?

To identify which factors are associated with the number of web purchases, I calculated the Pearson correlation coefficient and p-value for each factor.

The analysis was used to measure:

- Strength and direction of the relationship
- Statistical significance of the correlation

```python
from scipy.stats import pearsonr

results = []

for factor in factors:
    temp = df_web[[factor, 'numwebpurchases']].dropna()
    corr, p_value = pearsonr(temp[factor], temp['numwebpurchases'])
    
    results.append({
        'Factor': factor,
        'Correlation': corr,
        'P-value': p_value
    })

results_df = pd.DataFrame(results).sort_values('Correlation', ascending=False)
results_df['Correlation'] = results_df['Correlation'].round(3)

plt.figure(figsize=(8, 6))

ax = sns.barplot(
    data=results_df,
    x='Correlation',
    y='Factor',
    width=0.6
)

plt.title('Correlation with Number of Web Purchases')
plt.xlabel('Pearson Correlation')
plt.ylabel('Factor')
plt.axvline(0, color='black', linewidth=0.8)
ax.margins(x=0.1)

for n, v in enumerate(results_df['Correlation']):
    ax.text(
        v + 0.005 if v >= 0 else v - 0.005,
        n,
        f'{v:.2f}',
        va='center',
        ha='left' if v >= 0 else 'right'
    )

plt.tight_layout()
plt.show()
```
### Result

![Factors Related to the Number of Web Purchases](images/factors_affecting_web_purchases.png)

**Bar graph showing the correlation between selected factors and the number of web purchases, highlighting the strength and direction of each relationship.**

### Insights

- **Wine spending** has the strongest positive relationship with web purchases (**r = 0.54**), indicating that customers with higher wine spending also tend to have more web purchases.

- **Store purchases** and income also show moderate positive relationships with web purchases (**r = 0.50** and **r = 0.459**, respectively).

- **Age** has a weak positive relationship with web purchases (**r = 0.154**), while recency has no statistically significant relationship (**r = -0.01**, **p = 0.6158**).

- **Monthly web visits** have a statistically significant but very weak negative relationship with web purchases (**r = -0.06**, **p = 0.0078**), indicating little practical linear association.

## 2. Which marketing campaign is most successful??

To compare campaign performance, I used acceptance rate as the primary measure of campaign success, along with the number of customers who accepted each campaign.

```python
campaign_df = df[[
    'acceptedcmp1', 'acceptedcmp2', 'acceptedcmp3',
    'acceptedcmp4', 'acceptedcmp5', 'response'
]].rename(columns={
    'acceptedcmp1': 'Campaign_1',
    'acceptedcmp2': 'Campaign_2',
    'acceptedcmp3': 'Campaign_3',
    'acceptedcmp4': 'Campaign_4',
    'acceptedcmp5': 'Campaign_5',
    'response': 'Campaign_6'
})

campaign_results = pd.DataFrame({
    'Accepted Customers': campaign_df.sum(),
    'Acceptance Rate (%)': (campaign_df.mean() * 100).round(2)
}).sort_values('Acceptance Rate (%)', ascending=False)

ax = sns.barplot(
    data=campaign_results.reset_index(),
    x='Acceptance Rate (%)',
    y='index',
    hue='Accepted Customers',
    palette='crest',
    legend=False
)

for n, v in enumerate(campaign_results['Acceptance Rate (%)']):
    ax.text(v + 0.2, n, f'{v:.2f}%', va='center')

ax.margins(x=0.14)
plt.title('Campaign Acceptance Rate')
plt.xlabel('Acceptance Rate (%)')
plt.ylabel('Campaign')
plt.show()
```
### Results

![Most Successful Marketing Campaign](images/marketing_campaign.png)
**Bar graph comparing the acceptance rates of the six marketing campaigns, highlighting the campaign with the highest acceptance rate.**

### Insights

* The **Campaign_6** had the highest acceptance rate at **14.91%**, with **334 customers** accepting the offer.
* Among the earlier campaigns, **Campaign_4** had the highest acceptance rate at **7.46%**, followed by **Campaign_5** and **Campaign_3**, both at **7.28%**.
* **Campaign_1** had a slightly lower acceptance rate of **6.43%**.
* **Campaign_2** had the lowest acceptance rate at **1.34%**, with only **30 customers** accepting the offer.

## 3. What does the average customer look like?

To create a customer profile, I analyzed numerical and categorical customer characteristics.
```python
def average_customer_profile(df):
    
    # Calculate averages for numerical fields
    avg_age = df['age'].mean().round(1)
    avg_income = df['income'].mean().round(2)
    avg_kidhome = df['kidhome'].mean().round(2)
    avg_teenhome = df['teenhome'].mean().round(2)
    avg_recency = df['recency'].mean().round(1)

    # Find the most common values for categorical fields
    common_education = df['education'].mode()[0]
    common_marital = df['marital_status'].mode()[0]
    top_country = df['country'].value_counts().idxmax()

    # Display the average customer profile
    print(
        f"Average Customer Profile:\n"
        f"- Age: {avg_age} years\n"
        f"- Income: {avg_income} per year\n"
        f"- Children at home: {avg_kidhome}\n"
        f"- Teenagers at home: {avg_teenhome}\n"
        f"- Days since last purchase: {avg_recency}\n"
        f"- Most common education level: {common_education}\n"
        f"- Most common marital status: {common_marital}\n"
        f"- Most customers are from: {top_country}"
    )

average_customer_profile(df)
```

### Results

* Average age: **45.2 years**
* Average yearly income: **$51,969.86**
* Average children at home: **0.44**
* Average teenagers at home: **0.51**
* Average recency: **49.1 days**
* Most common education level: **Graduation**
* Most common marital status: **Married**
* Most customers are from: **Spain**

### Insights

* The typical customer is around **45 years old** with an average yearly income of approximately **$51,970**.
* Most customers have a **Graduation-level education** and are **Married**.
* Customers have an average of **0.44 children** and **0.51 teenagers** at home.
* The average recency is approximately **49 days**.
* Spain has the largest number of customers in the dataset.

## 4. Which product categories have the highest average customer spending?

To compare product preferences, I calculated the average amount spent per customer across the six product categories.

```python
products = [
    'mntwines', 'mntfruits', 'mntmeatproducts',
    'mntfishproducts', 'mntsweetproducts', 'mntgoldprods'
]

avg_spending = df[products].mean().round(2).sort_values(ascending=False)

ax = sns.barplot(
    x=avg_spending.values,
    y=avg_spending.index,
    hue=avg_spending.index,
    palette='Blues_r',
    legend=False
)

for i, value in enumerate(avg_spending):
    ax.text(value + 5, i, f'${value:.0f}', va='center')

ax.margins(x=0.12)
ax.xaxis.set_major_formatter(
    plt.FuncFormatter(lambda x, pos: f'${int(x)}')
)

plt.title('Average Spending by Product Category')
plt.xlabel('Average Spending ($)')
plt.ylabel('Product Category')
plt.tight_layout()
plt.show()
```

### Results

![Products Performing Best](images/avg_spending.png)

**Bar graph comparing average customer spending across product categories to identify the categories with the highest spending.**

### Insights

* **Wines** have the highest average spending at **$304 per customer**.
* **Meat products** are the second-highest category at **$167**.
* Spending on gold and fish products is considerably lower than spending on wines and meat.
* **Fruits** and **sweet products** have the lowest average spending.
* Overall, average customer spending is substantially concentrated on **wines and meat products**.

## 5. Which channels are underperforming?

To analyze the performance of channels, I compared the average number of purchases per customer across the website, catalog, and store channels. A channel with a lower average number of purchases is considered relatively underperforming compared with the other channels.

```python
channels = ['numwebpurchases', 'numcatalogpurchases', 'numstorepurchases']

channel_avg = df[channels].mean().round(2).sort_values(ascending=False)

ax = sns.barplot(
    x=channel_avg.values,
    y=channel_avg.index,
    hue=channel_avg.index,
    palette='Blues_r',
    legend=False
)

for i, value in enumerate(channel_avg):
    ax.text(value + 0.1, i, f'{value:.2f}', va='center')

ax.margins(x=0.12)

plt.title('Average Purchases by Channel')
plt.xlabel('Average Purchases per Customer')
plt.ylabel('Channel')
plt.tight_layout()
plt.show()
```
### Results

![Underperforming Channels](images/avg_purchase_by_channel.png)

**Bar graph comparing the average number of purchases per customer across website, catalog, and store channels to identify channels with lower purchase activity.**

### Insights

- **Store purchases** have the highest average at **5.79 purchases per customer**.
- **Web purchases** follow with an average of **4.08 purchases per customer**.
- **Catalog purchases** have the lowest average at **2.66 purchases per customer**.
- Based on purchase frequency, **catalog is the least-used channel**, while **store is the most-used channel**.
- Web purchases fall between store and catalog, suggesting that customers use the company's website more frequently than the catalog.


# Overall Insights

- **Campaign performance:** Campaign 6 had the highest acceptance rate at 14.91%, while Campaign 2 had the lowest at 1.34%.

- **Customer profile:** The typical customer is around 45 years old, with an average yearly income of approximately $51,970. Graduation is the most common education level and Married is the most common marital status.

- **Web purchases:** Wine spending had the strongest positive correlation with web purchases (r = 0.54), followed by store purchases (r = 0.50).

- **Product spending:** Wines had the highest average spending at $304 per customer, followed by meat products at $167.

- **Purchase channels:** Store purchases had the highest average frequency at 5.79 purchases per customer, while catalog purchases had the lowest at 2.66.

- **Customer activity:** The average recency was approximately 49 days.

# What I Learned

Through this project, I strengthened my understanding of using Python for business-focused data analysis.

### Data Cleaning

I learned how to identify and handle data-quality issues such as missing values, suspicious values, inconsistent column names, and unusual observations.

### Exploratory Data Analysis

I practiced using descriptive statistics and visualizations to identify patterns in customer characteristics, product spending, campaign responses, and purchasing behavior.

### Business Analysis

I learned how to translate a dataset into specific business questions and use measurable metrics to answer them.

### Data Visualization

I improved my ability to select appropriate visualizations, including bar charts, to communicate comparisons and findings clearly.

### Reusable Python Code

I also practiced creating reusable functions, such as the `average_customer_profile()` function, to organize repeated analytical tasks.

# Challenges I Faced

This project presented several challenges that helped improve my analytical approach:

* **Data Quality:** Identifying suspicious values such as the `666666` income value required additional investigation before deciding how to handle them.
* **Outlier Analysis:** Distinguishing between genuine extreme values and potentially incorrect data required careful examination rather than automatically removing observations.
* **Choosing Appropriate Metrics:** Defining measurable metrics for business questions, such as using acceptance rate for campaign comparison and average purchases for channel comparison.
* **Communicating Insights:** Converting numerical results into simple business-focused insights without making unsupported conclusions.

# Conclusion

This project provided practical experience in analyzing marketing campaign and customer data using Python. The analysis explored campaign acceptance, customer characteristics, product spending, and purchasing channels.

The results showed that **Campaign 6 had the highest acceptance rate**, wines and meat products accounted for the highest average customer spending, and stores had the highest average purchase frequency among the three channels analyzed.

Overall, the project strengthened my skills in **data cleaning, exploratory data analysis, data visualization, Python, and business-focused analysis**, while giving me practical experience turning customer data into meaningful insights.
