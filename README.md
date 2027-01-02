# The Skool – Analysis of Vocational Education Applications 2025

An analysis of MYH's decisions on higher vocational education (YH) programs in 2025, using SQL and DuckDB.
The goal is to help The Skool make data-driven decisions about which programs to apply for.

## Data

`data/resultat_2025.xlsx` from MYH, sheet *Tabell 3* (1,184 applications).

## Structure

| File                             | Content                                                      |
| -------------------------------- | ------------------------------------------------------------ |
| `sql/00_ladda_data.sql`        | Loads the Excel file into the table `ansokningar`          |
| `sql/01_grundlaggande_eda.sql` | Task 1: basic exploratory analysis (a–i)                    |
| `sql/02_datadrivna_beslut.sql` | Task 2: three own questions (window function, EXCEPT, regex) |
| `presentation/`                | Slides (pdf)                                                 |

## How to run

```bash
duckdb the_skool.duckdb
.read sql/00_ladda_data.sql
.read sql/01_grundlaggande_eda.sql
.read sql/02_datadrivna_beslut.sql
```

## Results

**Task 1a – Applications per education area.** Data/IT is one of the largest areas (220 applications) but has the most rejections (189).

![Task 1a](images/task1_a.png)

**Task 2, question 1 – Share of all applications (window function).** Data/IT accounts for 18.6% of all applications.

![Task 2 question 1](images/task2_q1.png)

**Task 2, question 3 – Security programs (regex).** 25% of the security applications were approved, compared with about 14% for Data/IT overall.

![Task 2 question 3](images/task2_q3.png)

**Conclusion:** Data/IT is large and hard to get approved, but security programs stand out as a better choice for The Skool.

## AI use

I used AI (Claude) strictly as a sounding board for troubleshooting and structuring this README. All SQL queries and data analysis were carried out and verified by me in DuckDB.
