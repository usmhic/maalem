"""Localised notification texts.

Each kind maps a language to a (title, body) pair formatted with ``str.format``.
Keeping them in code (rather than gettext catalogs) keeps them reviewable in one
place and testable; every kind must define French and Arabic.
"""

TEMPLATES: dict[str, dict[str, tuple[str, str]]] = {
    "booking_requested": {
        "fr": ("Nouvelle demande", "{customer} demande {what} le {date}."),
        "ar": ("طلب جديد", "{customer} يطلب {what} يوم {date}."),
    },
    "booking_accepted": {
        "fr": ("Demande acceptée", "{provider} a accepté votre demande {reference}. Payez pour confirmer."),
        "ar": ("تم قبول الطلب", "قبل {provider} طلبك {reference}. ادفع لتأكيد الحجز."),
    },
    "booking_declined": {
        "fr": ("Demande refusée", "{provider} ne peut pas assurer votre demande {reference}."),
        "ar": ("تم رفض الطلب", "لا يستطيع {provider} تلبية طلبك {reference}."),
    },
    "booking_confirmed": {
        "fr": ("Réservation confirmée", "La réservation {reference} du {date} est confirmée."),
        "ar": ("تم تأكيد الحجز", "تم تأكيد الحجز {reference} ليوم {date}."),
    },
    "booking_cancelled": {
        "fr": ("Réservation annulée", "La réservation {reference} a été annulée."),
        "ar": ("تم إلغاء الحجز", "تم إلغاء الحجز {reference}."),
    },
    "booking_started": {
        "fr": ("Intervention commencée", "{provider} a commencé l'intervention {reference}."),
        "ar": ("بدأ العمل", "بدأ {provider} العمل في {reference}."),
    },
    "booking_completed": {
        "fr": ("Intervention terminée", "{provider} a terminé {reference}. Donnez votre avis !"),
        "ar": ("انتهى العمل", "أنهى {provider} العمل في {reference}. شاركنا رأيك!"),
    },
    "booking_expired": {
        "fr": ("Demande expirée", "La demande {reference} a expiré."),
        "ar": ("انتهت صلاحية الطلب", "انتهت صلاحية الطلب {reference}."),
    },
    "payment_failed": {
        "fr": ("Paiement échoué", "Le paiement de {reference} n'a pas abouti. Vous pouvez réessayer."),
        "ar": ("فشل الدفع", "لم يتم الدفع للحجز {reference}. يمكنك المحاولة مرة أخرى."),
    },
    "refund_issued": {
        "fr": ("Remboursement", "Un remboursement de {amount} a été émis pour {reference}."),
        "ar": ("استرداد", "تم إصدار استرداد بقيمة {amount} للحجز {reference}."),
    },
    "quote_received": {
        "fr": ("Nouveau devis", "{provider} vous a envoyé un devis de {amount}."),
        "ar": ("عرض سعر جديد", "أرسل لك {provider} عرض سعر بقيمة {amount}."),
    },
    "quote_accepted": {
        "fr": ("Devis accepté", "{customer} a accepté votre devis. Nouvelle réservation : {reference}."),
        "ar": ("تم قبول عرض السعر", "قبل {customer} عرض السعر. حجز جديد: {reference}."),
    },
    "review_received": {
        "fr": ("Nouvel avis", "{customer} vous a donné {rating}/5."),
        "ar": ("تقييم جديد", "قيّمك {customer} بـ {rating}/5."),
    },
    "message_received": {
        "fr": ("Nouveau message", "{sender} : {preview}"),
        "ar": ("رسالة جديدة", "{sender}: {preview}"),
    },
    "dispute_opened": {
        "fr": ("Litige ouvert", "Un litige a été ouvert pour {reference}. Notre équipe va l'examiner."),
        "ar": ("نزاع مفتوح", "تم فتح نزاع بخصوص {reference}. سيقوم فريقنا بمراجعته."),
    },
    "dispute_message": {
        "fr": ("Litige {reference}", "Nouveau message dans le litige."),
        "ar": ("النزاع {reference}", "رسالة جديدة في النزاع."),
    },
    "dispute_resolved": {
        "fr": ("Litige résolu", "Le litige concernant {reference} a été résolu."),
        "ar": ("تم حل النزاع", "تم حل النزاع بخصوص {reference}."),
    },
    "provider_approved": {
        "fr": ("Profil approuvé", "Votre profil professionnel est en ligne. Bienvenue sur Maalem !"),
        "ar": ("تمت الموافقة على ملفك", "ملفك المهني منشور الآن. مرحبا بك في معلم!"),
    },
    "payout_paid": {
        "fr": ("Virement effectué", "Votre virement {reference} de {amount} a été effectué."),
        "ar": ("تم التحويل", "تم تحويل {amount} ({reference}) إلى حسابك."),
    },
}

# Kinds that are also sent by email (in-app notifications are always created).
EMAIL_KINDS = frozenset(
    {
        "booking_requested",
        "booking_accepted",
        "booking_confirmed",
        "booking_cancelled",
        "refund_issued",
        "quote_received",
        "dispute_opened",
        "dispute_resolved",
        "provider_approved",
        "payout_paid",
    }
)

WHAT = {
    "consultation": {"fr": "une consultation", "ar": "استشارة"},
    "service": {"fr": "une intervention", "ar": "خدمة"},
}
