-- Changin column Antal Kommuner TYPE --> INT
ALTER TABLE education_applications
ALTER "Antal kommuner" TYPE INTEGER;

-- Changing column YH-Poäng type --> INT
ALTER TABLE education_applications
ALTER "YH-poäng" TYPE INTEGER;

-- Chaning column Studietakt % type --> INT
ALTER TABLE education_applications
ALTER "Studietakt %" TYPE INTEGER;

-- Chaning column SeQF nivå type --> INT
ALTER TABLE education_applications
ALTER "SeQF nivå" TYPE INTEGER;

-- Displaying x amount of times on each values in SeQF nivå to find all values
SELECT "SeQF nivå", COUNT(*)
FROM education_applications
GROUP BY "SeQF nivå"
ORDER BY "SeQF nivå";

-- Changing column type to INT, while also checking empty spaces that becomes null, and trims down spaces in the value.
ALTER TABLE education_applications
ALTER "SeQF nivå" TYPE INTEGER
USING NULLIF(TRIM("SeQF nivå"), '')::INTEGER;

-- Checking if there is any different values, incase there is something i have missed
SELECT "SeQF nivå", COUNT(*)
FROM education_applications
GROUP BY "SeQF nivå"
ORDER BY "SeQF nivå";

-- Inside the education_applications table, convert Sökta platser per utbildningsomgång to INT type
ALTER TABLE education_applications
ALTER "Sökta platser per utbildningsomgång" TYPE INTEGER;

SELECT "Beviljade utbildningsomgångar", COUNT(*)
FROM education_applications
GROUP BY "Beviljade utbildningsomgångar"
ORDER BY "Beviljade utbildningsomgångar";

ALTER TABLE education_applications
ALTER "Beviljade utbildningsomgångar" TYPE INTEGER;

SELECT "Sökta platser totalt", COUNT(*)
FROM education_applications
GROUP BY "Sökta platser totalt"
ORDER BY "Sökta platser totalt";

ALTER TABLE education_applications
ALTER "Sökta platser totalt" TYPE INTEGER;

SELECT "Beviljade platser utbildningsomgång 1", COUNT(*)
FROM education_applications
GROUP BY "Beviljade platser utbildningsomgång 1"
ORDER BY "Beviljade platser utbildningsomgång 1";

ALTER TABLE education_applications
ALTER "Beviljade platser utbildningsomgång 1" TYPE INTEGER;

ALTER TABLE education_applications
ALTER "Beviljade platser utbildningsomgång 2" TYPE INTEGER;

ALTER TABLE education_applications
ALTER "Beviljade platser utbildningsomgång 3" TYPE INTEGER;

ALTER TABLE education_applications
ALTER "Beviljade platser utbildningsomgång 4" TYPE INTEGER;

ALTER TABLE education_applications
ALTER "Beviljade platser utbildningsomgång 5" TYPE INTEGER;

ALTER TABLE education_applications
ALTER "Beviljade platser totalt" TYPE INTEGER;