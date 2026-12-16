from django.conf import settings
from django.contrib import admin
from django.db import connection
from django.http import HttpRequest, JsonResponse
from django.urls import include, path

from .api import api

admin.site.site_header = "Maalem · Administration"
admin.site.site_title = "Maalem"


def health(request: HttpRequest) -> JsonResponse:
    """Liveness and readiness probe: also checks the database connection."""
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
        database = "ok"
    except Exception:
        database = "error"
    status = 200 if database == "ok" else 503
    return JsonResponse(
        {"status": "ok" if status == 200 else "degraded", "database": database}, status=status
    )


urlpatterns = [
    path("health/", health, name="health"),
    path("api/v1/", api.urls),
    path("pay/", include("maalem.payments.urls")),
    path(settings.ADMIN_URL, admin.site.urls),
]

if settings.DEBUG and not settings.S3_BUCKET:
    from django.conf.urls.static import static

    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
