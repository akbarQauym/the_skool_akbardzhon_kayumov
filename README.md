# The Skool – analys av MYH:s beslut 2025

Utbildningsanordnaren **The Skool** vill förstå vilka YH-program som beviljas av
Myndigheten för yrkeshögskolan (MYH), så att nästa ansökan kan läggas där chansen
är störst. I det här repot analyseras resultatet från ansökningsomgång 2025
(1 184 ansökningar om att få bedriva YH-program) med SQL i DuckDB.

## Data

- Källa: MYH, *Resultat ansökningsomgång 2025*, fil `data/resultat_2025.xlsx`
- Analysen använder **Tabell 3** (en rad per ansökan), inläst med DuckDB:s `read_xlsx()`

## Struktur

| Fil | Innehåll |
|---|---|
| `sql/00_ladda_data.sql` | Uppgift 0: läser in Tabell 3 till tabellen `ansokningar` |
| `sql/01_grundlaggande_eda.sql` | Uppgift 1: grundläggande EDA (a–i) |
| `sql/02_datadrivna_beslut.sql` | Uppgift 2: tre egna frågor med window functions, set operations och regex |
| `presentation/the_skool_presentation.pdf` | Uppgift 5: presentationen (finns även som `.pptx`) |

## Kör analysen

Med DuckDB CLI från repots rotmapp:

```bash
duckdb the_skool.duckdb
```

```sql
.read sql/00_ladda_data.sql
.read sql/01_grundlaggande_eda.sql
.read sql/02_datadrivna_beslut.sql
```

Databasfilen `the_skool.duckdb` ignoreras av git (se `.gitignore`) eftersom den
skapas av skripten.

## Uppgift 1 – grundläggande EDA

Bilderna nedan visar resultatet från frågorna i SQL-skripten, körda i DuckDB
mot Tabell 3.

Fråga 1 a visar att Ekonomi, Teknik och Data/IT är de tre områden som får flest
ansökningar:

![Uppgift 1 a: antal ansökningar per utbildningsområde](images/uppgift1_a_ansokningar_per_omrade.png)

**Ansökningar och beslut per utbildningsområde (topp 5 efter antal ansökningar)**

| Utbildningsområde | Ansökningar | Beviljade | Avslag |
|---|---:|---:|---:|
| Ekonomi, administration och försäljning | 239 | 86 | 153 |
| Teknik och tillverkning | 221 | 117 | 103 |
| Data/IT | 220 | 31 | 189 |
| Samhällsbyggnad och byggteknik | 180 | 71 | 109 |
| Hälso- och sjukvård samt socialt arbete | 127 | 68 | 59 |

Data/IT är det område med **flest avslag**: bara 31 av 220 ansökningar (14 %) beviljades.

**Topp 5 län efter beviljade ansökningar:** Stockholm (89), Västra Götaland (89),
Skåne (45), Jönköping (19), Östergötland (18). Rader med län = "Flera kommuner"
räknas inte, eftersom det inte är ett län.

![Uppgift 1 g: topp 5 län efter antal beviljade ansökningar](images/uppgift1_g_topp5_lan.png)

**Distans eller bunden:** inom Data/IT är 24,5 % av ansökningarna distans och
75,5 % bundna. Hälso- och sjukvård har högst andel distans bland de stora
områdena (72,4 %).

**Utbildningar med ordet AI:** 48. Sökningen använder regex med ordgränser
(`\bAI\b`) så att ord som "Sustainable" och "Maintenance" inte räknas med.

**Datakvalitet:** samma utbildningsnamn förekommer ibland med olika stora/små
bokstäver eller med mellanslag på slutet (t.ex. "Data Engineer" och
"Data engineer"). I uppgift 1 d–f grupperas därför namnen på `LOWER(TRIM(...))`.

## Uppgift 2 – datadrivna beslut

### 1. Vilka inriktningar inom Data/IT har högst beviljandegrad? (window functions)

`RANK() OVER` rangordnar SUN5-inriktningarna efter beviljandegrad och
`SUM() OVER ()` ger varje inriktnings andel av alla Data/IT-ansökningar.

| Inriktning | Ansökningar | Beviljade | Beviljandegrad |
|---|---:|---:|---:|
| Programmerare, spel | 6 | 4 | 66,7 % |
| Mjukvarutestare | 9 | 3 | 33,3 % |
| IT-infrastrukturtekniker | 16 | 4 | 25,0 % |
| IT-säkerhet | 33 | 7 | 21,2 % |
| Dataanalys och datavetenskap | 34 | 3 | 8,8 % |
| Systemhantering och programmering | 41 | 3 | 7,3 % |
| Webbutvecklare | 32 | 0 | 0,0 % |

Hela resultatet från frågan, där `rank_beviljandegrad` kommer från `RANK()` och
den sista kolumnen från `SUM() OVER ()`:

![Uppgift 2 fråga 1: beviljandegrad per inriktning med window functions](images/uppgift2_fraga1_window.png)

**Slutsats för The Skool:** webbutveckling är mättat (0 av 32 beviljade), medan
IT-säkerhet, test och infrastruktur har betydligt bättre chans.

### 2. Vilka anordnare sökte inom Data/IT men fick allt avslaget? (EXCEPT)

Alla anordnare som sökt inom Data/IT `EXCEPT` de som fått minst en ansökan
beviljad. Resultatet är **49 anordnare** som fick allt avslaget, bland annat
Jensen Education (15 avslag) och Chas Academy (7 avslag). Bara 19 anordnare
fick något beviljat inom Data/IT. Det visar hur hård konkurrensen är, och vilka
konkurrenter som sannolikt söker igen nästa år.

### 3. Vilka teknikinriktningar i utbildningsnamnen beviljas oftast? (regex)

Utbildningsnamnen inom Data/IT klassas med `regexp_matches()` på nyckelord
(AI, säkerhet, moln, data, test, UX, webb osv.).

![Uppgift 2 fråga 3: beviljandegrad per teknikinriktning med regex](images/uppgift2_fraga3_regex.png)

**Slutsats för The Skool:** AI är populärt att söka för men beviljas nästan
aldrig (1 av 31). IT-säkerhet kombinerar många ansökningar med hög
beviljandegrad och är det tydligaste området att satsa på.

## AI-användning

SQL-frågorna i uppgift 1 och 2, denna README, presentationen och
resultatbilderna i `images/` är gjorda med hjälp av AI (Claude). Bilderna är
resultatet av frågorna renderat som bild, inte skärmdumpar från DuckDB:s terminal.
