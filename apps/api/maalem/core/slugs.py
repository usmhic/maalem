"""Slugs of the things staff add: cities, districts and categories."""

from django.db import models
from django.db.models import QuerySet
from django.utils.text import slugify

from .errors import ApiError


def slug_for[M: models.Model](name: str, existing: QuerySet[M]) -> str:
    """URL slug of a name. Raises ``already_exists`` (409) when one of ``existing`` has it."""
    slug = slugify(name)[:50].strip("-")
    if not slug:
        raise ApiError("invalid_name", "The French name needs letters or digits.")
    if existing.filter(slug=slug).exists():
        raise ApiError("already_exists", "This name is already used.", status=409)
    return slug
