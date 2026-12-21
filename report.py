"""Run four SQL reports against a fictional snapshot and render HTML."""
import argparse
import html
import sqlite3
from datetime import date
from pathlib import Path

ROOT=Path(__file__).resolve().parent
TITLES=["Laboratory workload","Quality by product","Overdue tests","Batches requiring assessment"]

def prepare():
    conn=sqlite3.connect(":memory:")
    conn.row_factory=sqlite3.Row
    conn.executescript((ROOT/"schema.sql").read_text())
    return conn

def calculate(conn,as_of):
    date.fromisoformat(as_of)
    # The demo dataset is a current-state snapshot; historical status reconstruction needs event history.
    if as_of!="2026-12-21": raise ValueError("This fixed demo snapshot is dated 2026-12-21.")
    sql=(ROOT/"queries.sql").read_text()
    statements=[s.strip() for s in sql.split(";") if s.strip()]
    return {title:[dict(row) for row in conn.execute(query,{"as_of":as_of})]
        for title,query in zip(TITLES,statements)}

def table(records):
    if not records: return "<p>No matching records.</p>"
    keys=list(records[0])
    esc=lambda x:html.escape(str(x if x is not None else "—"))
    return "<table><thead><tr>"+"".join(f"<th>{esc(k.replace('_',' ').title())}</th>" for k in keys)+"</tr></thead><tbody>"+"".join("<tr>"+"".join(f"<td>{esc(r[k])}</td>" for k in keys)+"</tr>" for r in records)+"</tbody></table>"

def render(report,as_of,output):
    css="body{font-family:system-ui;color:#163740;background:#f2f6f5;max-width:1050px;margin:32px auto;padding:20px}header{border-bottom:3px solid #17877a;padding-bottom:15px}section{background:white;border:1px solid #d8e6e3;border-radius:12px;padding:20px;margin-top:18px;overflow:auto}table{border-collapse:collapse;width:100%}td,th{text-align:left;padding:12px;border-bottom:1px solid #e2eae8}th{background:#eff7f5;color:#39675e}"
    body="".join(f"<section><h2>{html.escape(title)}</h2>{table(data)}</section>" for title,data in report.items())
    Path(output).write_text(f'<!doctype html><html lang="en"><meta charset="utf-8"><title>QC analytics</title><style>{css}</style><header><h1>QC performance report</h1><p>Fictional snapshot • {html.escape(as_of)} • training use only</p></header>{body}</html>',encoding="utf-8")

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--as-of",default="2026-12-21");p.add_argument("--output",default="qc_report.html");a=p.parse_args()
    conn=prepare()
    try: render(calculate(conn,a.as_of),a.as_of,a.output)
    finally: conn.close()
    print(f"Created {a.output}")
if __name__=="__main__":main()
