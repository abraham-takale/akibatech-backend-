-- ============================================================
-- Knowledge Base / Support Docs API - Indexes
-- Run after schema.sql:  psql -d knowledge_base -f database/indexes.sql
--
-- PostgreSQL automatically indexes PRIMARY KEY and UNIQUE columns,
-- but NOT foreign key columns. These indexes cover the foreign keys
-- that our queries filter and join on.
-- ============================================================

-- Analysed in the README with EXPLAIN (before/after):
--   SELECT * FROM documents WHERE category_id = 3;
-- Also speeds up the documents -> categories join in queries.sql Q2.
CREATE INDEX IF NOT EXISTS idx_documents_category_id
    ON documents (category_id);

-- Speeds up "documents by author" (queries.sql Q1, Q4, Q5) and lets
-- PostgreSQL check the author_id foreign key quickly on user deletes.
CREATE INDEX IF NOT EXISTS idx_documents_author_id
    ON documents (author_id);

-- The primary key (document_id, tag_id) already serves lookups by document.
-- This index serves the reverse direction: "which documents have tag X?"
-- (queries.sql Q3).
CREATE INDEX IF NOT EXISTS idx_document_tags_tag_id
    ON document_tags (tag_id);

-- To reproduce the EXPLAIN comparison:
--   EXPLAIN ANALYZE SELECT * FROM documents WHERE category_id = 3;
--   (run it before and after this file; see README for how to load more rows)
