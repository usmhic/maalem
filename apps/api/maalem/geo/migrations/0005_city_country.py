"""Each city records its country, so Maalem can open cities outside Morocco."""

from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [("geo", "0004_english_spanish_names")]
    operations = [
        migrations.AddField(
            model_name="city",
            name="country",
            field=models.CharField(
                default="MA", help_text="ISO 3166-1 alpha-2 country code, e.g. MA.", max_length=2
            ),
        ),
    ]
