from django.urls import path

from . import views

app_name = "documents"

urlpatterns = [
    path("unoptimized/", views.document_list_unoptimized, name="list_unoptimized"),
    path("optimized/", views.document_list_optimized, name="list_optimized"),
]
