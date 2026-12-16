# Overview

This project analyzes Delhivery logistics and trip-level data to clean raw delivery records, create meaningful features, and compare actual trip measurements with OSRM route estimates.

The project combines exploratory data analysis (EDA), trip and segment aggregation, outlier treatment, hypothesis testing, correlation analysis, and feature scaling. The goal is to help the data science team prepare reliable features for forecasting and operational analysis.

# Data Source

The notebook loads the dataset directly from the public Delhivery data source:

[delhivery_data.csv](https://d2beiqkhq929f0.cloudfront.net/public_assets/assets/000/001/551/original/delhivery_data.csv?1642751181)

The raw dataset contains **144,867 rows and 24 columns**. It includes trip IDs, route information, source and destination details, timestamps, actual travel distance and time, OSRM-estimated distance and time, and segment-level measurements.

# The Questions

The notebook explores the following business questions:

1. How should raw delivery records be cleaned and converted into segment-level and trip-level features?
2. Which states and logistics corridors generate the most trips?
3. How do trip distance and travel time differ across route types?
4. Do trip-level and segment-level measurements represent the same values?
5. How strongly are trip duration and distance features correlated?
6. Can numerical features be standardized for use in future forecasting models?

# Tools Used

- **Python:** Used for data cleaning, feature engineering, analysis, and visualization.
- **Pandas:** Used to load, inspect, aggregate, and transform the dataset.
- **NumPy:** Used for numerical operations.
- **Matplotlib and Seaborn:** Used to create charts and distributions.
- **SciPy:** Used for paired t-tests, Wilcoxon signed-rank tests, and Q-Q plots.
- **Scikit-learn:** Used for standardizing numerical features with `StandardScaler`.
- **Jupyter Notebook:** Used to document and run the analysis.
- **Visual Studio Code:** Used to manage the project and notebook.

# Notebook Link

View the detailed analysis here:

[Delhivery.ipynb](Delhivery.ipynb)

# Data Preparation and Cleanup

## Load and Inspect the Data

The notebook loads the CSV with Pandas and checks its dimensions, data types, descriptive statistics, missing values, duplicates, and time columns.

```python
import pandas as pd

df = pd.read_csv(
    "https://d2beiqkhq929f0.cloudfront.net/public_assets/assets/000/001/551/original/delhivery_data.csv?1642751181"
)
```

The raw dataset has **144,867 rows and 24 columns**.

## Missing Values

Missing values were found in:

- `source_name`: 0.20%
- `destination_name`: 0.18%

Because the missing percentage was small, the corresponding rows were dropped. The cleaned dataset contains **144,316 rows**.

## Datetime Conversion

The `od_start_time` and `od_end_time` columns were converted from strings to datetime values. This made duration calculations possible.

```python
df["od_start_time"] = pd.to_datetime(df["od_start_time"])
df["od_end_time"] = pd.to_datetime(df["od_end_time"])
```

# Feature Engineering

## Segment-Level Aggregation

The data was sorted and grouped by `trip_uuid`, `source_center`, and `destination_center`. Cumulative sums were created for:

- Segment actual time
- Segment OSRM time
- Segment OSRM distance

The segment-level data was then aggregated using the first source record and the last destination record for relevant trip fields.

## Trip-Level Aggregation

Segment records were grouped into **14,787 unique trips**. Trip-level columns were aggregated using sums or first/last values, depending on the feature.

This process produced a trip-level dataset with:

- 14,787 unique trip IDs
- 18 trip-level columns
- No duplicate trip IDs

## Additional Features

A new `od_time_diff_minute` feature was created from the difference between the origin-destination start and end timestamps.

Source and destination names were also split into:

- State
- City
- Place
- Location code

Trip creation timestamps were used to extract:

- Year
- Month
- Hour
- Day
- ISO week
- Day of week

## Outlier Treatment

Boxplots were used to inspect nine numerical trip features. The IQR method was applied to identify extreme values.

Instead of removing trips, outliers were capped at the IQR lower and upper boundaries. This retained all 14,787 trip records while limiting the influence of extreme values.

## Route Encoding

The two route types were converted into numeric values:

| Route type | Encoded value |
| --- | ---: |
| FTL | 0 |
| Carting | 1 |

## Feature Scaling

`StandardScaler` was applied to selected numerical features. After scaling, the features have an approximately zero mean and unit standard deviation, making them suitable for algorithms sensitive to feature magnitude.

# The Analysis

## Logistics Activity by State

Maharashtra, Karnataka, and Haryana are the most active states in the network.

| State | Source trips | Destination trips |
| --- | ---: | ---: |
| Maharashtra | 2,682 | 2,591 |
| Karnataka | 2,229 | 2,276 |
| Haryana | 1,669 | 1,664 |

Maharashtra has the highest source and destination trip counts. Karnataka and Haryana also remain important in both directions.

## Busiest Corridors

The busiest corridor is **Chandigarh Mehmdpur Hub to Chandigarh Mehmdpur Hub**, with 175 trips.

The second busiest corridor is **Bangalore Nelmangala Hub to Bengaluru KGAIRPRT Hub**, with 151 trips.

Several frequent routes involve hubs in Karnataka and Maharashtra. Some corridors have identical source and destination locations, suggesting hub-level or intra-location movement.

## Average Trip Distance and Time

- Average actual distance: **164.09 km**
- Average actual travel time: **356.31 minutes (5.94 hours)**

## Route Type Comparison

| Route type | Trip count | Average distance | Average travel time |
| --- | ---: | ---: | ---: |
| Carting | 8,906 | 40.30 km | 125.78 minutes |
| FTL | 5,881 | 351.55 km | 705.41 minutes |

Carting primarily handles shorter-distance movements and is the more frequently used route type. FTL is used for substantially longer-distance transportation.

## Hypothesis Testing

Paired t-tests and Wilcoxon signed-rank tests were performed at a **0.05 significance level** to compare five related trip-level and segment-level measurements.

Q-Q plots indicated deviations from normality in the paired differences. Therefore, Wilcoxon signed-rank tests were also performed as non-parametric alternatives to the paired t-tests.

### Paired t-test results

| Comparison | T-statistic | P-value | Decision |
| --- | ---: | ---: | --- |
| OD time difference vs. start-to-end scan | 146.7483 | Approximately 0 | Significant difference |
| Trip actual time vs. trip OSRM time | 112.8903 | Approximately 0 | Significant difference |
| Trip actual time vs. segment actual time sum | 122.1185 | Approximately 0 | Significant difference |
| Trip OSRM distance vs. segment OSRM distance sum | -50.0762 | Approximately 0 | Significant difference |
| Trip OSRM time vs. segment OSRM time sum | -63.4188 | Approximately 0 | Significant difference |

### Wilcoxon signed-rank results

| Comparison | Wilcoxon statistic | P-value | Decision |
| --- | ---: | ---: | --- |
| OD time difference vs. start-to-end scan | 0.0 | < 0.001 | Reject the null hypothesis |
| Trip actual time vs. trip OSRM time | 95,688.5 | < 0.001 | Reject the null hypothesis |
| Trip actual time vs. segment actual time sum | 11,295.0 | < 0.001 | Reject the null hypothesis |
| Trip OSRM distance vs. segment OSRM distance sum | 11,601,820.0 | < 0.001 | Reject the null hypothesis |
| Trip OSRM time vs. segment OSRM time sum | 13,393,947.5 | < 0.001 | Reject the null hypothesis |

Both tests identified statistically significant differences across all five comparisons. The Wilcoxon tests provide additional non-parametric evidence, although they were performed on uncapped data while the paired t-tests used IQR-capped data.

Statistical significance does not necessarily indicate a large operational difference. For example, the average difference between OD time difference and start-to-end scan time is approximately **1.04 minutes**.

## Important Measurement Differences

- Segment OSRM distance averages **145.89**, compared with **137.62** at trip level, a difference of approximately **8.27**.
- Segment OSRM time averages **125.60 minutes**, compared with **114.50 minutes** at trip level, a difference of approximately **11.10 minutes**.
- The average difference between OD time difference and start-to-end scan time is approximately **1.04 minutes**.

## Correlation Analysis

A Spearman correlation matrix showed strong positive monotonic relationships across trip time and distance features.

Key correlations include:

| Features | Spearman correlation |
| --- | ---: |
| Start-to-end scan and OD time difference | 0.999992 |
| Actual time and segment actual time sum | 0.999955 |
| Actual distance and OSRM distance | 0.991070 |
| Actual distance and segment OSRM distance sum | 0.983572 |
| OSRM time and actual distance | 0.978926 |

These results indicate that trip duration and distance measurements generally increase together. Several features contain overlapping information and may require careful feature selection for modeling.

# Key Findings

- The raw dataset contains 144,867 records; after removing missing values, 144,316 records remain.
- The cleaned records aggregate into 14,787 unique trips.
- Maharashtra, Karnataka, and Haryana dominate source and destination trip activity.
- Carting is shorter and more frequent; FTL is longer and less frequent.
- The average trip covers 164.09 km and takes 356.31 minutes.
- Actual and OSRM estimates differ significantly at both trip and segment levels.
- Wilcoxon signed-rank tests also find significant paired differences in all five measurement comparisons (p < 0.001), supporting the findings despite non-normal paired differences.
- Segment-level OSRM distance and time are generally higher than trip-level values.
- Trip-level and segment-level duration features are highly correlated.
- IQR capping retains all trip records while reducing the impact of extreme observations.
- Time and distance features should be evaluated for redundancy before model training.

# Recommendations

1. **Prioritize high-activity states:** Allocate hub capacity, staff, and vehicles based on demand in Maharashtra, Karnataka, and Haryana.
2. **Separate route strategies:** Plan Carting routes around frequent short-distance movements and FTL routes around long-distance capacity and service requirements.
3. **Standardize route estimation:** Investigate differences between trip-level and segment-level OSRM estimates to determine which aggregation should become the system of record.
4. **Account for measurement differences:** The Wilcoxon signed-rank tests confirm systematic differences across each of the five paired measurements; review how trip-level and segment-level values are defined before selecting a metric for operational reporting or forecasting.
5. **Reduce feature redundancy:** Avoid using highly correlated trip and segment values together in small or interpretable models.
6. **Treat outliers carefully:** Retain extreme trips for route planning because long or unusual journeys may represent real operational demand.
7. **Monitor corridor performance:** Compare actual duration and distance with OSRM estimates for the busiest corridors to identify route inefficiency and delays.

# Limitations

- Missing source and destination names were removed rather than imputed.
- The Q-Q plots indicated that the paired differences deviated from normality. Wilcoxon signed-rank tests were added as non-parametric comparisons alongside paired t-tests.
- The paired t-tests use the IQR-capped trip features, while the Wilcoxon tests use the original, uncapped trip features. Their results are complementary but are not calculated on exactly the same transformed values.
- Statistical significance may not always represent a large practical difference.
- Location fields required custom parsing and may contain inconsistencies or edge cases.
- Outlier capping changes extreme values instead of removing them.
- The Spearman analysis identifies association, not causation.
- This analysis does not include a predictive train/test model for delivery time or route cost.

# Conclusion

The Delhivery analysis transforms raw route and shipment records into cleaned trip-level and segment-level features. After preprocessing, the dataset contains 14,787 unique trips spanning distance, time, route type, location, and OSRM estimate fields.

Maharashtra, Karnataka, and Haryana are key logistics regions, while Chandigarh, Bangalore, and Maharashtra-based hubs support some of the busiest corridors. Carting handles the majority of trips and much shorter distances, whereas FTL covers long-distance transportation.

The analysis also shows that actual measurements and OSRM estimates differ significantly between trip-level and segment-level aggregation. These differences should be considered when designing forecasting features or comparing route performance.

Because paired differences were not normally distributed, the notebook also applied Wilcoxon signed-rank tests. These tests found significant differences in all five comparisons, providing non-parametric support for the measurement findings.

The resulting standardized, aggregated dataset provides a stronger foundation for transportation forecasting, hub capacity planning, route optimization, and delivery-time prediction.
