-- Uppgift 0: läs in Tabell 3 från MYH:s Excel-fil till DuckDB
CREATE OR REPLACE TABLE ansokningar AS
SELECT *
FROM read_xlsx('data/resultat_2025.xlsx', sheet = 'Tabell 3', range = 'A7:AB1191');
