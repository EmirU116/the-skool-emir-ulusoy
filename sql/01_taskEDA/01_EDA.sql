ATTACH IF NOT EXISTS 'data/database/skool.duckdb' AS skool;
USE skool;

-- 1.a task

SELECT "Utbildningsområde", COUNT(*) AS antal_ansökningar
FROM education_applications
GROUP BY "Utbildningsområde"
ORDER BY antal_ansökningar DESC;

-- Task 1b
SELECT "Utbildningsområde", "Beslut"
FROM education_applications
WHERE Beslut = 'Beviljad';

-- Task 1b v2
SELECT "Utbildningsområde", COUNT(*) AS category_beviljad_count
FROM education_applications
WHERE Beslut = 'Beviljad'
GROUP BY "Utbildningsområde"
ORDER BY category_beviljad_count desc;

-- Task 1c
SELECT "Utbildningsområde", "Beslut" FROM education_applications
WHERE Beslut = 'Avslag';

-- Task 1c v2 
SELECT "Utbildningsområde", "Beslut", COUNT(*) AS avslag_count
FROM education_applications
WHERE Beslut = 'Avslag'
GROUP BY "Utbildningsområde", "Beslut"
ORDER BY avslag_count DESC;

-- Task 1.d (grouped per Utbildningsnamn, so we get one count per programme name)
SELECT Utbildningsnamn, COUNT(*) AS data_beviljad_count
FROM education_applications
WHERE "Utbildningsområde" = 'Data/IT' AND "Beslut" = 'Beviljad'
GROUP BY Utbildningsnamn
ORDER BY data_beviljad_count desc;

-- Task 1.e
SELECT "Utbildningsområde",Utbildningsnamn, Beslut, COUNT(*) AS data_count_avslag
FROM education_applications
WHERE "Utbildningsområde" = 'Data/IT' AND Beslut = 'Avslag'
GROUP BY ALL
ORDER BY data_count_avslag desc;

-- Task 1.f
SELECT
  "Utbildningsområde",
  Utbildningsnamn,
  "Utbildningsanordnare administrativ enhet", 
  Beslut,
  COUNT(*) AS ordnare_count_beviljad
FROM education_applications
WHERE "Utbildningsområde" = 'Data/IT' AND Beslut = 'Beviljad'
GROUP BY ALL
ORDER BY ordnare_count_beviljad DESC;

-- 1.g v1
SELECT 
  Beslut,
  "Län",
  COUNT(*) AS antal_beviljade
FROM
  education_applications
WHERE Beslut = 'Beviljad'
GROUP BY ALL
ORDER BY antal_beviljade DESC
LIMIT 5;

-- 1.g v2
-- 'Flera kommuner' is not a county (programmes run in several municipalities), so it is excluded
SELECT
  "Län",
  COUNT(*) AS antal_beviljade
FROM
  education_applications
WHERE Beslut = 'Beviljad' AND "Län" <> 'Flera kommuner'
GROUP BY "Län"
ORDER BY antal_beviljade DESC
LIMIT 5;

-- Task 1h version 3 
SELECT
  "Utbildningsområde",
  ROUND(COUNT(*) FILTER(WHERE Studieform = 'Distans') * 100.0 / COUNT(*), 1) AS "andel_distans %",
  ROUND(COUNT(*) FILTER(WHERE Studieform = 'Bunden') * 100.0 / COUNT(*), 1) AS "andel_bunden %"
FROM education_applications
GROUP BY "Utbildningsområde"
ORDER BY "Utbildningsområde";

-- task 1.i
-- '%AI%' matches AI anywhere in the name ('%AI' only matched names ending with AI)
SELECT
  Utbildningsnamn,
  COUNT(*) AS antal_ai_utbildningar
FROM education_applications
WHERE Utbildningsnamn LIKE '%AI%'
GROUP BY Utbildningsnamn;
