import html
import mysql.connector
from http.server import HTTPServer, BaseHTTPRequestHandler

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3306,
    "user": "root",
    "password": "1111",
    "database": "library",
}

HOST, PORT = "127.0.0.1", 8000

PAGES = {
    "f21": ("F2.1 · Above the average", "scalar subquery",
            "The books that cost more than the average price of the "
            "library, most expensive first. Every row also shows the "
            "average price of the whole library.",
            [("Above-average books, most expensive first", """
                SELECT bd.title,
                       bd.price,
                       (SELECT AVG(price) FROM book) AS library_average_price
                FROM book_details bd
                WHERE bd.price > (SELECT AVG(price) FROM book)
                ORDER BY bd.price DESC""")]),

    "f22": ("F2.2 · Never borrowed", "NOT EXISTS",
            "Books that no member ever borrowed, and members that never "
            "borrowed a single book.",
            [("(a) The books that were never borrowed", """
                SELECT b.book_id, b.title, b.price
                FROM book b
                WHERE NOT EXISTS (SELECT *
                                  FROM loan l
                                  WHERE l.book_id = b.book_id)
                ORDER BY b.book_id"""),
             ("(b) The members who never borrowed a book", """
                SELECT m.member_id, m.name, m.email
                FROM member m
                WHERE NOT EXISTS (SELECT *
                                  FROM loan l
                                  WHERE l.member_id = m.member_id)
                ORDER BY m.member_id""")]),

    "f23": ("F2.3 · Best of the category", "correlated subquery",
            "For every category: its most expensive book, and the books "
            "that cost more than the average price of their own category.",
            [("(a) The most expensive book of each category", """
                SELECT c.name AS category_name,
                       bd.title,
                       bd.price
                FROM book_details bd
                JOIN category c ON c.category_id = bd.category_id
                WHERE bd.price = (SELECT MAX(x.price)
                                  FROM book x
                                  WHERE x.category_id = bd.category_id)
                ORDER BY c.name"""),
             ("(b) Books above the average price of their own category", """
                SELECT c.name AS category_name,
                       bd.title,
                       bd.price,
                       (SELECT ROUND(AVG(x.price), 2)
                        FROM book x
                        WHERE x.category_id = bd.category_id) AS category_average
                FROM book_details bd
                JOIN category c ON c.category_id = bd.category_id
                WHERE bd.price > (SELECT AVG(x.price)
                                  FROM book x
                                  WHERE x.category_id = bd.category_id)
                ORDER BY c.name, bd.price DESC""")]),

    "f24": ("F2.4 · Active members", "derived table, EXISTS",
            "How many loans does the average member have (members with 0 "
            "loans count too), who borrows more than that, and which "
            "authors have at least one borrowed book.",
            [("(a) The average number of loans per member (0-loan members count)",
              """
                SELECT ROUND(AVG(t.loans), 2) AS average_loans_per_member
                FROM (SELECT COUNT(l.loan_id) AS loans
                      FROM member m
                      LEFT JOIN loan l ON l.member_id = m.member_id
                      GROUP BY m.member_id) t"""),
             ("(a) The members with more loans than the average", """
                SELECT m.member_id,
                       m.name,
                       COUNT(l.loan_id) AS loans
                FROM member m
                JOIN loan l ON l.member_id = m.member_id
                GROUP BY m.member_id, m.name
                HAVING COUNT(l.loan_id) > (SELECT AVG(t.loans)
                                           FROM (SELECT COUNT(ll.loan_id) AS loans
                                                 FROM member mm
                                                 LEFT JOIN loan ll ON ll.member_id = mm.member_id
                                                 GROUP BY mm.member_id) t)
                ORDER BY loans DESC"""),
             ("(b) The authors with at least one borrowed book", """
                SELECT a.author_id,
                       a.name
                FROM author a
                WHERE EXISTS (SELECT *
                              FROM book b
                              JOIN loan l ON l.book_id = b.book_id
                              WHERE b.author_id = a.author_id)
                ORDER BY a.name""")]),

    "f25": ("F2.5 · Reviews", "LEFT JOIN, CASE, COALESCE, HAVING",
            "Every book with its reviews: how many, the average rating "
            "(0 if none) and a label, plus the books rated above the "
            "average of all ratings.",
            [("(a) Every book: number of reviews, average rating, label", """
                SELECT b.book_id,
                       b.title,
                       COUNT(r.review_id)                   AS num_reviews,
                       COALESCE(ROUND(AVG(r.rating), 2), 0) AS average_rating,
                       CASE
                           WHEN AVG(r.rating) IS NULL THEN 'No review'
                           WHEN AVG(r.rating) >= 4.5  THEN 'Excellent'
                           WHEN AVG(r.rating) >= 3.5  THEN 'Good'
                           ELSE 'Fair'
                       END AS label
                FROM book b
                LEFT JOIN review r ON r.book_id = b.book_id
                GROUP BY b.book_id, b.title
                ORDER BY average_rating DESC, b.title"""),
             ("(b) Books whose average rating is above the average of all ratings",
              """
                SELECT b.book_id,
                       b.title,
                       AVG(r.rating) AS average_rating
                FROM book b
                JOIN review r ON r.book_id = b.book_id
                GROUP BY b.book_id, b.title
                HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
                ORDER BY average_rating DESC""")]),

    "f26": ("F2.6 · Countries and people", "UNION, INTERSECT, EXCEPT",
            "Set operations on the countries of authors and publishers, "
            "and one combined list of authors and members.",
            [("(a) The countries of authors and publishers, each once", """
                SELECT country FROM author
                UNION
                SELECT country FROM publisher
                ORDER BY country"""),
             ("(b) Countries that have both an author and a publisher", """
                SELECT country FROM author
                INTERSECT
                SELECT country FROM publisher
                ORDER BY country"""),
             ("(c) Countries that have an author but no publisher", """
                SELECT country FROM author
                EXCEPT
                SELECT country FROM publisher
                ORDER BY country"""),
             ("(d) Authors and members in one list, sorted by name", """
                SELECT name, 'Author' AS type
                FROM author
                UNION ALL
                SELECT name, 'Member' AS type
                FROM member
                ORDER BY name""")]),
}

NAV = [("Home", "/")] + [(key.upper(), "/" + key) for key in PAGES]

STYLE = """
:root { --ink:#1c2433; --brand:#1f4e8c; --brand2:#2f74d0; --bg:#f4f6fa;
        --card:#ffffff; --line:#dde4ee; --soft:#6b7686; }
* { box-sizing: border-box; }
body { margin:0; font-family: system-ui, -apple-system, "Segoe UI", Roboto,
       "Noto Sans", Arial, sans-serif; background:var(--bg); color:var(--ink);
       line-height:1.55; }
header.site { background:linear-gradient(135deg, var(--brand), var(--brand2));
       color:#fff; padding:clamp(1.2rem, 4vw, 2.2rem) clamp(1rem, 4vw, 2.5rem); }
header.site h1 { margin:0; font-size:clamp(1.35rem, 4.5vw, 2rem); }
header.site p  { margin:.35rem 0 0; opacity:.85; font-size:clamp(.85rem, 2.5vw, 1rem); }
nav { background:var(--card); border-bottom:1px solid var(--line);
      padding:.5rem clamp(1rem, 4vw, 2.5rem); display:flex; flex-wrap:wrap; gap:.35rem; }
nav a { text-decoration:none; color:var(--brand); font-weight:600;
        padding:.4rem .8rem; border-radius:.5rem; font-size:clamp(.82rem, 2.4vw, .95rem); }
nav a:hover { background:#e8f0fc; }
nav a.active { background:var(--brand); color:#fff; }
main { max-width:960px; margin:0 auto; padding:clamp(1rem, 4vw, 2rem); }
h2 { font-size:clamp(1.2rem, 4vw, 1.6rem); margin:.2rem 0 .3rem; }
.badge { display:inline-block; background:#e8f0fc; color:var(--brand);
         border-radius:999px; padding:.15rem .8rem; font-size:.8rem;
         font-weight:600; margin-bottom:.6rem; }
.desc { color:var(--soft); margin:.2rem 0 1.2rem; }
section.card { background:var(--card); border:1px solid var(--line);
         border-radius:.8rem; padding:clamp(.9rem, 3vw, 1.4rem);
         margin-bottom:1.2rem; }
section.card h3 { margin:0 0 .6rem; font-size:clamp(1rem, 3vw, 1.15rem); }
.table-wrap { overflow-x:auto; -webkit-overflow-scrolling:touch; }
table { border-collapse:collapse; width:100%; font-size:clamp(.8rem, 2.4vw, .92rem); }
th, td { border:1px solid var(--line); padding:.45rem .7rem; text-align:left;
         white-space:nowrap; }
th { background:#eef3fa; color:var(--brand); }
tbody tr:nth-child(even) { background:#f8fafd; }
details.sql { margin-top:.7rem; }
details.sql summary { cursor:pointer; color:var(--brand); font-weight:600;
         font-size:.85rem; }
pre { background:#0f172a; color:#dbe7ff; padding:.8rem 1rem; border-radius:.6rem;
      overflow-x:auto; font-size:.78rem; line-height:1.5; }
.count { color:var(--soft); font-size:.8rem; margin:.4rem 0 0; }
.error-box { background:#fdecec; border:1px solid #f5b5b5; color:#8c1d1d;
      border-radius:.8rem; padding:1rem 1.2rem; }
footer { text-align:center; color:var(--soft); font-size:.8rem;
      padding:1.5rem 1rem 2rem; }
"""

def page(title, body, active="/"):
    nav = "".join(f'<a href="{href}"' + (' class="active"' if href == active else '') + f'>{name}</a>'
                  for name, href in NAV)
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)} · Library</title>
<style>{STYLE}</style>
</head>
<body>
<header class="site">
  <h1>Library — Books, Members, Loans &amp; Reviews</h1>
  <p>Introduction to Database Systems · Lab 5 · Problem 2 website</p>
</header>
<nav>{nav}</nav>
<main>
{body}
</main>
<footer>Queries are the same as in problem2_Queries.sql · MySQL 8 · library database</footer>
</body>
</html>"""

def run_query(sql_text):
    conn = mysql.connector.connect(**DB_CONFIG)
    try:
        cur = conn.cursor()
        cur.execute(sql_text)
        cols = [d[0] for d in cur.description]
        rows = cur.fetchall()
        cur.close()
        return cols, rows
    finally:
        conn.close()

def table(cols, rows):
    th = "".join(f"<th>{html.escape(str(c))}</th>" for c in cols)
    trs = "".join("<tr>" + "".join(
        f"<td>{html.escape('NULL' if v is None else str(v))}</td>" for v in row) + "</tr>"
        for row in rows)
    return (f'<div class="table-wrap"><table><thead><tr>{th}</tr></thead>'
            f'<tbody>{trs}</tbody></table></div>'
            f'<p class="count">{len(rows)} row(s)</p>')

def error_body(err):
    return f"""<section class="error-box">
<h2>Cannot talk to the database</h2>
<p>{html.escape(str(err))}</p>
<p>Make sure MySQL is running and the database is built:</p>
<pre>mysql -u root -p &lt; problem2_DDL.sql
mysql -u root -p &lt; problem2_DML.sql</pre>
<p>Also check DB_CONFIG at the top of app.py.</p>
</section>"""

def home_body():
    cards = "".join(
        f'<section class="card"><h3><a href="/{key}">{html.escape(t[0])}</a></h3>'
        f'<p class="desc">{html.escape(t[2])}</p></section>'
        for key, t in PAGES.items())
    return f"""<h2>New pages of this lab</h2>
<p class="desc">Six pages, each built with the tools of Lab 5: subqueries,
set operators, CASE, COALESCE and the bonus view <code>book_details</code>.
Click a page to see its result; open the “SQL” panel inside to see the query.</p>
{cards}"""

def section(subtitle, sql_text):
    detail = (f'<details class="sql"><summary>SQL</summary>'
              f'<pre>{html.escape(sql_text.strip())}</pre></details>')
    try:
        cols, rows = run_query(sql_text)
        content = table(cols, rows)
    except Exception as e:
        content = (f'<div class="error-box">{html.escape(str(e))}</div>'
                   f'<p class="count">Run problem2_DDL.sql and problem2_DML.sql first.</p>')
    return (f'<section class="card"><h3>{html.escape(subtitle)}</h3>'
            f'{content}{detail}</section>')

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        path = self.path.rstrip("/") or "/"
        if path == "/":
            body = home_body()
            self._send(page("Home", body))
        elif path.lstrip("/") in PAGES:
            key = path.lstrip("/")
            title, badge, desc, sections = PAGES[key]
            body = (f'<span class="badge">{html.escape(badge)}</span>'
                    f'<h2>{html.escape(title)}</h2>'
                    f'<p class="desc">{html.escape(desc)}</p>'
                    + "".join(section(sub, q) for sub, q in sections))
            self._send(page(title, body, active=path))
        else:
            self._send(page("Not found", "<h2>Page not found</h2>",
                            active="/"), 404)

    def _send(self, text, code=200):
        data = text.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, fmt, *args):
        pass

if __name__ == "__main__":
    print(f"Library website running at http://localhost:{PORT}  (Ctrl+C to stop)")
    HTTPServer((HOST, PORT), Handler).serve_forever()
