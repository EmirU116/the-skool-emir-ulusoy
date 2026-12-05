CREATE OR REPLACE TABLE IF NOT EXISTS education_application AS
SELECT
    *
FROM
    read_xlsx (
        'data/raw/resultat-ansokningsomgang-2025.xlsx',
        sheet = 'Tabell 3',
        range = 'A:AB',
        header = FALSE,
    );