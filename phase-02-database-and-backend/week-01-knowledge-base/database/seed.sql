-- ============================================================
-- Knowledge Base / Support Docs API - Sample data
-- Run after schema.sql:  psql -d knowledge_base -f database/seed.sql
-- 6 users, 7 categories, 12 tags, 24 documents, 60 document-tag links
-- ============================================================

BEGIN;

-- ------------------------------------------------------------
-- Users (ids 1-6)
-- ------------------------------------------------------------
INSERT INTO users (username, email, full_name, role, is_active) VALUES
    ('amina_k',  'amina.kebede@akibatech.dev',  'Amina Kebede',  'admin',  TRUE),
    ('daniel_t', 'daniel.tesfaye@akibatech.dev', 'Daniel Tesfaye', 'editor', TRUE),
    ('sara_m',   'sara.mekonnen@akibatech.dev',  'Sara Mekonnen',  'editor', TRUE),
    ('yonas_b',  'yonas.bekele@akibatech.dev',   'Yonas Bekele',   'author', TRUE),
    ('liya_g',   'liya.girma@akibatech.dev',     'Liya Girma',     'author', TRUE),
    ('henok_a',  'henok.alemu@akibatech.dev',    'Henok Alemu',    'author', FALSE);

-- ------------------------------------------------------------
-- Categories (ids 1-7)
-- ------------------------------------------------------------
INSERT INTO categories (name, description) VALUES
    ('Python Programming',      'Core Python language features, tooling and standard library.'),
    ('Django Development',      'Building web applications with the Django framework.'),
    ('PostgreSQL',              'Installing, using and tuning PostgreSQL databases.'),
    ('API Development',         'Designing, documenting and maintaining REST APIs.'),
    ('Software Engineering',    'General engineering practices, design and workflows.'),
    ('Security & Authentication','Passwords, tokens and securing applications.'),
    ('Testing',                 'Unit, integration and framework-specific testing guides.');

-- ------------------------------------------------------------
-- Tags (ids 1-12)
-- ------------------------------------------------------------
INSERT INTO tags (name) VALUES
    ('python'),          -- 1
    ('django'),          -- 2
    ('postgresql'),      -- 3
    ('sql'),             -- 4
    ('rest-api'),        -- 5
    ('authentication'),  -- 6
    ('testing'),         -- 7
    ('performance'),     -- 8
    ('best-practices'),  -- 9
    ('beginner'),        -- 10
    ('orm'),             -- 11
    ('deployment');      -- 12

-- ------------------------------------------------------------
-- Documents (ids 1-24)
-- columns: title, content, status, view_count, author_id, category_id
-- ------------------------------------------------------------
INSERT INTO documents (title, content, status, view_count, author_id, category_id) VALUES
 ('Python Virtual Environments Explained',
  'A virtual environment isolates project dependencies. Create one with python -m venv venv, activate it, and install packages with pip so projects never conflict.',
  'published', 1520, 1, 1),
 ('Python List Comprehensions',
  'List comprehensions build lists in a single readable expression, for example [x * x for x in range(10) if x % 2 == 0]. Prefer them over manual loops for simple transforms.',
  'published', 980, 1, 1),
 ('Handling Exceptions in Python',
  'Use try, except, else and finally to handle errors gracefully. Catch specific exceptions rather than a bare except, and always release resources in finally or a context manager.',
  'published', 860, 2, 1),
 ('Working with Files and JSON in Python',
  'Open files with a with statement so they close automatically. The json module provides load and dump for reading and writing structured data.',
  'published', 640, 3, 1),
 ('Getting Started with Django Projects',
  'Install Django, run django-admin startproject, create an app with manage.py startapp, register it in INSTALLED_APPS and start the development server with runserver.',
  'published', 1730, 1, 2),
 ('Django Models and Migrations',
  'Models describe your tables as Python classes. After changing a model run makemigrations to generate a migration file and migrate to apply it to the database.',
  'published', 1210, 2, 2),
 ('Django ORM Query Basics',
  'The ORM lets you query with filter, exclude, get and order_by. Use select_related and prefetch_related to avoid the N+1 query problem.',
  'published', 1105, 3, 2),
 ('Django Admin Customization',
  'Register models with ModelAdmin to control list_display, search_fields and list_filter. Custom actions let staff update many records at once.',
  'draft', 150, 4, 2),
 ('PostgreSQL Installation and psql Basics',
  'Install PostgreSQL, create a database with createdb and connect with psql. Useful meta-commands include \l to list databases, \dt to list tables and \d table to describe one.',
  'published', 1890, 1, 3),
 ('Understanding PostgreSQL Indexes',
  'An index lets PostgreSQL find rows without scanning the whole table. B-tree indexes suit equality and range filters. Indexes speed up reads but add cost to writes and storage.',
  'published', 1340, 2, 3),
 ('Reading EXPLAIN Output',
  'EXPLAIN shows the execution plan. A Seq Scan reads every row, while an Index Scan uses an index. Compare estimated cost and use EXPLAIN ANALYZE to see actual timings.',
  'published', 1075, 3, 3),
 ('PostgreSQL Constraints Guide',
  'Constraints keep data valid: PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE and CHECK. Enforcing rules in the database protects data even when application code has bugs.',
  'published', 790, 4, 3),
 ('Designing RESTful Endpoints',
  'Use nouns for resources, plural collection names and HTTP verbs for actions. GET /documents lists, POST /documents creates, and PUT or PATCH /documents/1 updates.',
  'published', 1425, 1, 4),
 ('API Pagination Strategies',
  'Large collections should be paginated. Offset pagination is simple, but cursor-based pagination stays fast and consistent on big or frequently changing tables.',
  'published', 710, 2, 4),
 ('API Versioning Best Practices',
  'Version your API from day one, for example /api/v1/. Avoid breaking changes inside a version and announce deprecations with a clear timeline.',
  'draft', 95, 5, 4),
 ('HTTP Status Codes Cheat Sheet',
  'Return 200 for success, 201 after creating a resource, 204 for empty responses, 400 for invalid input, 401 or 403 for auth problems, 404 when missing and 500 for server errors.',
  'published', 2210, 4, 4),
 ('Database Normalization to 3NF',
  'First normal form removes repeating groups, second removes partial dependencies and third removes transitive dependencies. Every non-key column should depend on the key, the whole key and nothing but the key.',
  'published', 1620, 3, 5),
 ('Writing Clean Code',
  'Choose meaningful names, keep functions small and focused, avoid duplication and write comments that explain why rather than what.',
  'published', 930, 5, 5),
 ('Git Branching Workflow',
  'Create a feature branch for each task, commit small and often, open a pull request and merge only after review. Keep main always deployable.',
  'archived', 410, 6, 5),
 ('Password Hashing Basics',
  'Never store plain-text passwords. Hash them with a slow, salted algorithm such as bcrypt or Argon2. Django does this for you through its password hashers.',
  'published', 1180, 2, 6),
 ('JWT Authentication for APIs',
  'A JSON Web Token carries signed claims. The client sends it in the Authorization header and the server verifies the signature. Use short expiry times and refresh tokens.',
  'published', 1560, 3, 6),
 ('Introduction to Unit Testing',
  'Unit tests check small pieces of code in isolation. Follow arrange, act, assert, keep tests independent and run them automatically on every commit.',
  'published', 870, 5, 7),
 ('Pytest Fixtures and Parametrization',
  'Fixtures provide reusable setup and teardown. Parametrize a test to run the same logic against many inputs without copying code.',
  'published', 540, 3, 7),
 ('Testing Django Applications',
  'Django ships with a test runner and a test client. Use TestCase for database tests and APIClient to exercise endpoints end to end.',
  'draft', 205, 4, 7);

-- ------------------------------------------------------------
-- Document-tag links
-- ------------------------------------------------------------
INSERT INTO document_tags (document_id, tag_id) VALUES
    (1, 1),  (1, 10),
    (2, 1),  (2, 10), (2, 9),
    (3, 1),  (3, 9),
    (4, 1),  (4, 10),
    (5, 2),  (5, 10), (5, 1),
    (6, 2),  (6, 11), (6, 4),
    (7, 2),  (7, 11), (7, 1),
    (8, 2),  (8, 1),
    (9, 3),  (9, 10), (9, 4),
    (10, 3), (10, 8), (10, 4),
    (11, 3), (11, 8), (11, 4),
    (12, 3), (12, 4), (12, 9),
    (13, 5), (13, 9),
    (14, 5), (14, 8),
    (15, 5), (15, 9), (15, 12),
    (16, 5), (16, 10),
    (17, 4), (17, 3), (17, 9),
    (18, 9), (18, 1),
    (19, 9), (19, 12),
    (20, 6), (20, 9),
    (21, 6), (21, 5),
    (22, 7), (22, 10), (22, 1),
    (23, 7), (23, 1), (23, 9),
    (24, 7), (24, 2);

COMMIT;
