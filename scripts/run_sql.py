import sqlite3
import sys
from pathlib import Path


def format_table(headers: list[str], rows: list[tuple]) -> str:
    str_rows = [[("NULL" if v is None else str(v)) for v in row] for row in rows]
    widths = [len(h) for h in headers]
    for row in str_rows:
        for idx, val in enumerate(row):
            if len(val) > widths[idx]:
                widths[idx] = len(val)
    sep = "  "
    line_hdr = sep.join(h.ljust(widths[i]) for i, h in enumerate(headers))
    line_div = sep.join("-" * widths[i] for i in range(len(headers)))
    out = [line_hdr, line_div]
    for row in str_rows:
        out.append(sep.join(row[i].ljust(widths[i]) for i in range(len(headers))))
    if not rows:
        out.append("(0 rows)")
    return "\n".join(out)


def split_statements(sql_text: str) -> list[str]:
    stmts = []
    buf = []
    for line in sql_text.splitlines(keepends=True):
        buf.append(line)
        chunk = "".join(buf)
        if sqlite3.complete_statement(chunk):
            cleaned = chunk.strip()
            if cleaned:
                stmts.append(cleaned)
            buf = []
    leftover = "".join(buf).strip()
    if leftover:
        stmts.append(leftover)
    return stmts


def run_sql_file(conn: sqlite3.Connection, sql_path: Path) -> str:
    text = sql_path.read_text(encoding="utf-8")
    outputs = []
    cur = conn.cursor()
    for stmt in split_statements(text):
        # Skip pure comment blocks
        non_comment = [
            ln for ln in stmt.splitlines()
            if ln.strip() and not ln.strip().startswith("--")
        ]
        if not non_comment:
            continue
        first_comment = next(
            (ln.strip() for ln in stmt.splitlines() if ln.strip().startswith("--")),
            None,
        )
        cur.execute(stmt)
        if cur.description is not None:
            headers = [col[0] for col in cur.description]
            rows = cur.fetchall()
            if first_comment:
                outputs.append(first_comment)
            outputs.append(format_table(headers, rows))
            outputs.append("")
    return "\n".join(outputs).rstrip() + "\n"


def main() -> int:
    if len(sys.argv) < 3:
        print("Usage: python run_sql.py <db_path> <sql_file> [output_file]")
        return 1
    db_path = sys.argv[1]
    sql_path = Path(sys.argv[2])
    out_path = Path(sys.argv[3]) if len(sys.argv) > 3 else None

    conn = sqlite3.connect(db_path, isolation_level=None)
    try:
        result = run_sql_file(conn, sql_path)
    finally:
        conn.close()

    if out_path is not None:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(result, encoding="utf-8")
    else:
        print(result)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
