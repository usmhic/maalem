"""Pagination for endpoints whose items depend on the viewer.

Produces the same ``{"items": [...], "count": n}`` shape as Ninja's
``PageNumberPagination`` but serialises only the requested page.
"""

from collections.abc import Callable
from typing import Any

from django.db.models import QuerySet
from ninja import Field, Schema

PAGE_SIZE = 20


class PageIn(Schema):
    page: int = Field(1, ge=1)


class Page[T](Schema):
    items: list[T]
    count: int


def paginate_queryset(
    qs: QuerySet[Any], page: int, serialize: Callable[[Any], Any], page_size: int = PAGE_SIZE
) -> dict[str, Any]:
    offset = (page - 1) * page_size
    return {"items": [serialize(obj) for obj in qs[offset : offset + page_size]], "count": qs.count()}
