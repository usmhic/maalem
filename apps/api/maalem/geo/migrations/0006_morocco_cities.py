"""The main cities of Morocco and their districts, named in French, Arabic, English and Spanish.

Tangier, the first city, is already there; this adds Casablanca, Rabat, Marrakech, Fès and
Agadir and orders the list by size. Another city is added the same way, in a new migration
or from the admin.
"""

from django.db import migrations

# slug: (French, Arabic, English, Spanish, latitude, longitude, sort order)
CITIES = {
    "casablanca": ("Casablanca", "الدار البيضاء", "Casablanca", "Casablanca", "33.573110", "-7.589843", 0),
    "rabat": ("Rabat", "الرباط", "Rabat", "Rabat", "34.020882", "-6.841650", 1),
    "marrakech": ("Marrakech", "مراكش", "Marrakesh", "Marrakech", "31.629472", "-7.981084", 2),
    "tanger": None,  # Already created; only its place in the list changes.
    "fes": ("Fès", "فاس", "Fez", "Fez", "34.018125", "-5.007845", 4),
    "agadir": ("Agadir", "أكادير", "Agadir", "Agadir", "30.427755", "-9.598107", 5),
}

# city: [(slug, French, Arabic, English or None, Spanish or None)]; None keeps the French name.
DISTRICTS = {
    "casablanca": [
        ("centre-ville", "Centre-ville", "وسط المدينة", "City centre", "Centro"),
        ("maarif", "Maârif", "المعاريف", None, None),
        ("anfa", "Anfa", "أنفا", None, None),
        ("gauthier", "Gauthier", "غوتييه", None, None),
        ("racine", "Racine", "راسين", None, None),
        ("bourgogne", "Bourgogne", "بوركون", None, None),
        ("ain-diab", "Aïn Diab", "عين الذياب", None, None),
        ("californie", "Californie", "كاليفورنيا", "California", "California"),
        ("oasis", "Oasis", "الواحة", None, None),
        ("hay-hassani", "Hay Hassani", "الحي الحسني", None, None),
        ("sidi-maarouf", "Sidi Maârouf", "سيدي معروف", None, None),
        ("oulfa", "Oulfa", "الألفة", None, None),
        ("ain-sebaa", "Aïn Sebaâ", "عين السبع", None, None),
        ("sidi-bernoussi", "Sidi Bernoussi", "سيدي البرنوصي", None, None),
    ],
    "rabat": [
        ("medina", "Médina", "المدينة القديمة", "Medina", "Medina"),
        ("hassan", "Hassan", "حسان", None, None),
        ("agdal", "Agdal", "أكدال", None, None),
        ("hay-riad", "Hay Riad", "حي الرياض", None, None),
        ("souissi", "Souissi", "السويسي", None, None),
        ("ocean", "L'Océan", "المحيط", "Océan", "Océan"),
        ("yacoub-el-mansour", "Yacoub El Mansour", "يعقوب المنصور", None, None),
        ("akkari", "Akkari", "العكاري", None, None),
    ],
    "marrakech": [
        ("medina", "Médina", "المدينة القديمة", "Medina", "Medina"),
        ("gueliz", "Guéliz", "جليز", None, None),
        ("hivernage", "Hivernage", "الحي الشتوي", None, None),
        ("daoudiate", "Daoudiate", "الداوديات", None, None),
        ("massira", "Massira", "المسيرة", None, None),
        ("targa", "Targa", "تاركة", None, None),
        ("sidi-ghanem", "Sidi Ghanem", "سيدي غانم", None, None),
        ("palmeraie", "Palmeraie", "النخيل", "Palm Grove", "Palmeral"),
    ],
    "fes": [
        ("medina", "Médina (Fès el-Bali)", "فاس البالي", "Medina (Fes el-Bali)", "Medina (Fez el-Bali)"),
        ("ville-nouvelle", "Ville nouvelle", "المدينة الجديدة", "New town", "Ciudad nueva"),
        ("agdal", "Agdal", "أكدال", None, None),
        ("saiss", "Saïss", "سايس", None, None),
        ("narjiss", "Narjiss", "النرجس", None, None),
        ("zouagha", "Zouagha", "زواغة", None, None),
    ],
    "agadir": [
        ("centre-ville", "Centre-ville", "وسط المدينة", "City centre", "Centro"),
        ("talborjt", "Talborjt", "تالبرجت", None, None),
        ("dakhla", "Dakhla", "الداخلة", None, None),
        ("founty", "Founty", "فونتي", None, None),
        ("hay-mohammadi", "Hay Mohammadi", "الحي المحمدي", None, None),
        ("charaf", "Charaf", "الشرف", None, None),
    ],
}


def create(apps, schema_editor):
    City = apps.get_model("geo", "City")
    District = apps.get_model("geo", "District")
    for slug, spec in CITIES.items():
        if spec is None:
            City.objects.filter(slug=slug).update(sort_order=3)
            continue
        fr, ar, en, es, lat, lng, order = spec
        city, _ = City.objects.update_or_create(
            slug=slug,
            defaults={
                "name_fr": fr,
                "name_ar": ar,
                "name_en": en,
                "name_es": es,
                "country": "MA",
                "timezone": "Africa/Casablanca",
                "latitude": lat,
                "longitude": lng,
                "is_active": True,
                "sort_order": order,
            },
        )
        for d_slug, d_fr, d_ar, d_en, d_es in DISTRICTS[slug]:
            District.objects.update_or_create(
                city=city,
                slug=d_slug,
                defaults={"name_fr": d_fr, "name_ar": d_ar, "name_en": d_en or d_fr, "name_es": d_es or d_fr},
            )


class Migration(migrations.Migration):
    dependencies = [("geo", "0005_city_country")]
    operations = [migrations.RunPython(create, migrations.RunPython.noop)]
