"""Fee computation.

    total paid by customer  = base_amount + customer_fee
    professional receives   = base_amount - provider_commission
    platform revenue        = customer_fee + provider_commission

Rates live in ``FeePolicy`` rows managed from the back office, so commercial terms
change without a deployment.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from django.db.models import Q
from django.utils import timezone

from maalem.core.money import clamp, percent_of

from .models import FeePolicy


@dataclass(frozen=True)
class FeeBreakdown:
    """What a booking costs the customer and earns the professional, in centimes, and the policy
    used.
    """

    base_amount: int
    customer_fee: int
    total_amount: int
    provider_commission: int
    provider_net: int
    policy: FeePolicy | None

    @property
    def platform_revenue(self) -> int:
        return self.customer_fee + self.provider_commission


def select_policy(
    *, city_id: int | None, category_id: int | None, booking_kind: str, at: datetime | None = None
) -> FeePolicy | None:
    """The active fee policy that matches a city, category and booking kind most closely, or None."""
    at = at or timezone.now()
    candidates = FeePolicy.objects.filter(
        Q(valid_until__isnull=True) | Q(valid_until__gt=at),
        Q(city__isnull=True) | Q(city_id=city_id),
        Q(category__isnull=True) | Q(category_id=category_id),
        Q(booking_kind="") | Q(booking_kind=booking_kind),
        is_active=True,
        valid_from__lte=at,
    )

    def rank(policy: FeePolicy) -> tuple[int, int, datetime]:
        specificity = (
            (policy.city_id is not None) + (policy.category_id is not None) + (policy.booking_kind != "")
        )
        return specificity, policy.priority, policy.valid_from

    return max(candidates, key=rank, default=None)


def compute_fees(base_amount: int, policy: FeePolicy | None) -> FeeBreakdown:
    """Apply a fee policy to a base price: the customer's fee, the professional's commission and the
    resulting totals.
    """
    if policy is None or base_amount == 0:
        return FeeBreakdown(base_amount, 0, base_amount, 0, base_amount, policy)
    customer_fee = clamp(
        percent_of(base_amount, policy.customer_fee_percent) + policy.customer_fee_fixed,
        minimum=policy.customer_fee_min,
        maximum=policy.customer_fee_max,
    )
    commission = clamp(
        percent_of(base_amount, policy.provider_commission_percent) + policy.provider_commission_fixed,
        maximum=base_amount,
    )
    return FeeBreakdown(
        base_amount=base_amount,
        customer_fee=customer_fee,
        total_amount=base_amount + customer_fee,
        provider_commission=commission,
        provider_net=base_amount - commission,
        policy=policy,
    )


def fees_for(
    base_amount: int, *, city_id: int | None, category_id: int | None, booking_kind: str
) -> FeeBreakdown:
    """Fees for a base price in a city, category and booking kind, using the policy that applies
    now.
    """
    policy = select_policy(city_id=city_id, category_id=category_id, booking_kind=booking_kind)
    return compute_fees(base_amount, policy)
