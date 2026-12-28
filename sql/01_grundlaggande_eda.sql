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
