# 🎓 College Student Health Analysis

> **Version 2** of my [original analysis](https://github.com/renalcalde/data-projects-archieve/tree/main/student-health-analysis-v1) with cleaner data, updated visuals and clearer findings.

## Project Background

The College Student Health Behavior dataset from Kaggle is a public dataset of 50,000 records capturing college students' lifestyle habits, physiological measures, psychological indicators and overall health condition.

This project analyzes the dataset using Python to identify which lifestyle and behavioral factors are most associated with health condition (fit, at-risk or unhealthy). The findings were then translated into a Tableau dashboard that compares these factors across health groups. 

Insights and recommendations are provided based on the following questions:

1. How are records distributed across the fit, at-risk, and unhealthy conditions?
2. Which features show the strongest association with health condition?
3. How do the strongest factors differ across conditions?
4. Which factors show little or no association?

Link to the data source can be found [here](https://www.kaggle.com/datasets/ziya07/college-student-health-behavior-dataset).

A Tableau dashboard can be found [here](https://public.tableau.com/app/profile/ren.alcalde/viz/CollegeStudentHealthAnalysis/dashboard).

The Jupyter notebook that uses Python to inspect, clean, and analyze data can be found [here](student_health.ipynb).

## Data Overview & Tools

The data comes from [College Student Health Behavior Dataset](https://www.kaggle.com/datasets/ziya07/college-student-health-behavior-dataset) on Kaggle, which contains 50,000 records.

**Tools:** Python (pandas, NumPy, Matplotlib) and Tableau

## Executive Summary

> **Note**: Percentages refer to records, not individual students. Results show association, not cause, and the data may be synthetic.

### Overview of Findings

Of the 50,000 records, 50.96% are fit, 43.08% are at-risk and 5.96% are unhealthy. Mental health status, sleep duration and stress level have the strongest associations with health condition. Poor mental health appears in 84.40% of unhealthy records, compared with 12.96% of fit records, and high stress appears in 82.58%, compared with 10.77%. Average sleep also falls from 7.41 hours for fit records to 5.69 hours for unhealthy records. These patterns suggest that wellness programs should focus first on mental health, stress and sleep.

Below is the overview page from the Tableau dashboard. The dashboard can be viewed [here](https://public.tableau.com/app/profile/ren.alcalde/viz/CollegeStudentHealthAnalysis/dashboard).

<p align="center">
<img src="img/dashboard.png" alt="Warehouse and Retail Sales Dashboard">
</p>

### Health Condition Distribution
- Fit records make up roughly half of the dataset (50.96%), followed by at-risk (43.08%) then unhealthy (5.96%).

### Factors Associated with Health Condition

<p align="center">
<img src="img/association_score.png" alt="Association Score">
</p>

- Mental health status (0.33), sleep duration (0.33) and stress level (0.33) have the strongest associations with health condition.
- Academic pressure (0.19), physical activity level (0.19) and screen time (0.13) have weaker associations.
- Water intake, exercise duration, sleep quality, sitting time and calorie expenditure show almost no association (below 0.01).

### Mental Health and Stress
- Poor mental health appears in 84.40% of unhealthy records, compared with 12.96% of fit records.
- High stress appears in 82.58% of unhealthy records, compared with 10.77% of fit records.
- High academic pressure appears in 61.21% of unhealthy records, compared with 21.29% of fit records.

### Sleep and Daily Habits
- Average sleep falls from 7.41 hours for fit records to 6.67 for at-risk and 5.69 for unhealthy.
- Most fit (78.49%) and at-risk (56.77%) records are active or moderately active, while 60.13% of unhealthy records are sedentary.
- Average screen time is 4.77 hours for fit records and 5.65 hours for unhealthy records.

### Factors With Little Association
- Water intake, exercise duration, sleep quality, sitting time and calorie expenditure all score below 0.01.

## Recommendations
- Poor mental health appears in 84.40% of unhealthy records, so universities could offer regular check-ins and make counseling easy to access.
- With high stress in 82.58% of unhealthy records and high academic pressure in 61.21%, stress management workshops and better spacing of major deadlines are worth testing.
- Unhealthy records average 5.69 hours compared with 7.41 for fit records, so sleep education and fewer late-night deadlines could help.
- Since 60.13% of unhealthy records are sedentary, low-barrier options such as walking groups or short activity breaks are a practical start.
- Use at-risk status for early outreach. At-risk records make up 43.08% of the data, making this a large group to support before conditions potentially worsen.

## Limitations
- The dataset may be synthetic, as some timestamps take place in the future and student gender changes between records. The source does not explain how the data was collected, so its origin could not be verified.
- The source does not specify units for the columns, so they had to be inferred from the value ranges.
- According to the source, some of the data comes from surveys. These responses are subject to self-report bias and may not accurately reflect participants' true conditions.

## Repository Structure
```
student-health-analysis-v2/
│
├── data/                                # Raw, cleaned and result CSVs
│   ├── association_score.csv
│   ├── clean_student_health.csv
│   └── student_health.csv
│
├── img/                                 # PNG images
│   ├── dashboard.png
│   └── association_score.png
|
├── student_health.ipynb                 # Jupyter notebook for analysis
|
└── README.md                            # Project overview
```
