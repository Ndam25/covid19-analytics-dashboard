-- ============================================================
-- COVID-19 Analytics Database Schema
-- Author: Dr. Adama Ndir, MD | Clinical Epidemiologist
-- ============================================================

-- Table 1: Cases
CREATE TABLE covid_cases (
    case_id         SERIAL PRIMARY KEY,
    report_date     DATE NOT NULL,
    country         VARCHAR(100),
    region          VARCHAR(100),
    age_group       VARCHAR(20),   -- '0-17','18-44','45-64','65+'
    sex             CHAR(1),       -- 'M','F'
    variant         VARCHAR(50),
    hospitalized    BOOLEAN,
    icu_admitted    BOOLEAN,
    death           BOOLEAN,
    vaccinated      BOOLEAN,
    doses_received  SMALLINT DEFAULT 0
);

-- Table 2: Vaccinations
CREATE TABLE vaccinations (
    vacc_id         SERIAL PRIMARY KEY,
    report_date     DATE NOT NULL,
    country         VARCHAR(100),
    region          VARCHAR(100),
    vaccine_type    VARCHAR(50),   -- 'mRNA','Viral Vector','Protein Subunit'
    doses_admin     INTEGER,
    dose_number     SMALLINT       -- 1,2,3
);

-- Table 3: Hospital Capacity
CREATE TABLE hospital_capacity (
    cap_id          SERIAL PRIMARY KEY,
    report_date     DATE NOT NULL,
    region          VARCHAR(100),
    total_beds      INTEGER,
    icu_beds        INTEGER,
    beds_occupied   INTEGER,
    icu_occupied    INTEGER,
    ventilators     INTEGER,
    vent_in_use     INTEGER
);

-- Table 4: Variants
CREATE TABLE variants (
    variant_id      SERIAL PRIMARY KEY,
    variant_name    VARCHAR(50),
    first_detected  DATE,
    who_label       VARCHAR(20),   -- 'Alpha','Delta','Omicron', etc.
    severity_score  NUMERIC(3,1),
    vaccine_escape  BOOLEAN
);

-- Table 5: Interventions
CREATE TABLE interventions (
    interv_id       SERIAL PRIMARY KEY,
    country         VARCHAR(100),
    region          VARCHAR(100),
    start_date      DATE,
    end_date        DATE,
    measure_type    VARCHAR(100),  -- 'lockdown','mask_mandate','school_closure'
    stringency_idx  NUMERIC(5,2)   -- 0-100 (Oxford Stringency Index)
);

-- ─── Indexes for performance ─────────────────────────────────
CREATE INDEX idx_cases_date    ON covid_cases(report_date);
CREATE INDEX idx_cases_country ON covid_cases(country);
CREATE INDEX idx_vacc_date     ON vaccinations(report_date);
CREATE INDEX idx_hosp_date     ON hospital_capacity(report_date);
