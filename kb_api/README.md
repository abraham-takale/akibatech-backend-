# Knowledge Base API (kb_api)

Week 2 project: Django + PostgreSQL knowledge base with models, admin, seeding, ORM practice and query optimization.

## Requirements

- Python 3.10+
- PostgreSQL 14+

## Setup

```bash
git clone <your-repo-url>
cd kb_api
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### PostgreSQL

```sql
CREATE USER kb_user WITH PASSWORD 'choose-a-password';
CREATE DATABASE kb_db OWNER kb_user;
```

### Environment variables

```bash
cp .env.example .env
```

Edit `.env` with your own values (`DJANGO_SECRET_KEY`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, ...).
`.env` is in `.gitignore` and must never be committed.

### Migrate, create admin user, seed data

```bash
python manage.py migrate
python manage.py createsuperuser
python manage.py seed_data          # 5 categories, 10 tags, 6 authors, 1000 documents
python manage.py runserver
```

## Project layout

```
config/                  project settings and root urls
documents/               app: models, admin, views, urls, migrations
documents/management/commands/seed_data.py   data seeding
orm_practice.py          Task 6 ORM queries      (python orm_practice.py)
measure_queries.py       Task 7 query counts     (python measure_queries.py)
QUERY_REPORT.md          Task 7 comparison report
templates/               HTML templates
```

## URLs

- `/admin/` - Django admin (Category, Tag, Document)
- `/documents/unoptimized/` - N+1 version (285 queries)
- `/documents/optimized/` - `select_related` + `prefetch_related` (2 queries)

## Migration commands

```bash
python manage.py makemigrations
python manage.py sqlmigrate documents 0001
python manage.py migrate
python manage.py showmigrations
```

## Debug Toolbar screenshots

Debug Toolbar is installed and enabled when `DJANGO_DEBUG=True`. With the server running:

1. Open `/documents/unoptimized/`, expand the **SQL** panel, screenshot the query count, the
   "similar/duplicate queries" warnings and the timings.
2. Open `/documents/optimized/` and screenshot the same panel.
3. Save the images in `screenshots/` (e.g. `unoptimized_sql.png`, `optimized_sql.png`) and commit them.

## Results

See [QUERY_REPORT.md](QUERY_REPORT.md): 285 queries without optimization vs 2 with it.
