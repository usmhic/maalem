"""URLs of uploaded files."""

from io import BytesIO

from django.conf import settings
from django.core.files.base import ContentFile
from django.db.models.fields.files import FieldFile
from PIL import Image, ImageOps, UnidentifiedImageError

from .errors import ApiError

ALLOWED_FORMATS = {"JPEG": "jpg", "PNG": "png", "WEBP": "webp"}
MAX_DIMENSION = 1600


def absolute_media_url(file: FieldFile | None) -> str | None:
    """Absolute URL of an uploaded file, whether it is stored on disk or in a bucket, or None."""
    if not file:
        return None
    url: str = file.url
    return url if url.startswith(("http://", "https://")) else f"{settings.PUBLIC_API_URL}{url}"


def sanitize_image(upload) -> ContentFile:
    """Validate an uploaded picture and re-encode it.

    Re-encoding removes metadata (notably GPS coordinates in EXIF data, which would
    reveal where a customer's home is) and caps the resolution.
    """
    if upload.size > settings.MAX_IMAGE_UPLOAD_BYTES:
        raise ApiError("image_too_large", "Images must be smaller than 5 MB.")
    try:
        with Image.open(upload) as probe:
            probe.verify()
        upload.seek(0)
        image: Image.Image = Image.open(upload)
        image_format = image.format or ""
        if image_format not in ALLOWED_FORMATS:
            raise ApiError("unsupported_image", "Use a JPEG, PNG or WebP image.")
        image = ImageOps.exif_transpose(image)
        image.thumbnail((MAX_DIMENSION, MAX_DIMENSION))
        if image_format == "JPEG" and image.mode not in ("RGB", "L"):
            image = image.convert("RGB")
        buffer = BytesIO()
        image.save(buffer, format=image_format, quality=85)
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as exc:
        raise ApiError("invalid_image", "This file is not a valid image.") from exc
    return ContentFile(buffer.getvalue(), name=f"upload.{ALLOWED_FORMATS[image_format]}")
