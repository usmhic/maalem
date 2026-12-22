"""Write the OpenAPI schema used to generate the clients' typed API code.

CI regenerates it and fails if the committed file is out of date, so client and
server contracts cannot drift silently::

    python manage.py export_openapi ../../openapi/openapi.json
"""

import json
from pathlib import Path

from django.core.management.base import BaseCommand


class Command(BaseCommand):
    """Export the API's OpenAPI schema as JSON."""

    help = "Export the API's OpenAPI schema as JSON."

    def add_arguments(self, parser):
        parser.add_argument("output", nargs="?", help="File to write (default: stdout).")

    def handle(self, *args, output: str | None = None, **options):
        from config.api import api

        schema = api.get_openapi_schema(path_prefix="/api/v1/")
        text = json.dumps(schema, indent=2, ensure_ascii=False, sort_keys=True) + "\n"
        if output:
            Path(output).parent.mkdir(parents=True, exist_ok=True)
            Path(output).write_text(text, encoding="utf-8", newline="\n")
            self.stdout.write(f"Wrote {output}")
        else:
            self.stdout.write(text, ending="")
