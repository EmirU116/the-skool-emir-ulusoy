# The Skool – YH Application Analysis 2025

An SQL analysis (DuckDB) of the results of Myndigheten för yrkeshögskolan's (MYH) **2025 application round** for YH programmes. The goal is to help the education provider **The Skool** make data-driven decisions about which areas, programmes and regions get approved.

## Background

To run a YH programme or course with government funding, an education provider has to apply to MYH. Every application must show that the programme is anchored in working life and that there is a real need for people with that education. MYH then approves (*Beviljad*) or rejects (*Avslag*) each application.

## Data

| | |
|---|---|
| **Source** | MYH – *Resultat ansökningsomgång 2025* |
| **File** | [data/raw/resultat-ansokningsomgang-2025.xlsx](data/raw/resultat-ansokningsomgang-2025.xlsx) |
| **Sheet used** | `Tabell 3`, range `A7:AB1190` (one row per application) |
| **Table in DuckDB** | `education_applications` |

## Tech stack

- **DuckDB**: database and SQL engine
- **SQL**: all analysis
- **Python** packages listed in `requirements.txt`: `duckdb`, `pandas`

## Project structure

```
skool-lab/
├── data/
│   ├── raw/                 # Original Excel file from MYH
│   └── database/            # skool.duckdb
├── sql/
│   ├── 0_warmup/
│   │   └── ingest_data.sql  # Load Tabell 3 into DuckDB
│   ├── 00_type_casting/
│   │   ├── 01_cast_integers.sql      # Number columns --> INTEGER
│   │   └── 02_cast_text_columns.sql  # Trim names, Ja/Nej --> BOOLEAN, categories --> ENUM
│   └── 01_taskEDA/
│       └── 01_EDA.sql       # Task 1 – basic EDA
├── requirements.txt
└── README.md
```

## How to run

Always start from the project root (`skool-lab/`), because the scripts use paths relative to it. Each script begins with:

```sql
ATTACH IF NOT EXISTS 'data/database/skool.duckdb' AS skool;
USE skool;
```

so the same scripts work in both the DuckDB UI and VS Code:

- **DuckDB UI:** `duckdb data/database/skool.duckdb -ui`
- **VS Code (DuckDB extension):** open the `skool-lab` folder as the workspace and run the scripts.

Run the scripts in this order:

1. `sql/0_warmup/ingest_data.sql`
2. `sql/00_type_casting/01_cast_integers.sql`
3. `sql/00_type_casting/02_cast_text_columns.sql`
4. `sql/01_taskEDA/01_EDA.sql`

The database is created with `STORAGE_VERSION 'v1.0.0'`, so both newer and older DuckDB versions can open it.

## Approach – ELT

For this assignment I use **ELT (Extract, Load, Transform)**: I store the source data in the database first, then decide how to transform it. This gives me:

- **Flexibility**: I can change transformations without reimporting.
- **Safe raw data**: the original imported values are kept intact.
- **In-database processing**: calculations, transformations and analysis run inside DuckDB instead of exporting the raw data to Python or Excel.

## Task 0 – Ingestion

Tabell 3 is loaded into DuckDB with `read_xlsx()`. Every column is read as text (`all_varchar = TRUE`), so nothing is lost or misread on import:

```sql
CREATE TABLE education_applications AS
SELECT *
FROM read_xlsx(
    'data/raw/resultat-ansokningsomgang-2025.xlsx',
    sheet = 'Tabell 3',
    range = 'A7:AB1190',
    header = TRUE,
    all_varchar = TRUE
);
```

### Type casting

In [01_cast_integers.sql](sql/00_type_casting/01_cast_integers.sql), numeric columns are cast to `INTEGER`. These include `YH-poäng`, `Studietakt %`, `Antal kommuner`, `SeQF nivå`, `Sökta utbildningsomgångar` and the columns for applied-for and approved seats (`Sökta platser`, `Beviljade platser`). Before each cast I ran a `GROUP BY` to look for unexpected values. For example, `SeQF nivå` contained blank strings, so it was cast like this:

```sql
ALTER TABLE education_applications
ALTER "SeQF nivå" TYPE INTEGER
USING NULLIF(TRIM("SeQF nivå"), '')::INTEGER;
```

In [02_cast_text_columns.sql](sql/00_type_casting/02_cast_text_columns.sql), the remaining text columns are cleaned:

- **Trimmed names:** `Utbildningsnamn`, `SUN5 inriktning namn` and `Utbildningsanordnare administrativ enhet` had trailing spaces (e.g. `'.NET Developer '`). Without trimming, `GROUP BY` counted them as separate programmes (835 distinct names before, 803 after).
- **BOOLEAN:** `Flera kommuner` and `Smalt yrkesområde` only hold `Ja`/`Nej`.
- **ENUM:** `Beslut`, `Studieform`, `Examenstyp` and `Huvudmannatyp` have a small fixed set of values. An ENUM rejects any value that is not in the list.
- **Kept as VARCHAR:** free text and columns with many different values (`Utbildningsnamn`, `Län`, `Kommun`, `Diarienummer`, `SUN5 inriktning`, ...).

## Task 1 – Basic EDA

All queries are in [sql/01_taskEDA/01_EDA.sql](sql/01_taskEDA/01_EDA.sql).

| # | Question | Technique |
|---|---|---|
| a | Number of applications per education area, most first | `GROUP BY` + `ORDER BY ... DESC` |
| b | Number of approved applications per education area | `WHERE Beslut = 'Beviljad'` |
| c | Number of rejected applications per education area | `WHERE Beslut = 'Avslag'` |
| d | Approved applications per programme name within Data/IT | Filter on area + decision, `GROUP BY` |
| e | Rejected applications per programme name within Data/IT | `GROUP BY ALL` |
| f | Approved applications per provider and programme name within Data/IT | `GROUP BY ALL` |
| g | Top 5 counties (*län*) by approved applications (excluding "Flera kommuner") | `ORDER BY ... LIMIT 5` |
| h | Share of distance vs. campus-based (*bunden*) programmes per area | `COUNT(*) FILTER (WHERE ...)` |
| i | Number of programmes with "AI" in the name | `COUNT(*)` + `LIKE '%AI%'` |

Example, task 1h:

```sql
SELECT
  "Utbildningsområde",
  ROUND(COUNT(*) FILTER (WHERE Studieform = 'Distans') * 100.0 / COUNT(*), 1) AS "andel_distans %",
  ROUND(COUNT(*) FILTER (WHERE Studieform = 'Bunden')  * 100.0 / COUNT(*), 1) AS "andel_bunden %"
FROM education_applications
GROUP BY "Utbildningsområde"
ORDER BY "Utbildningsområde";
```

## LLM usage

This README was drafted with the help of Claude (Anthropic) and reviewed by me. All SQL was written by me.
