# QC Analytics

SQL-first quality control reporting on a fictional, fixed laboratory snapshot (21 December 2026).

## Run
Python 3.10+, no dependencies.
```bash
python report.py
python -m unittest -v
```
Open qc_report.html. The demo database is built in memory from schema.sql. Each query is separately readable in queries.sql.

## Demonstrated skills
- Relational JOINs and a reporting view.
- Conditional aggregation, GROUP BY, HAVING, CTEs and NULLIF.
- Turnaround days, overdue tests and explicit OOS denominators.
- HTML rendering and reproducible automated tests.

The sample report has 8 assigned tests, 6 completed tests (not necessarily approved) and 1 OOS. Reporting dates are fixed to the snapshot; actual historical reporting needs time-versioned status history. An OOS rate is an illustrative metric, not a release decision.

## Your independent extension
Add a query that calculates average turnaround time by analytical test. Explain the difference between an inner join and a left join when reporting products with no tests. Add an automated test and your own commit.

Fictional data, educational starter code. Not a validated GMP reporting system.
