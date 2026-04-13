"""
COVID-19 Synthetic Data Generator — 100K+ records
Generates realistic epidemiological data for dashboard demo
Author: Dr. Adama Ndir, MD
"""
import numpy as np
import pandas as pd
from datetime import date, timedelta

rng = np.random.default_rng(42)

COUNTRIES = ['USA', 'France', 'Germany', 'UK', 'Canada', 'Italy', 'Spain', 'Brazil']
REGIONS   = [f'Region_{i}' for i in range(1, 21)]
VARIANTS  = ['Original', 'Alpha', 'Delta', 'Omicron', 'Omicron BA.2']
AGE_GROUPS = ['0-17', '18-44', '45-64', '65+']
VACCINES   = ['mRNA', 'Viral Vector', 'Protein Subunit']

START = date(2020, 3, 1)
END   = date(2023, 3, 1)
DAYS  = (END - START).days

def generate_cases(n: int = 100_000) -> pd.DataFrame:
    dates = [START + timedelta(days=int(d)) for d in rng.integers(0, DAYS, n)]
    age   = rng.choice(AGE_GROUPS, n, p=[0.15, 0.35, 0.30, 0.20])
    vacc  = rng.choice([True, False], n, p=[0.60, 0.40])

    # Hospitalization & death rates vary by age
    hosp_rate = np.where(age == '65+', 0.20,
                np.where(age == '45-64', 0.08,
                np.where(age == '18-44', 0.03, 0.01)))
    death_rate = hosp_rate * 0.15
    # Vaccination reduces risk by ~70%
    hosp_rate  = np.where(vacc, hosp_rate * 0.30, hosp_rate)
    death_rate = np.where(vacc, death_rate * 0.25, death_rate)

    hosp  = rng.random(n) < hosp_rate
    icu   = rng.random(n) < (hosp_rate * 0.3)
    death = rng.random(n) < death_rate

    return pd.DataFrame({
        'report_date':  dates,
        'country':      rng.choice(COUNTRIES, n),
        'region':       rng.choice(REGIONS, n),
        'age_group':    age,
        'sex':          rng.choice(['M', 'F'], n),
        'variant':      rng.choice(VARIANTS, n, p=[0.10, 0.15, 0.25, 0.35, 0.15]),
        'hospitalized': hosp,
        'icu_admitted': icu,
        'death':        death,
        'vaccinated':   vacc,
        'doses_received': np.where(vacc, rng.integers(1, 4, n), 0)
    })

if __name__ == '__main__':
    print("Generating 100,000 case records...")
    df = generate_cases(100_000)
    df.to_csv('covid_cases.csv', index=False)
    print(f"Saved {len(df):,} records")
    print(df.describe(include='all').iloc[:3])
