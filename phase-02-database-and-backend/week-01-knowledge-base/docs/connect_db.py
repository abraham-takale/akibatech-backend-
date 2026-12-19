"""
connect_db.py
Connects to PostgreSQL using settings from .env, runs the analytical
queries in database/queries.sql, and prints the results.

Usage (from the project folder, venv activated):
    python scripts/connect_db.py
"""

import os
import sys
from pathlib import Path

import psycopg2
from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent
QUERIES_FILE = BASE_DIR / "database" / "queries.sql"

# Load .env from the project folder (falls back to the current folder)
load_dotenv(BASE_DIR / ".env")
load_dotenv()


def get_connection():
    """Create a PostgreSQL connection using values from .env."""
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        connect_timeout=5,
    )


def load_queries(path):
    """Read queries.sql and split it into individual statements."""
    text = path.read_text(encoding="utf-8")
    statements = []
    for raw in text.split(";"):
        # drop comment-only chunks
        lines = [l for l in raw.splitlines() if l.strip() and not l.strip().startswith("--")]
        if lines:
            statements.append(raw.strip())
    return statements


def print_table(columns, rows):
    """Print rows as a simple aligned table."""
    widths = [len(c) for c in columns]
    for row in rows:
        for i, value in enumerate(row):
            widths[i] = max(widths[i], len(str(value)))

    line = " | ".join(c.ljust(widths[i]) for i, c in enumerate(columns))
    print(line)
    print("-" * len(line))
    for row in rows:
        print(" | ".join(str(v).ljust(widths[i]) for i, v in enumerate(row)))
    print(f"({len(rows)} rows)\n")


def main():
    conn = None
    try:
        conn = get_connection()
        print("Connected to PostgreSQL successfully.\n")

        queries = load_queries(QUERIES_FILE)
        with conn.cursor() as cur:
            for number, query in enumerate(queries, start=1):
                print(f"=== Query {number} ===")
                print(query, "\n")
                cur.execute(query)
                if cur.description:  # statement returned rows
                    columns = [d[0] for d in cur.description]
                    print_table(columns, cur.fetchall())
                else:
                    print("Statement executed.\n")

    except psycopg2.OperationalError as e:
        print(f"Could not connect to the database: {e}")
        sys.exit(1)
    except psycopg2.Error as e:
        print(f"Database error: {e}")
        sys.exit(1)
    except FileNotFoundError:
        print(f"queries.sql not found at: {QUERIES_FILE}")
        sys.exit(1)
    finally:
        if conn is not None:
            conn.close()
            print("Database connection closed.")


if __name__ == "__main__":
    main()