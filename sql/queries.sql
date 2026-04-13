-- ============================================================
-- COVID-19 Analytics Queries
-- Key epidemiological indicators with 7-day moving averages
-- ============================================================

-- ─── 1. 7-Day Moving Average of New Cases ────────────────────
SELECT
    report_date,
    country,
    COUNT(*)                                          AS daily_cases,
    AVG(COUNT(*)) OVER (
        PARTITION BY country
        ORDER BY report_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )                                                 AS cases_7day_avg,
    SUM(COUNT(*)) OVER (
        PARTITION BY country
        ORDER BY report_date
    )                                                 AS cumulative_cases
FROM covid_cases
GROUP BY report_date, country
ORDER BY country, report_date;


-- ─── 2. Case Fatality Rate (CFR) by Age Group & Variant ──────
SELECT
    age_group,
    variant,
    COUNT(*)                                          AS total_cases,
    SUM(death::INT)                                   AS total_deaths,
    ROUND(100.0 * SUM(death::INT) / COUNT(*), 2)      AS cfr_pct,
    ROUND(100.0 * SUM(hospitalized::INT) / COUNT(*), 2) AS hosp_rate_pct
FROM covid_cases
WHERE variant IS NOT NULL
GROUP BY age_group, variant
ORDER BY age_group, cfr_pct DESC;


-- ─── 3. Vaccine Effectiveness (VE) Against Hospitalization ───
-- Compares hospitalization rates: vaccinated vs unvaccinated
WITH vacc_status AS (
    SELECT
        vaccinated,
        COUNT(*)                                      AS n,
        SUM(hospitalized::INT)                        AS n_hosp
    FROM covid_cases
    GROUP BY vaccinated
),
rates AS (
    SELECT
        vaccinated,
        n,
        n_hosp,
        ROUND(100.0 * n_hosp / n, 2)                 AS hosp_rate
    FROM vacc_status
)
SELECT
    r1.hosp_rate                                      AS rate_unvacc,
    r2.hosp_rate                                      AS rate_vacc,
    ROUND(100.0 * (1 - r2.hosp_rate / r1.hosp_rate), 1) AS vaccine_effectiveness_pct
FROM rates r1
CROSS JOIN rates r2
WHERE r1.vaccinated = FALSE AND r2.vaccinated = TRUE;


-- ─── 4. ICU Surge Alert — Regions Near Capacity ──────────────
SELECT
    report_date,
    region,
    icu_beds,
    icu_occupied,
    ROUND(100.0 * icu_occupied / NULLIF(icu_beds, 0), 1) AS icu_occupancy_pct,
    CASE
        WHEN icu_occupied::FLOAT / NULLIF(icu_beds, 0) >= 0.90 THEN 'CRITICAL'
        WHEN icu_occupied::FLOAT / NULLIF(icu_beds, 0) >= 0.75 THEN 'HIGH'
        WHEN icu_occupied::FLOAT / NULLIF(icu_beds, 0) >= 0.50 THEN 'MODERATE'
        ELSE 'NORMAL'
    END                                               AS surge_status
FROM hospital_capacity
WHERE report_date = (SELECT MAX(report_date) FROM hospital_capacity)
ORDER BY icu_occupancy_pct DESC;


-- ─── 5. Vaccination Coverage by Region & Dose ────────────────
SELECT
    region,
    dose_number,
    SUM(doses_admin)                                  AS total_doses,
    SUM(SUM(doses_admin)) OVER (PARTITION BY region)  AS region_total,
    ROUND(
        100.0 * SUM(doses_admin) /
        NULLIF(SUM(SUM(doses_admin)) OVER (PARTITION BY region), 0), 1
    )                                                 AS dose_share_pct
FROM vaccinations
GROUP BY region, dose_number
ORDER BY region, dose_number;


-- ─── 6. Reproduction Number (Rt) Proxy ───────────────────────
-- Simplified Rt estimate: ratio of current vs prior week cases
WITH weekly AS (
    SELECT
        DATE_TRUNC('week', report_date)               AS week_start,
        country,
        COUNT(*)                                      AS weekly_cases
    FROM covid_cases
    GROUP BY DATE_TRUNC('week', report_date), country
)
SELECT
    w1.week_start,
    w1.country,
    w1.weekly_cases,
    LAG(w1.weekly_cases) OVER (PARTITION BY w1.country ORDER BY w1.week_start) AS prev_week,
    ROUND(
        w1.weekly_cases::NUMERIC /
        NULLIF(LAG(w1.weekly_cases) OVER (PARTITION BY w1.country ORDER BY w1.week_start), 0),
        2
    )                                                 AS rt_proxy
FROM weekly w1
ORDER BY w1.country, w1.week_start;


-- ─── 7. Impact of Interventions on Case Growth ───────────────
SELECT
    i.measure_type,
    i.stringency_idx,
    COUNT(c.case_id)                                  AS cases_during_measure,
    AVG(COUNT(c.case_id)) OVER (
        PARTITION BY i.measure_type
        ORDER BY i.start_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )                                                 AS avg_7day_cases
FROM interventions i
LEFT JOIN covid_cases c
    ON c.country = i.country
    AND c.report_date BETWEEN i.start_date AND COALESCE(i.end_date, CURRENT_DATE)
GROUP BY i.measure_type, i.stringency_idx, i.start_date
ORDER BY i.stringency_idx DESC;
