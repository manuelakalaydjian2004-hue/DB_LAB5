# Lab 5 — Part II · Library Database (Problem 2)

## Team
- 2304053 — Manuela Kalaydjian
- 2304045 — Sandra Tobia

## Files
- `problem2_DDL.sql` — creates the `library` database (7 tables + view `book_details`)
- `problem2_DML.sql` — seed data
- `problem2_Queries.sql` — the SQL of every page (F2.1–F2.6)
- `website/app.py` — the website

## Requirements
- MySQL 8.0.31+ (needed for `INTERSECT` / `EXCEPT`)
- Python 3: `pip install mysql-connector-python`

## How to run
```bash
mysql -u root -p < problem2_DDL.sql
mysql -u root -p < problem2_DML.sql
cd website
python app.py          # then open http://localhost:8000
```

If your MySQL is not root with an empty password, edit `DB_CONFIG` at the top of `website/app.py`.

## Website pages
| Page | URL | Shows |
| --- | --- | --- |
| F2.1 | /f21 | Books above the average price |
| F2.2 | /f22 | Books and members that never borrowed |
| F2.3 | /f23 | Most expensive book of each category |
| F2.4 | /f24 | Members with above-average loans |
| F2.5 | /f25 | Review count and rating label per book |
| F2.6 | /f26 | UNION / INTERSECT / EXCEPT lists |

## Note
Put the Problem 1 files (`problem1_DDL.sql`, `problem1_DML.sql`, `problem1_Answers.txt`) in this folder too — the repo holds both problems.
