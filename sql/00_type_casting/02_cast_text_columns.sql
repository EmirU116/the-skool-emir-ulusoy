ATTACH IF NOT EXISTS 'data/database/skool.duckdb' AS skool;
USE skool;

-- Run this after 01_cast_integers.sql.
-- The number columns are already INTEGER. This script handles the remaining text columns:
--   1. Trims stray spaces from the free-text name columns
--   2. Ja/Nej columns            --> BOOLEAN
--   3. Columns with a small fixed set of values --> ENUM
-- Columns that stay VARCHAR: Utbildningsområde, SUN5 inriktning (a code like '481ac'), SUN5 inriktning namn,
-- Utbildningsnamn, Diarienummer, Län, Kommun and Utbildningsanordnare administrativ enhet.
-- They are either free text or have many different values, so VARCHAR fits them best.


-- 1. TRIM TEXT COLUMNS

-- Some names end with a space, e.g. '.NET Developer ' and '.NET Developer'.
-- GROUP BY treats these as two different programmes, so they are trimmed.
-- Checking how many values have extra spaces before and after the trim
SELECT
    COUNT(*) FILTER (WHERE Utbildningsnamn <> TRIM(Utbildningsnamn)) AS utbildningsnamn_untrimmed,
    COUNT(*) FILTER (WHERE "SUN5 inriktning namn" <> TRIM("SUN5 inriktning namn")) AS sun5_namn_untrimmed,
    COUNT(*) FILTER (WHERE "Utbildningsanordnare administrativ enhet" <> TRIM("Utbildningsanordnare administrativ enhet")) AS anordnare_untrimmed,
    COUNT(DISTINCT Utbildningsnamn) AS distinct_names,
    COUNT(DISTINCT TRIM(Utbildningsnamn)) AS distinct_names_trimmed
FROM education_applications;

UPDATE education_applications
SET Utbildningsnamn = TRIM(Utbildningsnamn),
    "SUN5 inriktning namn" = TRIM("SUN5 inriktning namn"),
    "Utbildningsanordnare administrativ enhet" = TRIM("Utbildningsanordnare administrativ enhet");


-- 2. JA/NEJ --> BOOLEAN

-- Checking that the columns only hold 'Ja' and 'Nej'
SELECT "Flera kommuner", COUNT(*)
FROM education_applications
GROUP BY "Flera kommuner";

SELECT "Smalt yrkesområde", COUNT(*)
FROM education_applications
GROUP BY "Smalt yrkesområde";

-- 'Ja' becomes TRUE and 'Nej' becomes FALSE. Any other value becomes NULL, so check the queries above first.
-- ::VARCHAR is there so the script also works when the column is already BOOLEAN ('true'/'false')
ALTER TABLE education_applications
ALTER "Flera kommuner" TYPE BOOLEAN
USING CASE "Flera kommuner"::VARCHAR WHEN 'Ja' THEN TRUE WHEN 'true' THEN TRUE
                                     WHEN 'Nej' THEN FALSE WHEN 'false' THEN FALSE END;

ALTER TABLE education_applications
ALTER "Smalt yrkesområde" TYPE BOOLEAN
USING CASE "Smalt yrkesområde"::VARCHAR WHEN 'Ja' THEN TRUE WHEN 'true' THEN TRUE
                                        WHEN 'Nej' THEN FALSE WHEN 'false' THEN FALSE END;


-- 3. FIXED CATEGORIES --> ENUM

-- An ENUM only allows the listed values, and the values take less space than text.
-- If the data holds a value that is not in the list, the ALTER fails, so a typo cannot slip through.
-- Filters such as WHERE Beslut = 'Beviljad' work just like before.
-- Checking all values in each column before casting
SELECT Beslut, COUNT(*) FROM education_applications GROUP BY Beslut;
SELECT Studieform, COUNT(*) FROM education_applications GROUP BY Studieform;
SELECT Examenstyp, COUNT(*) FROM education_applications GROUP BY Examenstyp;
SELECT Huvudmannatyp, COUNT(*) FROM education_applications GROUP BY Huvudmannatyp;

ALTER TABLE education_applications
ALTER Beslut TYPE ENUM('Beviljad', 'Avslag', 'Återkallad');

ALTER TABLE education_applications
ALTER Studieform TYPE ENUM('Bunden', 'Distans');

ALTER TABLE education_applications
ALTER Examenstyp TYPE ENUM('Yrkeshögskoleexamen', 'KvalificeradYrkeshögskoleexamen', 'Ingen');

ALTER TABLE education_applications
ALTER Huvudmannatyp TYPE ENUM('Privat', 'Kommun', 'Region');


-- Final check of all column types
DESCRIBE education_applications;

FROM education_applications;
