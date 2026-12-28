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

-- g) Topp 5 län efter antal beviljade ansökningar
-- "Flera kommuner" är inget län utan betyder att utbildningen bedrivs på flera
-- orter samtidigt, så de raderna tas bort här.
SELECT
    "Län",
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE Beslut = 'Beviljad'
  AND "Län" <> 'Flera kommuner'
GROUP BY "Län"
ORDER BY antal_beviljade DESC
LIMIT 5;

-- h) Andel distans och andel bundna utbildningar inom respektive utbildningsområde
-- AVG över ett villkor (1 = sant, 0 = falskt) ger andelen rader där villkoret gäller.
SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansokningar,
    ROUND(100 * AVG(CASE WHEN Studieform = 'Distans' THEN 1 ELSE 0 END), 1) AS andel_distans_procent,
    ROUND(100 * AVG(CASE WHEN Studieform = 'Bunden'  THEN 1 ELSE 0 END), 1) AS andel_bunden_procent
FROM ansokningar
GROUP BY "Utbildningsområde"
ORDER BY andel_distans_procent DESC;

-- i) Antal utbildningar som innehåller ordet AI
-- \b är en ordgräns, så "AI" måste stå som ett eget ord (t.ex. "AI-utvecklare",
-- "inriktning AI"). En vanlig ILIKE '%ai%' skulle även träffa ord som
-- "Sustainable" och "Maintenance".
SELECT
    COUNT(*) AS antal_utbildningar_med_ai
FROM ansokningar
WHERE regexp_matches(Utbildningsnamn, '\bAI\b');
