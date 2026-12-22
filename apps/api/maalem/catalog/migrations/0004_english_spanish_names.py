"""English and Spanish names and descriptions of the launch categories."""

from django.db import migrations

# slug: (English, Spanish, English description, Spanish description)
NAMES = {
    "plomberie": ("Plumbing", "Fontanería", "Leaks, fixtures, water heaters, pipes", "Fugas, sanitarios, calentadores, tuberías"),
    "electricite": ("Electrical", "Electricidad", "Faults, panels, sockets, lighting", "Averías, cuadros eléctricos, enchufes, iluminación"),
    "climatisation": ("Air conditioning", "Climatización", "Installation, servicing and regassing", "Instalación, mantenimiento y recarga"),
    "electromenager": ("Appliances", "Electrodomésticos", "Washing machines, fridges, ovens", "Reparación de lavadoras, neveras y hornos"),
    "peinture": ("Painting", "Pintura", "Interior and exterior painting", "Pintura interior y exterior"),
    "menuiserie": ("Carpentry", "Carpintería", "Doors, cupboards, made-to-measure furniture", "Puertas, armarios, muebles a medida"),
    "maconnerie": ("Masonry & tiling", "Albañilería y alicatado", "Small works, zellige, tiling", "Pequeñas obras, zellige, alicatado"),
    "aluminium": ("Aluminium & glazing", "Aluminio y cristalería", "Windows, verandas, glass", "Ventanas, galerías, cristales"),
    "serrurerie": ("Locksmith", "Cerrajería", "Door opening, locks", "Apertura de puertas, cerraduras"),
    "etancheite": ("Waterproofing", "Impermeabilización", "Roof terraces, leaks", "Azoteas, filtraciones"),
    "nettoyage": ("Cleaning", "Limpieza", "Housework, after-works cleaning, carpets", "Limpieza del hogar, fin de obra, alfombras"),
    "jardinage": ("Gardening", "Jardinería", "Garden upkeep, pruning", "Mantenimiento de jardines, poda"),
    "bricolage": ("Handyman", "Pequeños arreglos", "Furniture assembly, fixings", "Montaje de muebles, fijaciones"),
    "demenagement": ("Moving", "Mudanzas", "Transport and handling", "Transporte y manipulación"),
}


def fill(apps, schema_editor):
    ServiceCategory = apps.get_model("catalog", "ServiceCategory")
    for slug, (en, es, desc_en, desc_es) in NAMES.items():
        ServiceCategory.objects.filter(slug=slug, name_en="").update(
            name_en=en, name_es=es, description_en=desc_en, description_es=desc_es
        )


class Migration(migrations.Migration):
    dependencies = [("catalog", "0003_english_spanish_fields")]
    operations = [migrations.RunPython(fill, migrations.RunPython.noop)]
