# Query Optimization Report (Task 7)

Both views list the first 100 documents and, for each one, show the author, the category and all tags
(`documents/views.py`, `templates/documents/document_list.html`). Counts were measured with
`python measure_queries.py` (uses `CaptureQueriesContext`) on the seeded database of 1,000 documents.

| Implementation       | Query Count |
|----------------------|-------------|
| Without optimization | 285         |
| With optimization    | 2           |

## Why the number changed

**Without optimization (N+1 problem):** `Document.objects.all()[:100]` is 1 query. Django loads related
objects lazily, so each time the template touches a relation it runs another query for that row:

- `doc.author.username` -> 1 query per document (100)
- `doc.category.name` -> 1 query per document that has a category (84 here; uncategorized ones need none)
- `doc.tags.all` -> 1 query per document (100)

Total: 1 + 100 + 84 + 100 = **285**. The count grows with the number of rows (N), hence "N+1".

**With optimization:**

- `select_related("author", "category")` adds SQL `JOIN`s so the documents, authors and categories
  come back in the **same single query**. It works for ForeignKey / OneToOne (one related row per document).
- `prefetch_related("tags")` runs **one extra query** that fetches all tags for those 100 documents
  (`WHERE document_id IN (...)`) and attaches them in Python. It is needed for ManyToMany and reverse
  ForeignKey, where a JOIN would duplicate rows.

Total: 1 + 1 = **2**, regardless of how many documents are shown.

## Debug Toolbar screenshots

Add your screenshots to `screenshots/` (see README, "Debug Toolbar screenshots").
