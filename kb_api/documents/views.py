from django.shortcuts import render

from .models import Document

LIMIT = 100


def document_list_unoptimized(request):
    """N+1 version: every author, category and tag access hits the database again."""
    documents = Document.objects.all()[:LIMIT]  # 1 query for documents
    return render(
        request,
        "documents/document_list.html",
        {"documents": documents, "mode": "Without optimization"},
    )


def document_list_optimized(request):
    """Optimized: select_related joins FKs, prefetch_related batches M2M."""
    documents = (
        Document.objects.select_related("author", "category")  # JOINs, 1 query
        .prefetch_related("tags")  # +1 query for all tags
        [:LIMIT]
    )
    return render(
        request,
        "documents/document_list.html",
        {"documents": documents, "mode": "With optimization"},
    )
