from typing import Any

from ninja import Schema


class ErrorOut(Schema):
    code: str
    detail: str
    errors: list[dict[str, Any]] = []


class OkOut(Schema):
    ok: bool = True


class CityOut(Schema):
    slug: str
    name: str
    timezone: str


class DistrictOut(Schema):
    slug: str
    name: str


class CategoryOut(Schema):
    slug: str
    name: str
    description: str
    icon: str


class ReasonIn(Schema):
    reason: str = ""


class NoteIn(Schema):
    note: str = ""
