# Overview

This project analyzes hourly bike-sharing data as part of a Yulu business case study. The objective is to understand how rental demand varies with working days, seasons, weather conditions, time of day, and environmental factors.

The project combines exploratory data analysis (EDA) and statistical hypothesis testing to identify patterns and examine which factors are significantly associated with bike rental demand.

# Data Source

The analysis uses the bike-sharing dataset included in this project:

[bike_sharing.csv](Data/bike_sharing.csv)

The dataset contains **10,886 rows and 12 columns**, including date and time, weather and calendar indicators, temperature, humidity, windspeed, and bike rental counts. The `casual` and `registered` user counts sum to the total `count`.

# The Questions

The notebook explores the following business questions:

1. Is average bike rental demand different on working and non-working days?
2. Does average rental demand differ across seasons?
3. Does average rental demand differ across weather conditions?
4. Are weather conditions associated with seasons?
5. How does rental demand vary by hour, month, temperature, humidity, and windspeed?

# Tools Used

- **Python:** Used for data cleaning, analysis, and visualization.
- **Pandas:** Used to load, inspect, and transform the dataset.
- **NumPy:** Used for numerical operations.
- **Matplotlib and Seaborn:** Used to create charts and distributions.
- **SciPy:** Used for statistical tests, including Shapiro-Wilk, Levene's, Welch's t-test, Kruskal-Wallis, and chi-square tests.
- **Jupyter Notebook:** Used to document and run the analysis.
- **Visual Studio Code:** Used to manage the project and notebook.

# Notebook Link

View the detailed analysis here:

[Yulu_Buisness_Case_Study.ipynb](Yulu_Buisness_Case_Study.ipynb)

# Data Preparation and Cleanup

## Load and Inspect the Data

The notebook loads the CSV with Pandas and checks its dimensions, data types, descriptive statistics, missing values, unique values, and duplicate records.

```python
import pandas as pd

data = pd.read_csv("Data/bike_sharing.csv")
```

The dataset has **10,886 rows and 12 columns**. The notebook reports no missing values and no duplicate rows.

## Prepare Columns for Analysis

- Converted `datetime` to a datetime type.
- Extracted year, month, day, hour, and weekday from `datetime`.
- Replaced numeric season, weather, holiday, and working-day codes with readable category labels.
- Converted categorical variables to Pandas' `category` data type.
- Reviewed outliers but retained potential high-demand observations, since they may represent genuine rental peaks.

# The Analysis

## Exploratory Data Analysis

The notebook examines category distributions, numerical distributions, and the relationship between rental count and calendar or weather variables.

### Rental Demand by Season

| Season | Average rentals |
| --- | ---: |
| Spring | 116.34 |
| Summer | 215.25 |
| Fall | 234.42 |
| Winter | 198.99 |

- Fall has the highest average and median rental count.
- Spring has the lowest average and median rental count.
- Demand varies more in Fall than in Spring.

### Rental Demand by Weather

| Weather condition | Average rentals |
| --- | ---: |
| Clear/Mild | 205.24 |
| Mist/Cloudy | 178.96 |
| Light Rain/Snow | 118.85 |

- Average demand is highest in Clear/Mild weather and lowest in Light Rain/Snow.
- Heavy Rain/Snow appears only once in the dataset, so its average is not suitable for drawing a reliable comparison.

### Working Days and Holidays

- Average rentals are 193.01 on working days and 188.51 on non-working days.
- Average rentals are 191.74 on non-holidays and 185.88 on holidays.
- These descriptive averages are relatively close; the working-day difference is also tested statistically below.

### Demand by Time and Conditions

- Rental demand is lowest in the early morning, reaching an average of about 6 rentals at 4 AM.
- Demand rises around the morning commute and peaks at 5 PM, with an average of 468.77 rentals. The 6 PM average is 430.86.
- June has the highest monthly average rental count (242.03); January has the lowest (90.37).
- Demand generally increases across moderate temperatures and is often highest around 25–32°C, while very high temperatures show a slight decline in peak counts.
- Higher humidity and windspeed tend to coincide with lower rental counts, although demand varies substantially at similar levels of these conditions.

## Hypothesis Testing

Tests use a **0.05 significance level**. Rental counts are right-skewed and do not satisfy normality checks. The notebook checks group variances and uses a Welch's t-test for the working-day comparison and Kruskal-Wallis tests for the multi-category season and weather comparisons.

| Test | Variables | Test statistic | P-value | Decision |
| --- | --- | ---: | ---: | --- |
| Welch's two-sample t-test | Working day vs. rental count | 1.2363 | 0.2164 | Fail to reject the null hypothesis |
| Kruskal-Wallis test | Season vs. rental count | 699.88 | 2.2264 × 10⁻¹⁵¹ | Reject the null hypothesis |
| Kruskal-Wallis test | Weather vs. rental count | 204.96 | 3.1221 × 10⁻⁴⁵ | Reject the null hypothesis |
| Chi-square test of independence | Weather vs. season | 46.10 | 2.8260 × 10⁻⁸ | Reject the null hypothesis |

### Interpretation

- The working-day test does not find a statistically significant difference in average rental counts between working and non-working days.
- The seasonal test finds that rental count distributions differ across at least two seasons.
- The weather test finds that rental count distributions differ across at least two analyzed weather categories. Heavy Rain/Snow was excluded from the Kruskal-Wallis weather test because it has only one observation.
- Weather and season are significantly associated. The notebook combines Light Rain/Snow and Heavy Rain/Snow into one Rain/Snow category for this chi-square test because the Heavy Rain/Snow category is too sparse on its own. Expected cell frequencies meet the test's stated threshold.

# Key Findings

- Rental demand varies significantly across seasons and weather conditions.
- Fall has the highest average seasonal demand, while Spring has the lowest.
- Clear/Mild weather has the highest average rental count among the weather categories with enough observations for comparison.
- Working-day and non-working-day average counts are similar, and the two-sample t-test does not find a statistically significant difference.
- Weather conditions are associated with seasons.
- Demand has clear hourly and monthly patterns, with a strong evening peak and higher average demand from late spring through early fall.
- Rental counts are right-skewed, and demand peaks should not automatically be treated as erroneous outliers.

# Recommendations

1. **Plan availability around demand peaks:** Monitor fleet availability during the evening commute and high-demand months.
2. **Use seasonal demand patterns:** Align fleet deployment and maintenance planning with the higher average demand observed in Summer and Fall.
3. **Account for weather:** Include weather conditions in short-term demand planning, while treating the single Heavy Rain/Snow record as insufficient evidence for that category.
4. **Avoid over-segmenting by working-day status:** The statistical test does not show a significant difference in average demand between working and non-working days.
5. **Investigate demand drivers together:** Temperature, humidity, windspeed, season, and time may interact; avoid making operational decisions from a single variable alone.

# Limitations

- The notebook contains only one Heavy Rain/Snow observation, limiting analysis of demand in that condition.
- Rental counts are strongly right-skewed and fail normality checks.
- The Kruskal-Wallis tests identify overall distribution differences but do not indicate which specific groups differ; pairwise post-hoc tests are not included.
- Observational relationships do not establish that weather or calendar conditions cause changes in demand.
- Findings describe this dataset and may not generalize to other time periods or locations.

# Conclusion

The analysis finds substantial variation in Yulu bike rental demand by season, weather, month, and hour. Fall and Clear/Mild weather have the highest average rental counts among the groups examined, while Spring and Light Rain/Snow have lower averages.

The statistical tests confirm that rental count distributions differ significantly across seasons (H = 699.88, p = 2.2264 × 10⁻¹⁵¹) and weather categories (H = 204.96, p = 3.1221 × 10⁻⁴⁵). Weather and season are also significantly associated (χ² = 46.10, p = 2.8260 × 10⁻⁸). The working-day comparison does not find a statistically significant difference in average rentals (t = 1.2363, p = 0.2164).

These patterns can inform fleet allocation, weather-responsive planning, and commute-hour operations. Yulu should plan especially around Fall demand, the 8 AM and 5–6 PM peaks, and favourable weather periods. The analysis is observational, and the sparse Heavy Rain/Snow category and lack of location-specific data should be considered before operational expansion.
