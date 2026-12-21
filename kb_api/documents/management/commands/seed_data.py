import random

from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from django.db import transaction

from documents.models import Category, Document, Tag

CATEGORIES = [
    ("Getting Started", "Introductory guides and onboarding."),
    ("Troubleshooting", "Fixes for common problems."),
    ("API Reference", "Endpoints, parameters and examples."),
    ("Security", "Authentication, permissions and best practices."),
    ("Deployment", "Hosting, CI/CD and operations."),
]

TAGS = [
    "django", "python", "postgresql", "orm", "admin",
    "migrations", "performance", "rest", "testing", "deployment",
]

TOPICS = [
    "Django", "PostgreSQL", "ORM", "Migrations", "Admin", "Authentication",
    "Caching", "Deployment", "Testing", "Debugging", "Templates", "Forms",
]
ACTIONS = ["Guide to", "Introduction to", "Troubleshooting", "Best practices for", "Understanding", "Optimizing"]

USERNAMES = ["alice", "bob", "carol", "dave", "erin", "frank"]


class Command(BaseCommand):
    help = "Seed the database with categories, tags, authors and documents."

    def add_arguments(self, parser):
        parser.add_argument("--documents", type=int, default=1000)

    @transaction.atomic
    def handle(self, *args, **options):
        random.seed(42)
        total = options["documents"]
        User = get_user_model()

        categories = [
            Category.objects.get_or_create(name=n, defaults={"description": d})[0]
            for n, d in CATEGORIES
        ]
        tags = [Tag.objects.get_or_create(name=n)[0] for n in TAGS]

        authors = []
        for name in USERNAMES:
            user, created = User.objects.get_or_create(
                username=name, defaults={"email": f"{name}@example.com"}
            )
            if created:
                user.set_unusable_password()
                user.save()
            authors.append(user)

        start = Document.objects.count()
        docs = []
        for i in range(start, start + total):
            title = f"{random.choice(ACTIONS)} {random.choice(TOPICS)} #{i + 1}"
            docs.append(
                Document(
                    title=title,
                    slug=f"doc-{i + 1}",
                    body=(
                        f"This article covers {title.lower()}. "
                        "It explains the key concepts, shows examples and lists common pitfalls."
                    ),
                    author=random.choice(authors),
                    category=random.choice(categories + [None]),  # some uncategorized
                    is_published=random.random() < 0.7,
                    views=random.choice([0, 0, random.randint(1, 100), random.randint(101, 5000)]),
                )
            )
        Document.objects.bulk_create(docs)

        # bulk_create does not populate M2M; assign tags through the through table
        Through = Document.tags.through
        new_ids = list(
            Document.objects.order_by("-id").values_list("id", flat=True)[:total]
        )
        rows = [
            Through(document_id=doc_id, tag_id=tag.id)
            for doc_id in new_ids
            for tag in random.sample(tags, random.randint(1, 4))
        ]
        Through.objects.bulk_create(rows)

        self.stdout.write(self.style.SUCCESS(
            f"Seeded {len(categories)} categories, {len(tags)} tags, "
            f"{len(authors)} authors, {total} documents."
        ))
