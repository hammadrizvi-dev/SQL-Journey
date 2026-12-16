"""Run all Chapters (01-04) and Practice Modules (01-05) against isolated SQLite databases."""

import sqlite3
import tempfile
import time
from pathlib import Path

from run_sql import run_sql_file

ROOT = Path(__file__).resolve().parent.parent

SUITES = [
    (
        "Chapter 01: Foundations & CRUD",
        [
            "chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql",
            "chapters/chapter-01-sql-foundations-and-crud/02_dml_and_dql_basics.sql",
            "chapters/chapter-01-sql-foundations-and-crud/03_filtering_and_sorting.sql",
        ],
    ),
    (
        "Chapter 02: Constraints, Grouping & Functions",
        [
            "chapters/chapter-02-constraints-aggregates-and-functions/01_constraints_and_keys.sql",
            "chapters/chapter-02-constraints-aggregates-and-functions/02_aggregates_groupby_having.sql",
            "chapters/chapter-02-constraints-aggregates-and-functions/03_string_numeric_and_dates.sql",
            "chapters/chapter-02-constraints-aggregates-and-functions/04_case_pivot_and_nulls.sql",
        ],
    ),
    (
        "Chapter 03: Joins, Sets, Subqueries & CTEs",
        [
            "chapters/chapter-03-joins-sets-subqueries-and-ctes/01_schema_and_seed.sql",
            "chapters/chapter-03-joins-sets-subqueries-and-ctes/02_joins_and_traps.sql",
            "chapters/chapter-03-joins-sets-subqueries-and-ctes/03_set_operations_subqueries_ctes.sql",
        ],
    ),
    (
        "Chapter 04: Windows, Indexes, ACID & Tuning",
        [
            "chapters/chapter-04-windows-indexes-transactions-and-tuning/01_window_functions_and_frames.sql",
            "chapters/chapter-04-windows-indexes-transactions-and-tuning/02_views_indexes_triggers_transactions.sql",
            "chapters/chapter-04-windows-indexes-transactions-and-tuning/03_normalization_explain_and_patterns.sql",
        ],
    ),
    (
        "Modules 01-04 Core (HR & Interview SQL)",
        [
            "01-basics-and-joins/sqlite/01_schema_and_seed.sql",
            "01-basics-and-joins/sqlite/03_solutions.sql",
            "02-ctes-and-subqueries/sqlite/02_solutions.sql",
            "03-window-functions/sqlite/02_solutions.sql",
            "04-interview-sql-50/sqlite/02_solutions.sql",
            "04-interview-sql-50/batch3-capstone/02_solutions.sql",
        ],
    ),
    (
        "Modules 02-04 SaaS Analytics",
        [
            "02-ctes-and-subqueries/business-analytics/sqlite/01_schema_and_seed.sql",
            "02-ctes-and-subqueries/business-analytics/sqlite/03_solutions.sql",
            "03-window-functions/part2-timeseries/02_solutions.sql",
            "04-interview-sql-50/batch2-analytics/02_solutions.sql",
        ],
    ),
    (
        "Module 05: E-Commerce Case Study",
        [
            "05-ecommerce-case-study/01_schema_and_seed.sql",
            "05-ecommerce-case-study/03_solutions.sql",
        ],
    ),
]


def main() -> int:
    start = time.perf_counter()
    total_files = 0
    with tempfile.TemporaryDirectory() as tmp:
        for idx, (label, rel_paths) in enumerate(SUITES, start=1):
            db_path = Path(tmp) / f"suite_{idx}.db"
            conn = sqlite3.connect(db_path, isolation_level=None)
            try:
                for rel in rel_paths:
                    run_sql_file(conn, ROOT / rel)
                    total_files += 1
            finally:
                conn.close()
            print(f"[PASS] {label} ({len(rel_paths)} files)")

    elapsed = time.perf_counter() - start
    print(f"\nVerified {len(SUITES)} suites ({total_files} SQL files) in {elapsed:.2f}s with zero errors.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
