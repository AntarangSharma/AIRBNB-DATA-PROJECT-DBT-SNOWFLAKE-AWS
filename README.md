# Airbnb Analytics — dbt + Snowflake

[![dbt](https://img.shields.io/badge/dbt-FF694B?logo=dbt&logoColor=white)](https://www.getdbt.com/)
[![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?logo=snowflake&logoColor=white)](https://www.snowflake.com/)
[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![SQL](https://img.shields.io/badge/SQL-4479A1?logo=postgresql&logoColor=white)](#)
[![uv](https://img.shields.io/badge/uv-DE5FE9?logo=python&logoColor=white)](https://github.com/astral-sh/uv)

## Contents

- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Running the Project](#running-the-project)
- [Key Models](#key-models)
- [Roadmap](#roadmap)
- [Security Note](#security-note)

---

A dbt-powered analytics project transforming raw Airbnb data through a medallion architecture (Bronze → Silver → Gold) inside Snowflake, with SCD Type 2 snapshots for slowly-changing dimensions.

---

## Architecture

```
Raw Airbnb CSV / Source Data
        │
        ▼
  Snowflake (RAW schema)
        │
        ├── Bronze  ←  dbt staging models (rename, cast, light cleaning)
        │
        ├── Silver  ←  dbt intermediate models (joins, business logic)
        │
        └── Gold    ←  dbt mart models (aggregations, final metrics)
                │
        Snapshots (SCD Type 2) — track dimension history over time
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Warehouse | Snowflake |
| Transformation | dbt-core + dbt-snowflake |
| Package Manager | Python `uv` |
| Snapshot Strategy | SCD Type 2 (dbt snapshots) |
| Target schemas | `bronze`, `silver`, `gold`, `snapshots` |

> **Roadmap**: AWS S3 ingestion layer is planned but not yet implemented (see Roadmap below).

---

## Project Structure

```
aws_dbt_snowflake_project/
├── dbt_project.yml           # dbt project config
├── packages.yml              # dbt package dependencies
├── models/
│   ├── staging/              # Bronze: source definitions + staging models
│   ├── intermediate/         # Silver: joined / enriched models
│   └── marts/                # Gold: final analytics-ready tables
│       ├── core/
│       └── marketing/
├── snapshots/                # SCD Type 2 snapshots
├── tests/                    # Custom data tests
├── macros/                   # Reusable Jinja macros
└── seeds/                    # Static reference data (CSV)
```

---

## Prerequisites

- **Snowflake** account with a warehouse, database, and schemas created
- **Python 3.11+** and [`uv`](https://github.com/astral-sh/uv) installed
- **dbt-snowflake** installed in your virtual environment

---

## Setup

### 1 — Install dependencies

```bash
uv venv && source .venv/bin/activate
uv pip install dbt-snowflake
```

### 2 — Configure dbt profile

Create `~/.dbt/profiles.yml` (**never commit this file**):

```yaml
airbnb:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <your_account>
      user: <your_user>
      password: <your_password>
      role: ACCOUNTADMIN
      database: AIRBNB
      warehouse: COMPUTE_WH
      schema: PUBLIC
      threads: 4
```

### 3 — Install dbt packages

```bash
dbt deps
```

---

## Running the Project

```bash
# Run all models
dbt run

# Run a specific layer
dbt run --select staging.*       # Bronze
dbt run --select intermediate.*  # Silver
dbt run --select marts.*         # Gold

# Run snapshots
dbt snapshot

# Run tests
dbt test

# Generate and serve docs
dbt docs generate && dbt docs serve
```

---

## Key Models

| Model | Layer | Description |
|---|---|---|
| `stg_listings` | Bronze | Cleaned Airbnb listings |
| `stg_hosts` | Bronze | Cleaned host dimension |
| `stg_reviews` | Bronze | Cleaned review fact |
| `dim_listings_cleansed` | Silver | Listings with business rules applied |
| `dim_hosts_cleansed` | Silver | Hosts with derived fields |
| `fct_reviews` | Gold | Review fact table with all dimensions |
| `mart_fullmoon_reviews` | Gold | Reviews correlated with full-moon dates |
| `scd_listings` | Snapshot | SCD Type 2 history of listing changes |

---

## Roadmap

- [ ] **AWS S3 ingestion** — land raw files in S3, load to Snowflake via Snowpipe or COPY INTO
- [ ] **CI/CD** — add GitHub Actions workflow for `dbt run` + `dbt test` on PR
- [ ] **Exposures** — document downstream BI dashboards in dbt
- [ ] **Elementary** — add dbt-elementary for data observability

---

## Security Note

`profiles.yml` contains Snowflake credentials and **must not be committed to version control**. Add it to `.gitignore` and store credentials in a secrets manager or environment variables.
