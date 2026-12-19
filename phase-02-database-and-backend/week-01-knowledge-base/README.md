# Week 1: Knowledge Base / Support Docs API - Database Layer

A PostgreSQL database for a Knowledge Base / Support Docs API, built with raw SQL.
It stores users who write documents, the categories and tags that organise them,
and includes analytical queries, an index analysis, and a Python script that
connects to the database and runs the queries.

In later weeks this database will be connected to Django to build a REST API.

## Contents

- [Project structure](#project-structure)
- [Database design](#database-design)
- [Setup instructions](#setup-instructions)
- [Analytical queries](#analytical-queries)
- [Index analysis (EXPLAIN before and after)](#index-analysis)
- [Stretch tasks](#stretch-tasks)

## Project structure

```
week-1-knowledge-base/
├── database/
│   ├── schema.sql      # tables, constraints, updated_at trigger
│   ├── seed.sql        # sample data (6 users, 7 categories, 12 tags, 24 documents)
│   ├── queries.sql     # 5 analytical queries
│   └── indexes.sql     # indexes added after EXPLAIN analysis
├── scripts/
│   └── connect_db.py   # connects to PostgreSQL and runs queries.sql
├── docs/
│   └── erd.png         # entity relationship diagram
├── .env.example        # template for database settings
├── .gitignore
├── requirements.txt
└── README.md
```

## Database design

![ERD](docs/erd.png)

The same diagram as text (rendered automatically by GitHub):

```mermaid
erDiagram
    users ||--o{ documents : "writes"
    categories ||--o{ documents : "contains"
    documents ||--o{ document_tags : "has"
    tags ||--o{ document_tags : "labels"

    users {
        SERIAL id PK
        VARCHAR username UK
        VARCHAR email UK
        VARCHAR full_name
        VARCHAR role
        BOOLEAN is_active
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
    categories {
        SERIAL id PK
        VARCHAR name UK
        TEXT description
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
    tags {
        SERIAL id PK
        VARCHAR name UK
        TIMESTAMP created_at
    }
    documents {
        SERIAL id PK
        VARCHAR title
        TEXT content
        VARCHAR status
        INTEGER view_count
        INTEGER author_id FK
        INTEGER category_id FK
        TIMESTAMP created_at
        TIMESTAMP updated_at
        TIMESTAMP deleted_at
    }
    document_tags {
        INTEGER document_id PK, FK
        INTEGER tag_id PK, FK
        TIMESTAMP created_at
    }
```

To regenerate the image yourself: `pip install matplotlib` then `python scripts/make_erd.py`.

### Tables and relationships

| Table | Purpose | Key columns |
|-------|---------|-------------|
| `users` | People who write documents | `id` (PK), `username` (UNIQUE), `email` (UNIQUE), `role` (CHECK) |
| `categories` | Topic groups for documents | `id` (PK), `name` (UNIQUE) |
| `tags` | Free-form labels | `id` (PK), `name` (UNIQUE) |
| `documents` | The knowledge base articles | `id` (PK), `author_id` (FK), `category_id` (FK), `status` (CHECK), `view_count` (CHECK >= 0), `deleted_at` |
| `document_tags` | Junction table for documents and tags | composite PK (`document_id`, `tag_id`), both FKs |

| Relationship | Cardinality | Implemented by |
|--------------|-------------|----------------|
| User -> Documents | one-to-many | `documents.author_id` -> `users.id` |
| Category -> Documents | one-to-many | `documents.category_id` -> `categories.id` |
| Documents <-> Tags | many-to-many | `document_tags` junction table |

### Constraints used

- **PRIMARY KEY** on every table (composite on `document_tags`).
- **FOREIGN KEY** on `documents.author_id`, `documents.category_id`, `document_tags.document_id`, `document_tags.tag_id`.
- **NOT NULL** on all required fields (`username`, `email`, `title`, `content`, `author_id`, ...).
- **UNIQUE** on `users.username`, `users.email`, `categories.name`, `tags.name`, and `(author_id, title)` on documents.
- **CHECK**: `users.role` in (`admin`, `editor`, `author`); `documents.status` in (`draft`, `published`, `archived`); `view_count >= 0`; email format; names and titles not blank.

### Design decisions

- **Third Normal Form (3NF).** Every non-key column depends on the key, the whole key and nothing but the key. Author and category details live only in `users` and `categories`; documents store just the ids. Tags are stored once in `tags` and linked through `document_tags`, so no tag name is ever repeated.
- **Junction table for tags.** A document has many tags and a tag belongs to many documents, so a direct foreign key cannot express it. The composite primary key also stops the same tag being attached to a document twice.
- **One category per document.** Categories are a primary classification (a document lives in one place); tags handle the cross-cutting topics.
- **`ON DELETE RESTRICT`** for authors and categories: you cannot delete a user or category that still has documents. **`ON DELETE CASCADE`** on `document_tags`: removing a document or tag removes the link rows automatically.
- **Soft delete.** `documents.deleted_at` is `NULL` for active documents. All queries filter on `deleted_at IS NULL`.

## Setup instructions

### Prerequisites

- PostgreSQL 14 or newer (with `psql` available on your PATH)
- Python 3.10 or newer
- Git

### 1. Clone the repository and create a virtual environment

```bash
git clone <your-repository-url>
cd week-1-knowledge-base
python -m venv venv
```

Activate it:

```powershell
# Windows (PowerShell)
venv\Scripts\Activate.ps1

# macOS / Linux
source venv/bin/activate
```

Install the packages (`psycopg2-binary` for PostgreSQL, `python-dotenv` to read `.env`):

```bash
pip install -r requirements.txt
```

### 2. Configure the database connection

Copy the template and fill in your own values:

```bash
# Windows (PowerShell)
copy .env.example .env

# macOS / Linux
cp .env.example .env
```

`.env`:

```
DB_HOST=localhost
DB_PORT=5432
DB_NAME=knowledge_base
DB_USER=postgres
DB_PASSWORD=your_password_here
```

`.env` is listed in `.gitignore` and must never be committed.

### 3. Create the database

```bash
psql -U postgres -c "CREATE DATABASE knowledge_base;"
```

### 4. Run schema.sql

```bash
psql -U postgres -d knowledge_base -f database/schema.sql
```

This creates all five tables, constraints and the `updated_at` trigger. It starts with `DROP TABLE IF EXISTS`, so it is safe to re-run on a fresh or existing database.

### 5. Run seed.sql

```bash
psql -U postgres -d knowledge_base -f database/seed.sql
```

Loads 6 users, 7 categories, 12 tags, 24 documents and 60 document-tag links.

### 6. Add the indexes

```bash
psql -U postgres -d knowledge_base -f database/indexes.sql
```

### 7. Run the analytical queries

With psql:

```bash
psql -U postgres -d knowledge_base -f database/queries.sql
```

Or through Python (reads `.env`, runs every query in `queries.sql`, prints the results, then closes the connection):

```bash
python scripts/connect_db.py
```

If the connection fails (wrong password, server not running), the script prints a readable error and exits instead of crashing with a traceback.

## Analytical queries

All queries are in `database/queries.sql` and ignore soft-deleted documents.

| # | Question | Techniques |
|---|----------|------------|
| Q1 | How many documents did each user create? | LEFT JOIN, COUNT, GROUP BY |
| Q2 | How many documents are in each category, and how popular is each? | LEFT JOIN, COUNT, SUM, AVG, GROUP BY |
| Q3 | Which tags are used most frequently (documents per tag)? | two LEFT JOINs, COUNT, GROUP BY |
| Q4 | Which users created more than three documents? | JOIN, COUNT, SUM, **GROUP BY ... HAVING** |
| Q5 | Which published documents are most viewed, with author, category and tag count? | 4-table JOIN, COUNT, GROUP BY, LIMIT |

Sample results from the seed data:

- Q1: Sara Mekonnen has the most documents (6); Henok Alemu has 1.
- Q3: `best-practices` and `python` are the most used tags (10 documents each).
- Q4: four users have more than three documents (Sara 6, Amina 5, Daniel 5, Yonas 4).

## Index analysis

### Query analysed

```sql
SELECT * FROM documents WHERE category_id = 3;
```

This is the lookup behind "show all documents in a category", and the same filter and join column used by Q2.

### Why `documents(category_id)`

PostgreSQL creates indexes automatically for primary keys and UNIQUE constraints, but **not for foreign key columns**. Without an index on `category_id`, any query that filters or joins on it has to read every row of `documents` (a sequential scan). A B-tree index on this column lets PostgreSQL jump straight to the matching rows.

The cost is slightly slower writes and some extra storage, which is a good trade for a column that is filtered on constantly in a read-heavy knowledge base.

### Before the index (seed data, 24 documents)

```
EXPLAIN SELECT * FROM documents WHERE category_id = 3;

 Seq Scan on documents  (cost=0.00..11.75 rows=1 width=548)
   Filter: (category_id = 3)
```

### After the index (seed data, 24 documents)

```
 Seq Scan on documents  (cost=0.00..1.30 rows=4 width=239)
   Filter: (category_id = 3)
```

**The plan did not change on the seed data.** This is expected: with only 24 rows the whole table fits in a single 8 kB page, so reading it sequentially is cheaper than going through an index. PostgreSQL's planner is choosing correctly. (The cost dropped from 11.75 to 1.30 only because `ANALYZE` replaced default row estimates with real statistics, not because the index was used.)

An index only pays off when the table is large enough, so I tested the same query on a scratch database with the schema and seed data plus 200,000 generated documents (`ANALYZE` run before each measurement):

### Before the index (about 200,000 documents)

```
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM documents WHERE category_id = 3;

 Seq Scan on documents  (cost=0.00..6044.30 rows=28817 width=111)
                        (actual time=0.011..15.379 rows=28576 loops=1)
   Filter: (category_id = 3)
   Rows Removed by Filter: 171448
   Buffers: shared hit=3544
 Execution Time: 16.298 ms
```

### After CREATE INDEX idx_documents_category_id (about 200,000 documents)

```
 Bitmap Heap Scan on documents  (cost=319.13..4216.09 rows=28237 width=112)
                                (actual time=0.987..7.562 rows=28576 loops=1)
   Recheck Cond: (category_id = 3)
   Heap Blocks: exact=3544
   ->  Bitmap Index Scan on idx_documents_category_id
         (cost=0.00..312.07 rows=28237 width=0)
         (actual time=0.660..0.661 rows=28576 loops=1)
         Index Cond: (category_id = 3)
 Execution Time: 8.459 ms
```

### What changed

| | Before | After |
|---|--------|-------|
| Scan type | Seq Scan (reads all rows, discards 171,448) | Bitmap Index Scan + Bitmap Heap Scan |
| Estimated cost | 6044.30 | 4216.09 |
| Execution time | 16.3 ms | 8.5 ms |

### Did the index help?

Yes, on a realistic data size: PostgreSQL stopped scanning and discarding 171,448 rows and instead used the index to find the matching ones, roughly halving the execution time. It chose a *bitmap* scan rather than a plain index scan because category 3 matches about 14% of the table; a highly selective filter (a few rows) would benefit even more. On the 24-row seed data the index changes nothing, and that is fine.

### Other indexes in `indexes.sql`

- `idx_documents_author_id`: used by Q1, Q4 and Q5 (join documents to users).
- `idx_document_tags_tag_id`: the primary key `(document_id, tag_id)` only helps lookups by document first; this index serves the reverse "which documents have tag X" lookup used by Q3.

### Reproduce the comparison

```sql
-- 1. Before: remove the index and look at the plan
DROP INDEX IF EXISTS idx_documents_category_id;
EXPLAIN ANALYZE SELECT * FROM documents WHERE category_id = 3;

-- 2. (optional) add volume so the planner has a reason to use an index
INSERT INTO documents (title, content, status, view_count, author_id, category_id)
SELECT 'Generated article ' || g, 'Filler content ' || g, 'published',
       (random() * 2000)::int, 1 + (g % 6), 1 + (g % 7)
FROM generate_series(1, 200000) g;
ANALYZE documents;

-- 3. After: create the index and compare
CREATE INDEX idx_documents_category_id ON documents (category_id);
ANALYZE documents;
EXPLAIN ANALYZE SELECT * FROM documents WHERE category_id = 3;
```

Re-run `schema.sql` and `seed.sql` afterwards to get back to the clean sample data.

## Stretch tasks

Both stretch tasks are implemented.

**Soft delete.** `documents.deleted_at` marks a document as deleted without removing it:

```sql
UPDATE documents SET deleted_at = CURRENT_TIMESTAMP WHERE id = 1;
```

The analytical queries filter with `deleted_at IS NULL`.

**Automatic `updated_at`.** A `BEFORE UPDATE` trigger (`set_updated_at()` in `schema.sql`) sets `updated_at = CURRENT_TIMESTAMP` on every update to `users`, `categories` and `documents`. Try it:

```sql
UPDATE documents SET status = 'archived' WHERE id = 8;
SELECT id, created_at, updated_at FROM documents WHERE id = 8;
```
