-- ============================================================
-- Knowledge Base / Support Docs API - Schema (PostgreSQL)
-- Run on a fresh database:  psql -d knowledge_base -f database/schema.sql
-- ============================================================

DROP TABLE IF EXISTS document_tags CASCADE;
DROP TABLE IF EXISTS documents     CASCADE;
DROP TABLE IF EXISTS tags          CASCADE;
DROP TABLE IF EXISTS categories    CASCADE;
DROP TABLE IF EXISTS users         CASCADE;
DROP FUNCTION IF EXISTS set_updated_at() CASCADE;

-- ------------------------------------------------------------
-- users: people who write documents
-- ------------------------------------------------------------
CREATE TABLE users (
    id         SERIAL       PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    email      VARCHAR(255) NOT NULL UNIQUE,
    full_name  VARCHAR(100) NOT NULL,
    role       VARCHAR(20)  NOT NULL DEFAULT 'author',
    is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_check  CHECK (role IN ('admin', 'editor', 'author')),
    CONSTRAINT users_email_check CHECK (email LIKE '%_@_%._%')
);

-- ------------------------------------------------------------
-- categories: one category per document (1 category -> many documents)
-- ------------------------------------------------------------
CREATE TABLE categories (
    id          SERIAL       PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT categories_name_not_blank CHECK (length(trim(name)) > 0)
);

-- ------------------------------------------------------------
-- tags: free-form labels
-- ------------------------------------------------------------
CREATE TABLE tags (
    id         SERIAL      PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT tags_name_not_blank CHECK (length(trim(name)) > 0)
);

-- ------------------------------------------------------------
-- documents: the knowledge base articles
-- author_id   -> users.id       (1 user     -> many documents)
-- category_id -> categories.id  (1 category -> many documents)
-- deleted_at: soft delete (NULL = active)
-- ------------------------------------------------------------
CREATE TABLE documents (
    id          SERIAL       PRIMARY KEY,
    title       VARCHAR(200) NOT NULL,
    content     TEXT         NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'draft',
    view_count  INTEGER      NOT NULL DEFAULT 0,
    author_id   INTEGER      NOT NULL,
    category_id INTEGER      NOT NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at  TIMESTAMP,
    CONSTRAINT documents_author_fk
        FOREIGN KEY (author_id)   REFERENCES users(id)      ON DELETE RESTRICT,
    CONSTRAINT documents_category_fk
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
    CONSTRAINT documents_status_check     CHECK (status IN ('draft', 'published', 'archived')),
    CONSTRAINT documents_view_count_check CHECK (view_count >= 0),
    CONSTRAINT documents_title_not_blank  CHECK (length(trim(title)) > 0),
    CONSTRAINT documents_unique_title_per_author UNIQUE (author_id, title)
);

-- ------------------------------------------------------------
-- document_tags: junction table (documents <-> tags, many-to-many)
-- Composite PK prevents tagging the same document with the same tag twice.
-- ------------------------------------------------------------
CREATE TABLE document_tags (
    document_id INTEGER   NOT NULL,
    tag_id      INTEGER   NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (document_id, tag_id),
    CONSTRAINT document_tags_document_fk
        FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE,
    CONSTRAINT document_tags_tag_fk
        FOREIGN KEY (tag_id)      REFERENCES tags(id)      ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- Stretch task 2: trigger that keeps updated_at current
-- ------------------------------------------------------------
CREATE FUNCTION set_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER categories_set_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER documents_set_updated_at
    BEFORE UPDATE ON documents
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
