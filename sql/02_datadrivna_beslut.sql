-- Uppgift 2: datadrivna beslut för The Skool
-- Kör först 00_ladda_data.sql så att tabellen ansokningar finns.

-- ---------------------------------------------------------------------------
-- Fråga 1 (window functions)
-- Vilka inriktningar (SUN5) inom Data/IT har högst chans att beviljas,
-- och hur stor del av konkurrensen står de för?
--
-- Varför: Data/IT har flest avslag av alla områden (189 av 220). För The Skool
-- är det viktigt att veta i vilka inriktningar MYH faktiskt ser ett behov,
-- så att nästa ansökan läggs där chansen att beviljas är störst.
--
-- SUM(...) OVER () räknar totalen över alla rader i resultatet, så vi kan få
-- varje inriktnings andel av alla Data/IT-ansökningar utan en extra subquery.
-- RANK() OVER rangordnar inriktningarna efter beviljandegrad.
-- ---------------------------------------------------------------------------
WITH per_inriktning AS (
    SELECT
        "SUN5 inriktning namn" AS inriktning,
        COUNT(*) AS antal_ansokningar,
        COUNT(*) FILTER (WHERE Beslut = 'Beviljad') AS antal_beviljade
    FROM ansokningar
    WHERE "Utbildningsområde" = 'Data/IT'
    GROUP BY inriktning
)
SELECT
    RANK() OVER (ORDER BY antal_beviljade / antal_ansokningar DESC) AS rank_beviljandegrad,
    inriktning,
    antal_ansokningar,
    antal_beviljade,
    ROUND(100 * antal_beviljade / antal_ansokningar, 1) AS beviljandegrad_procent,
    ROUND(100 * antal_ansokningar / SUM(antal_ansokningar) OVER (), 1) AS andel_av_dataIT_ansokningar_procent
FROM per_inriktning
ORDER BY rank_beviljandegrad, antal_ansokningar DESC;


-- ---------------------------------------------------------------------------
-- Fråga 2 (set operations)
-- Vilka utbildningsanordnare sökte inom Data/IT men fick inte en enda
-- ansökan beviljad?
--
-- Varför: det är The Skools direkta konkurrenter på Data/IT-marknaden som
-- inte lyckades i år. Om många anordnare får allt avslaget visar det att MYH
-- är restriktiva inom området, och anordnarna kan bli samarbetspartner eller
-- tänkbara uppköp. Det visar också vilka anordnare som kan komma att söka
-- igen nästa år med förbättrade ansökningar.
--
-- EXCEPT tar alla anordnare som sökt inom Data/IT och tar bort de som har
-- minst en beviljad ansökan. Kvar blir de som bara fått avslag.
-- ---------------------------------------------------------------------------
WITH bara_avslag AS (
    SELECT TRIM("Utbildningsanordnare administrativ enhet") AS utbildningsanordnare
    FROM ansokningar
    WHERE "Utbildningsområde" = 'Data/IT'

    EXCEPT

    SELECT TRIM("Utbildningsanordnare administrativ enhet")
    FROM ansokningar
    WHERE "Utbildningsområde" = 'Data/IT'
      AND Beslut = 'Beviljad'
)
SELECT
    b.utbildningsanordnare,
    COUNT(*) AS antal_avslagna_dataIT_ansokningar
FROM bara_avslag AS b
JOIN ansokningar AS a
  ON TRIM(a."Utbildningsanordnare administrativ enhet") = b.utbildningsanordnare
 AND a."Utbildningsområde" = 'Data/IT'
GROUP BY b.utbildningsanordnare
ORDER BY antal_avslagna_dataIT_ansokningar DESC, b.utbildningsanordnare;


-- ---------------------------------------------------------------------------
-- Fråga 3 (regex functions)
-- Vilka teknikinriktningar i utbildningsnamnen inom Data/IT beviljas oftast?
--
-- Varför: SUN5-koderna är breda, men utbildningsnamnen visar vad
-- utbildningen faktiskt handlar om (AI, säkerhet, moln, webb osv.). Genom att
-- gruppera på nyckelord i namnen ser The Skool vilka trender MYH belönar och
-- vilka typer av utbildningar som är "mättade" (många ansökningar, få beviljade).
--
-- regexp_matches(text, mönster, 'i') returnerar true om mönstret finns i texten.
-- 'i' gör matchningen skiftlägesokänslig. \b är en ordgräns, så t.ex. \bAI\b
-- inte träffar "Sustainable". CASE väljer den första kategorin som matchar,
-- så ordningen avgör vilken kategori en utbildning hamnar i.
-- ---------------------------------------------------------------------------
WITH klassad AS (
    SELECT
        CASE
            WHEN regexp_matches(Utbildningsnamn, '\bAI\b')
              OR regexp_matches(Utbildningsnamn, 'maskininlärning|machine learning', 'i')
                THEN 'AI / maskininlärning'
            WHEN regexp_matches(Utbildningsnamn, 'säkerhet|sårbarhet|incident|secur|cyber|vulnerab|\bSOC\b|\bIAM\b', 'i')
                THEN 'IT-säkerhet'
            WHEN regexp_matches(Utbildningsnamn, 'moln|cloud|infrastru|nätverk|network|devops|drift|ops\b|operations|systemadministratör|microsoft 365', 'i')
                THEN 'Moln, infrastruktur och drift'
            WHEN regexp_matches(Utbildningsnamn, 'data|analy|\bBI\b', 'i')
                THEN 'Data och analys'
            WHEN regexp_matches(Utbildningsnamn, 'test|\bQA\b|performance', 'i')
                THEN 'Test och kvalitet'
            WHEN regexp_matches(Utbildningsnamn, 'embedded|inbyggd|\bIoT\b|systemingenjör', 'i')
                THEN 'Inbyggda system och IoT'
            WHEN regexp_matches(Utbildningsnamn, '\bUX\b|\bUI\b|design', 'i')
                THEN 'UX och design'
            WHEN regexp_matches(Utbildningsnamn, 'projekt|project|samordnare|transformation|\blead\b|suverän', 'i')
                THEN 'IT-projektledning och styrning'
            WHEN regexp_matches(Utbildningsnamn, 'utvecklare|developer|programm|fullstack|frontend|backend|webb|\.NET|java|python|spel|game', 'i')
                THEN 'Systemutveckling, webb och spel'
            ELSE 'Övrigt'
        END AS teknikinriktning,
        Beslut
    FROM ansokningar
    WHERE "Utbildningsområde" = 'Data/IT'
)
SELECT
    teknikinriktning,
    COUNT(*) AS antal_ansokningar,
    COUNT(*) FILTER (WHERE Beslut = 'Beviljad') AS antal_beviljade,
    ROUND(100 * COUNT(*) FILTER (WHERE Beslut = 'Beviljad') / COUNT(*), 1) AS beviljandegrad_procent
FROM klassad
GROUP BY teknikinriktning
ORDER BY beviljandegrad_procent DESC, antal_ansokningar DESC;
