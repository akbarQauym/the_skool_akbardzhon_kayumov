-- Fråga 1 (window function): Hur stor andel av alla ansökningar har varje utbildningsområde?
-- Motivering: The Skool vill veta var konkurrensen är störst. Data/IT står för
-- 18,6 % av alla ansökningar, nästan lika mycket som Ekonomi och Teknik. Det är alltså
-- ett av de mest eftertraktade områdena att söka inom.

SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansokningar,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS andel_procent
FROM ansokningar
GROUP BY "Utbildningsområde"
ORDER BY antal_ansokningar DESC;



-- Fråga 2 (EXCEPT): Vilka anordnare sökte inom Data/IT men fick inget beviljat?
-- Motivering: 49 anordnare fick bara avslag. Det visar att det inte räcker att
-- vara stor eller känd för att få en utbildning beviljad. The Skool kan jämföra sig
-- med dem och undvika att söka samma typ av utbildningar.

SELECT DISTINCT TRIM("Utbildningsanordnare administrativ enhet") AS utbildningsanordnare
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
EXCEPT
SELECT DISTINCT TRIM("Utbildningsanordnare administrativ enhet")
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
  AND "Beslut" = 'Beviljad'
ORDER BY utbildningsanordnare;



-- Fråga 3 (regex): Hur går det för säkerhetsutbildningar inom Data/IT?
-- Motivering: IT-säkerhet är ett område där arbetsmarknaden efterfrågar folk.
-- 25 % av säkerhetsansökningarna beviljades, jämfört med cirka 14 % för Data/IT
-- totalt. Det tyder på att säkerhet är ett bättre val för The Skool än
-- breda utvecklarutbildningar.
SELECT
    Beslut,
    COUNT(*) AS antal
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
  AND regexp_matches(Utbildningsnamn, 'säkerhet|security', 'i')
GROUP BY Beslut
ORDER BY antal DESC;

