"""English and Spanish names of Tangier and its districts."""

from django.db import migrations

CITIES = {"tanger": ("Tangier", "Tánger")}

# Most district names are proper names and stay as they are; a few have a usual translation.
DISTRICTS = {
    "centre-ville": ("City centre", "Centro"),
    "medina": ("Medina", "Medina"),
    "kasbah": ("Kasbah", "Alcazaba"),
}


def fill(apps, schema_editor):
    City = apps.get_model("geo", "City")
    District = apps.get_model("geo", "District")
    for slug, (en, es) in CITIES.items():
        City.objects.filter(slug=slug, name_en="").update(name_en=en, name_es=es)
    for district in District.objects.filter(city__slug="tanger", name_en=""):
        en, es = DISTRICTS.get(district.slug, (district.name_fr, district.name_fr))
        district.name_en, district.name_es = en, es
        district.save(update_fields=["name_en", "name_es"])


class Migration(migrations.Migration):
    dependencies = [("geo", "0003_english_spanish_fields")]
    operations = [migrations.RunPython(fill, migrations.RunPython.noop)]
