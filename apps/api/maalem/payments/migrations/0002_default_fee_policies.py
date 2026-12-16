"""Initial commercial terms. Change them in the admin (Payments > Fee policies);
no deployment is needed and existing payments keep the terms they were made with."""

from decimal import Decimal

from django.db import migrations


def create(apps, schema_editor):
    FeePolicy = apps.get_model("payments", "FeePolicy")
    if FeePolicy.objects.exists():
        return
    FeePolicy.objects.create(
        name="Standard",
        customer_fee_percent=Decimal("5.00"),
        customer_fee_min=500,
        customer_fee_max=10000,
        provider_commission_percent=Decimal("10.00"),
        free_cancellation_hours=24,
        late_cancellation_provider_percent=Decimal("20.00"),
        dispute_window_hours=48,
    )
    FeePolicy.objects.create(
        name="Consultations",
        booking_kind="consultation",
        customer_fee_fixed=300,
        provider_commission_percent=Decimal("0.00"),
        free_cancellation_hours=4,
        late_cancellation_provider_percent=Decimal("50.00"),
        dispute_window_hours=24,
    )


class Migration(migrations.Migration):
    dependencies = [("payments", "0001_initial")]
    operations = [migrations.RunPython(create, migrations.RunPython.noop)]
