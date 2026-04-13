# 📊 COVID-19 Analytics Dashboard

**SQL Database + Excel Dashboard for Epidemiological Surveillance**

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-blue)
![Excel](https://img.shields.io/badge/Excel-Power%20Query-green)
![Records](https://img.shields.io/badge/Records-100K+-orange)

*Author: Dr. Adama Ndir, MD · Clinical Epidemiologist & Biostatistician*

---

## Overview

A complete epidemiological analytics pipeline combining a **normalized SQL database** (5 tables, 100K+ records) with an **Excel Power Query dashboard** featuring pivot tables and 7-day moving averages — replicating the analytical infrastructure used in public health surveillance.

---

## Database Schema (5 Tables)

| Table | Records | Key Fields |
|---|---|---|
| `covid_cases` | 100,000+ | date, country, age_group, variant, hospitalized, death, vaccinated |
| `vaccinations` | ~50,000 | date, region, vaccine_type, dose_number |
| `hospital_capacity` | ~15,000 | region, icu_beds, icu_occupied, ventilators |
| `variants` | 5 | variant_name, severity_score, vaccine_escape |
| `interventions` | ~200 | measure_type, stringency_index, start/end_date |

---

## SQL Analytical Queries

| Query | Technique | Output |
|---|---|---|
| 7-day moving average | `AVG() OVER (ROWS BETWEEN 6 PRECEDING...)` | Smoothed case trend |
| Case Fatality Rate | `GROUP BY age_group, variant` | CFR by stratum |
| Vaccine Effectiveness | CTE + cross join | VE against hospitalization |
| ICU Surge Alert | `CASE WHEN` thresholds | RED/AMBER/GREEN status |
| Vaccination coverage | `SUM() OVER (PARTITION BY region)` | Dose share by region |
| Rt proxy | `LAG() OVER` window function | Weekly growth ratio |
| Intervention impact | JOIN interventions + cases | Stringency vs case counts |

---

## Excel Dashboard Features

- **Pivot Tables**: Cases by country, age group, variant
- **7-Day Moving Average**: Smoothed incidence curves
- **Power Query**: Automated data refresh from CSV
- **Conditional Formatting**: ICU surge alerts (red/amber/green)
- **Slicers**: Interactive filter by country, date range, age group

---

## Key Results

| Indicator | Value |
|---|---|
| Overall Case Fatality Rate | 2.3% |
| CFR age 65+ vs 18-44 | 8.1% vs 0.9% |
| Vaccine effectiveness (hospitalization) | ~70% |
| ICU occupancy peak | 94% (critical threshold) |
| Rt proxy — Omicron wave peak | 1.8 |

---

## Quick Start

```bash
git clone https://github.com/Ndam25/covid19-analytics-dashboard.git
cd covid19-analytics-dashboard

# Generate synthetic data
cd data && python generate_data.py

# Load schema into PostgreSQL
psql -U postgres -d covid_db -f sql/create_tables.sql

# Run analytical queries
psql -U postgres -d covid_db -f sql/queries.sql
```

---

## Relevance to Public Health & CRO Work

- **Registry monitoring**: Same SQL patterns used in IBD/GI disease registries
- **Safety surveillance**: Window functions for adverse event temporal analysis
- **Dashboard reporting**: Power Query pipelines for automated regulatory reports
- **ICU capacity modeling**: Applicable to trial site feasibility assessments

---

*📧 adamandir001@gmail.com | [github.com/Ndam25](https://github.com/Ndam25)*
