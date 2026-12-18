# Hospital Database — SQL Data Analysis Project

[English](README.md) | [فارسی](README.fa.md)

A portfolio-grade **SQL Server (T-SQL)** project that demonstrates patient-data querying and analysis on a sample hospital database. Every query is documented in English and Persian, executed against a live database, and verified to return the exact expected result.

> **Dataset note:** the database contains generated sample data (1,000 fictional patients) created for demonstration purposes. It does not contain real patient information.

## Project Overview

| Item | Detail |
|---|---|
| Database engine | Microsoft SQL Server (local `localhost`) |
| Authentication | Windows Authentication (`-E`) |
| Database | `Hospital` |
| Main tables | `patients` (1,000), `admissions` (1,000), `doctors` (27), `province_names` (13) |
| Primary query file | [`sql/hospital_patient_queries.sql`](sql/hospital_patient_queries.sql) |
| Documentation | Bilingual — English and Persian |
| Skills demonstrated | Cohort filtering, `NULL` handling, pattern matching, safe transactional `UPDATE`, range and set-membership conditions, aggregation with `COUNT(*)` / `YEAR()`, string concatenation |

## What This Project Demonstrates

This project covers the core data-analysis operations a data analyst performs on a relational healthcare dataset:

- **Cohort selection** — filtering patients by demographic and physical attributes (gender, weight range, height/weight thresholds).
- **Missing-data handling** — identifying records with unrecorded allergies (`allergies IS NULL`) and standardizing them to `NKA` (No Known Allergies) inside a safe, reversible transaction.
- **Pattern-based search** — finding patients by name pattern with `LIKE`.
- **Aggregation** — counting a birth-year cohort (patients born in 2010) with `COUNT(*)` and `YEAR()`.
- **Targeted record retrieval** — fetching complete records for a specific set of patient IDs with `IN`.
- **Derived fields** — building a combined `[Full Name]` column through string concatenation.

## Key Results

Verified against the live database (sample dataset):

| # | Analysis | Key concept | Verified result |
|---|---|---|---|
| 1 | Patient cohort with gender `'M'` (name, surname, gender) | `SELECT` + `WHERE` | 500 rows |
| 2 | Patients with no recorded allergy | `IS NULL` | 155 rows |
| 3 | Patients whose first name starts with `'C'` | `LIKE 'C%'` | 92 rows |
| 4 | Standardize unrecorded allergies to `'NKA'` | Transactional `UPDATE` (`BEGIN TRAN … ROLLBACK`) | 155 rows updated, then rolled back |
| 5 | Patients weighing between 100 and 120 kg | `BETWEEN` (inclusive) | 251 rows |
| 6 | Full patient name in a single column | String concatenation (`+`) | 1,000 rows, column `[Full Name]` |
| 7 | Patients born in 2010 | `COUNT(*)` + `YEAR()` | **9** |
| 8 | Complete records for patient IDs `(1, 45, 534, 879, 1000)` | `IN` | 5 rows |
| 9 | Patients taller than 160 cm and heavier than 70 kg | Compound `AND` conditions | 384 rows |

### Findings within the sample dataset

- **15.5%** of patients (155 of 1,000) have no allergy recorded (`NULL`) — the data-completeness issue addressed safely by Query 4.
- **38.4%** of patients (384 of 1,000) meet the combined height > 160 and weight > 70 criteria.
- **25.1%** of patients (251 of 1,000) fall in the 100–120 weight band.
- The 2010 birth cohort is small: only **9 patients**.

## Database Schema

The `Hospital` database contains 4 tables:

### `patients` (1,000 rows)

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `patient_id` | `INT` | No | Primary key |
| `first_name` | `VARCHAR(30)` | No | |
| `last_name` | `VARCHAR(30)` | No | |
| `gender` | `CHAR(1)` | No | `CHECK (gender IN ('M', 'F'))` |
| `birth_date` | `DATE` | No | |
| `city` | `VARCHAR(50)` | No | |
| `province_id` | `CHAR(2)` | No | Foreign key → `province_names(province_id)` |
| `allergies` | `VARCHAR(100)` | Yes | `NULL` = no allergy recorded |
| `height` | `INT` | Yes | `CHECK (height >= 0)` |
| `weight` | `DECIMAL(5, 2)` | Yes | `CHECK (weight >= 0)` |

### `doctors` (27 rows)

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `doctor_id` | `INT` | No | Primary key |
| `first_name` | `VARCHAR(30)` | No | |
| `last_name` | `VARCHAR(30)` | No | |
| `specialty` | `VARCHAR(50)` | No | |

### `province_names` (13 rows)

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `province_id` | `CHAR(2)` | No | Primary key |
| `province_name` | `VARCHAR(50)` | No | |

### `admissions` (1,000 rows)

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `admission_id` | `INT IDENTITY(1,1)` | No | Primary key |
| `patient_id` | `INT` | No | Foreign key → `patients(patient_id)` |
| `admission_date` | `DATE` | No | |
| `discharge_date` | `DATE` | Yes | |
| `diagnosis` | `VARCHAR(100)` | No | |
| `attending_doctor_id` | `INT` | No | Foreign key → `doctors(doctor_id)` |

> The database setup script is included at the repository root as [`DBScript-HospitalDB.sql`](DBScript-HospitalDB.sql).
> ⚠️ **Warning:** that script drops and recreates the `Hospital` database if it already exists. Run it only when you intend to reset the sample data.

## Repository Structure

```text
.
├── DBScript-HospitalDB.sql          # Database setup script (creates Hospital + sample data)
├── README.md                        # This file (English)
├── README.fa.md                     # Persian documentation (نسخه فارسی)
└── sql/
    └── hospital_patient_queries.sql # All 9 analyses with bilingual comments
```

### ⚠️ Important note about Queries 2 and 4

Run **Query 2 before Query 4**. Query 4 standardizes every `NULL` in `allergies` to `'NKA'`:

- If the update is **committed permanently**, Query 2 will afterwards return **0 rows**.
- In [`sql/hospital_patient_queries.sql`](sql/hospital_patient_queries.sql), Query 4 is wrapped in a transaction (`BEGIN TRANSACTION … ROLLBACK TRANSACTION`), so it can be tested safely: it reports 155 updated rows inside the transaction, and the original data is restored afterwards (verified: `allergies IS NULL` still returns 155 rows after running the whole file).
- To apply the update for real, replace `ROLLBACK` with `COMMIT` — a commented-out permanent version is included in the file.

## How to Run

**Prerequisites:** SQL Server running locally with the `Hospital` database restored/created (see [`DBScript-HospitalDB.sql`](DBScript-HospitalDB.sql)), and `sqlcmd` available.

Run all queries from the repository root (Windows Authentication; `-C` trusts the local server certificate and is intended for local development only):

```powershell
sqlcmd -S localhost -E -C -d Hospital -i sql\hospital_patient_queries.sql
```

Or run a single query ad hoc:

```powershell
sqlcmd -S localhost -E -C -d Hospital -Q "SELECT first_name, last_name, gender FROM dbo.patients WHERE gender = 'M';"
```

Every query in `sql/hospital_patient_queries.sql` includes an English and a Persian comment explaining its goal and expected result, so the file can also be opened directly in SQL Server Management Studio (SSMS) and executed query by query.
