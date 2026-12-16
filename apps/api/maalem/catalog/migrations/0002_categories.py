"""Launch catalogue of service categories. Editable later in the admin."""

from django.db import migrations

# slug, icon, French, Arabic, French description, Arabic description, max consultation price (centimes)
CATEGORIES = [
    ("plomberie", "plumbing", "Plomberie", "الترصيص", "Fuites, sanitaires, chauffe-eau, canalisations", "تسربات، أدوات صحية، سخانات، قنوات", 15000),
    ("electricite", "electrical", "Électricité", "الكهرباء", "Pannes, tableaux, prises, éclairage", "أعطال، لوحات كهربائية، مقابس، إنارة", 15000),
    ("climatisation", "ac", "Climatisation", "التكييف", "Installation, entretien et recharge", "تركيب، صيانة وشحن المكيفات", 20000),
    ("electromenager", "appliance", "Électroménager", "الأجهزة المنزلية", "Réparation de machines, frigos, fours", "إصلاح الغسالات والثلاجات والأفران", 15000),
    ("peinture", "painting", "Peinture", "الصباغة", "Peinture intérieure et extérieure", "صباغة داخلية وخارجية", 20000),
    ("menuiserie", "carpentry", "Menuiserie", "النجارة", "Portes, placards, meubles sur mesure", "أبواب، خزائن، أثاث حسب الطلب", 20000),
    ("maconnerie", "masonry", "Maçonnerie & carrelage", "البناء والزليج", "Petits travaux, zellige, carrelage", "أشغال صغيرة، زليج، تبليط", 20000),
    ("aluminium", "aluminium", "Aluminium & vitrerie", "الألمنيوم والزجاج", "Fenêtres, vérandas, vitres", "نوافذ، شرفات، زجاج", 20000),
    ("serrurerie", "locksmith", "Serrurerie", "الأقفال", "Ouverture de porte, serrures", "فتح الأبواب، تغيير الأقفال", 10000),
    ("etancheite", "waterproofing", "Étanchéité", "العزل المائي", "Terrasses, infiltrations", "السطوح، تسربات المياه", 20000),
    ("nettoyage", "cleaning", "Nettoyage", "التنظيف", "Ménage, fin de chantier, tapis", "تنظيف المنازل، بعد الأشغال، الزرابي", 10000),
    ("jardinage", "gardening", "Jardinage", "البستنة", "Entretien d'espaces verts, taille", "صيانة الحدائق والتقليم", 10000),
    ("bricolage", "handyman", "Petits travaux", "أشغال صغيرة", "Montage de meubles, fixations", "تركيب الأثاث، التثبيت", 10000),
    ("demenagement", "moving", "Déménagement", "نقل الأثاث", "Transport et manutention", "النقل والحمل", 10000),
]


def create(apps, schema_editor):
    ServiceCategory = apps.get_model("catalog", "ServiceCategory")
    for order, (slug, icon, fr, ar, desc_fr, desc_ar, max_price) in enumerate(CATEGORIES):
        ServiceCategory.objects.update_or_create(
            slug=slug,
            defaults={
                "icon": icon,
                "name_fr": fr,
                "name_ar": ar,
                "description_fr": desc_fr,
                "description_ar": desc_ar,
                "sort_order": order,
                "consultation_price_max": max_price,
            },
        )


class Migration(migrations.Migration):
    dependencies = [("catalog", "0001_initial")]
    operations = [migrations.RunPython(create, migrations.RunPython.noop)]
