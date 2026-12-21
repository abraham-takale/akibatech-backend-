"""
Task 6 - Django ORM practice.

Run from the project root:
    python manage.py shell < orm_practice.py
or:
    python orm_practice.py
"""
import os

import django

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
django.setup()

from django.db.models import Avg, Count, F, Q  # noqa: E402

from documents.models import Category, Document  # noqa: E402


def basic_queries():
    # 1. All documents
    all_docs = Document.objects.all()

    # 2. Only published documents
    published = Document.objects.filter(is_published=True)

    # 3. Unpublished documents
    unpublished = Document.objects.filter(is_published=False)

    # 4. Titles containing "Django" (case-insensitive)
    django_docs = Document.objects.filter(title__icontains="Django")

    # 5. Latest 10 documents (Meta.ordering is -created_at)
    latest_10 = Document.objects.order_by("-created_at")[:10]

    # 6. More than 100 views
    popular = Document.objects.filter(views__gt=100)

    # 7. Documents in a specific category
    in_category = Document.objects.filter(category__name="Security")

    # 8. Zero views
    zero_views = Document.objects.filter(views=0)

    # 9. Count published documents
    published_count = Document.objects.filter(is_published=True).count()

    # 10. Categories with more than 5 documents
    big_categories = Category.objects.annotate(doc_count=Count("documents")).filter(doc_count__gt=5)

    return {
        "all": all_docs.count(),
        "published": published.count(),
        "unpublished": unpublished.count(),
        "title contains Django": django_docs.count(),
        "latest 10": [d.title for d in latest_10],
        "views > 100": popular.count(),
        "in category Security": in_category.count(),
        "zero views": zero_views.count(),
        "published count": published_count,
        "categories with > 5 docs": list(big_categories.values_list("name", "doc_count")),
    }


def advanced_queries():
    # Q objects: title OR body contains the term
    search = Document.objects.filter(Q(title__icontains="Django") | Q(body__icontains="Django"))

    # F object: increment views atomically in the database (no read-modify-write race)
    first = Document.objects.first()
    if first:
        Document.objects.filter(pk=first.pk).update(views=F("views") + 1)

    # aggregate(): one dictionary with totals over the whole table
    stats = Document.objects.aggregate(total_documents=Count("id"), average_views=Avg("views"))

    # annotate(): one extra attribute per category row
    per_category = Category.objects.annotate(document_count=Count("documents")).order_by("-document_count")

    return {
        "search (Q) matches": search.count(),
        "aggregate": stats,
        "per category": [(c.name, c.document_count) for c in per_category],
    }


if __name__ == "__main__":
    for title, results in (("BASIC", basic_queries()), ("ADVANCED", advanced_queries())):
        print(f"\n=== {title} ===")
        for key, value in results.items():
            print(f"{key}: {value}")
