-- ============================================================
-- Knowledge Base / Support Docs API - Analytical queries
-- Run:  psql -d knowledge_base -f database/queries.sql
-- All queries ignore soft-deleted documents (deleted_at IS NULL).
-- ============================================================

-- ------------------------------------------------------------
-- Q1. How many documents did each user create?
-- LEFT JOIN keeps users with zero documents in the result.
-- ------------------------------------------------------------
SELECT u.id,
       u.full_name,
       COUNT(d.id) AS document_count
FROM users u
LEFT JOIN documents d
       ON d.author_id = u.id
      AND d.deleted_at IS NULL
GROUP BY u.id, u.full_name
ORDER BY document_count DESC, u.full_name;

-- ------------------------------------------------------------
-- Q2. How many documents belong to each category, and how popular is it?
--     (document count, total views and average views per category)
-- ------------------------------------------------------------
SELECT c.name AS category,
       COUNT(d.id)                          AS document_count,
       COALESCE(SUM(d.view_count), 0)       AS total_views,
       ROUND(COALESCE(AVG(d.view_count), 0), 1) AS avg_views
FROM categories c
LEFT JOIN documents d
       ON d.category_id = c.id
      AND d.deleted_at IS NULL
GROUP BY c.id, c.name
ORDER BY document_count DESC, total_views DESC;

-- ------------------------------------------------------------
-- Q3. Which tags are used most frequently?
--     (document count per tag, also answers "documents per tag")
-- ------------------------------------------------------------
SELECT t.name AS tag,
       COUNT(d.id) AS documents_using_tag
FROM tags t
LEFT JOIN document_tags dt ON dt.tag_id = t.id
LEFT JOIN documents d
       ON d.id = dt.document_id
      AND d.deleted_at IS NULL
GROUP BY t.id, t.name
ORDER BY documents_using_tag DESC, t.name;

-- ------------------------------------------------------------
-- Q4. Which users have created MORE THAN THREE documents?
--     (GROUP BY ... HAVING)
-- ------------------------------------------------------------
SELECT u.full_name,
       u.role,
       COUNT(d.id)         AS document_count,
       SUM(d.view_count)   AS total_views
FROM users u
JOIN documents d ON d.author_id = u.id
WHERE d.deleted_at IS NULL
GROUP BY u.id, u.full_name, u.role
HAVING COUNT(d.id) > 3
ORDER BY document_count DESC, total_views DESC;

-- ------------------------------------------------------------
-- Q5. Which published documents are most viewed (with author, category, tags)?
--     Shows each document's author, category and number of tags.
--     (4-table JOIN with aggregate)
-- ------------------------------------------------------------
SELECT d.title,
       u.full_name  AS author,
       c.name       AS category,
       d.view_count,
       COUNT(dt.tag_id) AS tag_count
FROM documents d
JOIN users u        ON u.id = d.author_id
JOIN categories c   ON c.id = d.category_id
LEFT JOIN document_tags dt ON dt.document_id = d.id
WHERE d.status = 'published'
  AND d.deleted_at IS NULL
GROUP BY d.id, d.title, u.full_name, c.name, d.view_count
ORDER BY d.view_count DESC
LIMIT 10;
