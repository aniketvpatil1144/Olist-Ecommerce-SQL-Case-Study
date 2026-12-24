"""Run every analysis query in sql/02-09 against MySQL and save each result to results/Qxx_name.csv.

Usage:
    pip install mysql-connector-python
    python scripts/run_queries.py --user root --password YOUR_PASSWORD
"""
import argparse, csv, re
from pathlib import Path
import mysql.connector

ROOT = Path(__file__).resolve().parents[1]


def statements(sql_text):
    """Yield (question_id, title, statement) for every query marked '-- Qxx: title'."""
    for chunk in sql_text.split(";"):
        m = re.search(r"--\s*(Q\d+):\s*(.+)", chunk)
        body = "\n".join(l for l in chunk.splitlines() if not l.strip().startswith("--")).strip()
        if m and body:
            yield m.group(1), m.group(2).strip(), body


def slug(text):
    return re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")[:50]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="localhost")
    ap.add_argument("--user", default="root")
    ap.add_argument("--password", default="")
    args = ap.parse_args()

    con = mysql.connector.connect(host=args.host, user=args.user, password=args.password, database="olist")
    cur = con.cursor()
    out = ROOT / "results"
    out.mkdir(exist_ok=True)
    for f in sorted((ROOT / "sql").glob("0[2-9]_*.sql")):
        for qid, title, stmt in statements(f.read_text(encoding="utf-8")):
            cur.execute(stmt)
            rows = cur.fetchall()
            cols = [d[0] for d in cur.description]
            path = out / f"{qid}_{slug(title)}.csv"
            with open(path, "w", newline="", encoding="utf-8") as fh:
                w = csv.writer(fh)
                w.writerow(cols)
                w.writerows(rows)
            print(f"{qid}  {len(rows):>4} rows  {title}")
    con.close()


if __name__ == "__main__":
    main()
