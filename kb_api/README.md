# Knowledge Base API (kb_api)

Week 2 project: Django + PostgreSQL knowledge base with models, admin, seeding, ORM practice and query optimization.

## Requirements

- Python 3.10+
- PostgreSQL 14+

## Setup

```bash
git clone <https://github.com/abraham-takale/akibatech-backend-/tree/main/kb_api>
cd kb_api
python -m venv venv
source venv/bin/activate        # Windows (PowerShell): .\venv\Scripts\Activate.ps1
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

Edit `.env` with your own values (`DJANGO_SECRET_KEY`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_PORT`, ...).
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
measure_queries.py       Task 7
```
