-- Uppgift 1: grundläggande EDA på Tabell 3 (ansökningsomgång 2025)
-- Kör först 00_ladda_data.sql så att tabellen ansokningar finns.

-- a) Antal ansökningar per utbildningsområde, sorterat på flest ansökningar
SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansokningar
FROM ansokningar
GROUP BY "Utbildningsområde"
ORDER BY antal_ansokningar DESC;

-- b) Antal beviljade ansökningar per utbildningsområde
SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE Beslut = 'Beviljad'
GROUP BY "Utbildningsområde"
ORDER BY antal_beviljade DESC;

-- c) Antal avslagna ansökningar per utbildningsområde
SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_avslag
FROM ansokningar
WHERE Beslut = 'Avslag'
GROUP BY "Utbildningsområde"
ORDER BY antal_avslag DESC;

-- I d-f städas utbildningsnamnen: samma utbildning förekommer ibland med olika
-- stora/små bokstäver eller med mellanslag på slutet (t.ex. "Data Engineer" och
-- "Data engineer"). Vi grupperar därför på LOWER(TRIM(...)) och visar ett av namnen.

-- d) Antal beviljade ansökningar per utbildningsnamn inom Data/IT
SELECT
    MIN(TRIM(Utbildningsnamn)) AS utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
  AND Beslut = 'Beviljad'
GROUP BY LOWER(TRIM(Utbildningsnamn))
ORDER BY antal_beviljade DESC, utbildningsnamn;

-- e) Antal avslagna ansökningar per utbildningsnamn inom Data/IT
SELECT
    MIN(TRIM(Utbildningsnamn)) AS utbildningsnamn,
    COUNT(*) AS antal_avslag
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
  AND Beslut = 'Avslag'
GROUP BY LOWER(TRIM(Utbildningsnamn))
ORDER BY antal_avslag DESC, utbildningsnamn;

-- f) Antal beviljade ansökningar per utbildningsanordnare och utbildningsnamn inom Data/IT
SELECT
    TRIM("Utbildningsanordnare administrativ enhet") AS utbildningsanordnare,
    MIN(TRIM(Utbildningsnamn)) AS utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
  AND Beslut = 'Beviljad'
GROUP BY utbildningsanordnare, LOWER(TRIM(Utbildningsnamn))
ORDER BY utbildningsanordnare, antal_beviljade DESC;
