"""
Task 7 - Count the SQL queries each view runs.

Run from the project root:
    python measure_queries.py
"""
import os

import django

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
django.setup()

from django.db import connection  # noqa: E402
from django.test import Client  # noqa: E402
from django.test.utils import CaptureQueriesContext  # noqa: E402

VIEWS = [
    ("Without optimization", "/documents/unoptimized/"),
    ("With optimization", "/documents/optimized/"),
]

if __name__ == "__main__":
    client = Client()
    print(f"{'Implementation':<22}{'Query Count':>12}")
    for label, url in VIEWS:
        with CaptureQueriesContext(connection) as ctx:
            response = client.get(url, HTTP_HOST="localhost")
        assert response.status_code == 200, response.status_code
        print(f"{label:<22}{len(ctx):>12}")
