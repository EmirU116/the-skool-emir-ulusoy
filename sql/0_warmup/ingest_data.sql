CREATE TABLE education_applications AS
SELECT *
FROM read_xlsx(
    'data/raw/resultat-ansokningsomgang-2025.xlsx',
    sheet = 'Tabell 3',
    range = 'A7:AB1190',
    header = TRUE,
    all_varchar = TRUE
);


