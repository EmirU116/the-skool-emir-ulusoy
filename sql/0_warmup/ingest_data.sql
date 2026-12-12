-- Open (or create) the project database.
-- IF NOT EXISTS: skips the attach when the file is already open (e.g. `duckdb data/database/skool.duckdb -ui`).
-- STORAGE_VERSION 'v1.0.0': only used when the file is created. It saves the file in an older format,
-- so both the DuckDB UI (new DuckDB) and the VS Code extension (older DuckDB) can read it.
ATTACH IF NOT EXISTS 'data/database/skool.duckdb' AS skool (STORAGE_VERSION 'v1.0.0');
USE skool;

-- Load Tabell 3 as raw text (ELT: load first, transform later).
-- OR REPLACE makes the script safe to run more than once.
CREATE OR REPLACE TABLE education_applications AS
SELECT *
FROM read_xlsx(
    'data/raw/resultat-ansokningsomgang-2025.xlsx',
    sheet = 'Tabell 3',
    range = 'A7:AB1190',
    header = TRUE,
    all_varchar = TRUE
);
