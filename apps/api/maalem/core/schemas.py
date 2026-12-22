"""Schemas shared by several API routers."""

from typing import Any

from ninja import Schema


class ErrorOut(Schema):
    """Error body of every failed request."""

    code: str
    detail: str
    errors: list[dict[str, Any]] = []


class OkOut(Schema):
    """Body of a request that returns nothing else."""

    ok: bool = True


class CityOut(Schema):
    """A city the platform serves."""

    slug: str
    name: str
    country: str
    timezone: str


class DistrictOut(Schema):
    """A district of a city."""

    slug: str
    name: str


class CategoryOut(Schema):
    """A service category, in the request's language."""

    slug: str
    name: str
    description: str
    icon: str


class ReasonIn(Schema):
    """Optional reason for declining or cancelling."""

    reason: str = ""


class NoteIn(Schema):
    """Optional note attached to an action."""

    note: str = ""
