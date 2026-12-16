"""Launch data: Tangier and its main districts. Other cities are added the same way."""

from django.db import migrations

DISTRICTS = [
    ("centre-ville", "Centre-ville", "وسط المدينة"),
    ("medina", "Médina", "المدينة القديمة"),
    ("kasbah", "Kasbah", "القصبة"),
    ("marshan", "Marshan", "مرشان"),
    ("malabata", "Malabata", "مالاباطا"),
    ("iberia", "Iberia", "إيبيريا"),
    ("california", "California", "كاليفورنيا"),
    ("val-fleuri", "Val Fleuri", "فال فلوري"),
    ("boukhalef", "Boukhalef", "بوخالف"),
    ("mesnana", "Mesnana", "مسنانة"),
    ("beni-makada", "Beni Makada", "بني مكادة"),
    ("charf", "Charf", "الشرف"),
    ("souani", "Souani", "السواني"),
    ("dradeb", "Dradeb", "الدرادب"),
    ("moghogha", "Moghogha", "مغوغة"),
    ("branes", "Branes", "البرانص"),
    ("bir-chifa", "Bir Chifa", "بئر الشفاء"),
    ("msallah", "Msallah", "المصلى"),
    ("aouama", "Aouama", "العوامة"),
    ("gzenaya", "Gzenaya", "كزناية"),
]


def create(apps, schema_editor):
    City = apps.get_model("geo", "City")
    District = apps.get_model("geo", "District")
    city, _ = City.objects.update_or_create(
        slug="tanger",
        defaults={
            "name_fr": "Tanger",
            "name_ar": "طنجة",
            "timezone": "Africa/Casablanca",
            "latitude": "35.759465",
            "longitude": "-5.833954",
            "is_active": True,
            "sort_order": 0,
        },
    )
    for slug, name_fr, name_ar in DISTRICTS:
        District.objects.update_or_create(
            city=city, slug=slug, defaults={"name_fr": name_fr, "name_ar": name_ar}
        )


class Migration(migrations.Migration):
    dependencies = [("geo", "0001_initial")]
    operations = [migrations.RunPython(create, migrations.RunPython.noop)]
