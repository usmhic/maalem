"""Localised notification texts.

Each kind maps a language to a (title, body) pair formatted with ``str.format``.
Keeping them in code (rather than gettext catalogs) keeps them reviewable in one
place and testable; every kind must define every supported language
(French, Arabic, English and Spanish).
"""

TEMPLATES: dict[str, dict[str, tuple[str, str]]] = {
    "booking_requested": {
        "fr": ("Nouvelle demande", "{customer} demande {what} le {date}."),
        "ar": ("طلب جديد", "{customer} يطلب {what} يوم {date}."),
        "en": ("New request", "{customer} requests {what} on {date}."),
        "es": ("Nueva solicitud", "{customer} solicita {what} el {date}."),
    },
    "booking_accepted": {
        "fr": ("Demande acceptée", "{provider} a accepté votre demande {reference}. Payez pour confirmer."),
        "ar": ("تم قبول الطلب", "قبل {provider} طلبك {reference}. ادفع لتأكيد الحجز."),
        "en": ("Request accepted", "{provider} accepted your request {reference}. Pay to confirm."),
        "es": ("Solicitud aceptada", "{provider} aceptó tu solicitud {reference}. Paga para confirmarla."),
    },
    "booking_declined": {
        "fr": ("Demande refusée", "{provider} ne peut pas assurer votre demande {reference}."),
        "ar": ("تم رفض الطلب", "لا يستطيع {provider} تلبية طلبك {reference}."),
        "en": ("Request declined", "{provider} can't take your request {reference}."),
        "es": ("Solicitud rechazada", "{provider} no puede atender tu solicitud {reference}."),
    },
    "booking_confirmed": {
        "fr": ("Réservation confirmée", "La réservation {reference} du {date} est confirmée."),
        "ar": ("تم تأكيد الحجز", "تم تأكيد الحجز {reference} ليوم {date}."),
        "en": ("Booking confirmed", "Booking {reference} on {date} is confirmed."),
        "es": ("Reserva confirmada", "La reserva {reference} del {date} está confirmada."),
    },
    "booking_cancelled": {
        "fr": ("Réservation annulée", "La réservation {reference} a été annulée."),
        "ar": ("تم إلغاء الحجز", "تم إلغاء الحجز {reference}."),
        "en": ("Booking cancelled", "Booking {reference} was cancelled."),
        "es": ("Reserva cancelada", "La reserva {reference} se ha cancelado."),
    },
    "booking_started": {
        "fr": ("Intervention commencée", "{provider} a commencé l'intervention {reference}."),
        "ar": ("بدأ العمل", "بدأ {provider} العمل في {reference}."),
        "en": ("Job started", "{provider} started job {reference}."),
        "es": ("Trabajo iniciado", "{provider} ha comenzado el trabajo {reference}."),
    },
    "booking_completed": {
        "fr": ("Intervention terminée", "{provider} a terminé {reference}. Donnez votre avis !"),
        "ar": ("انتهى العمل", "أنهى {provider} العمل في {reference}. شاركنا رأيك!"),
        "en": ("Job done", "{provider} finished {reference}. Leave a review!"),
        "es": ("Trabajo terminado", "{provider} ha terminado {reference}. ¡Deja tu opinión!"),
    },
    "booking_expired": {
        "fr": ("Demande expirée", "La demande {reference} a expiré."),
        "ar": ("انتهت صلاحية الطلب", "انتهت صلاحية الطلب {reference}."),
        "en": ("Request expired", "Request {reference} has expired."),
        "es": ("Solicitud caducada", "La solicitud {reference} ha caducado."),
    },
    "payment_failed": {
        "fr": ("Paiement échoué", "Le paiement de {reference} n'a pas abouti. Vous pouvez réessayer."),
        "ar": ("فشل الدفع", "لم يتم الدفع للحجز {reference}. يمكنك المحاولة مرة أخرى."),
        "en": ("Payment failed", "The payment for {reference} didn't go through. You can try again."),
        "es": ("Pago fallido", "El pago de {reference} no se ha completado. Puedes intentarlo de nuevo."),
    },
    "refund_issued": {
        "fr": ("Remboursement", "Un remboursement de {amount} a été émis pour {reference}."),
        "ar": ("استرداد", "تم إصدار استرداد بقيمة {amount} للحجز {reference}."),
        "en": ("Refund", "A refund of {amount} was issued for {reference}."),
        "es": ("Reembolso", "Se ha emitido un reembolso de {amount} para {reference}."),
    },
    "quote_received": {
        "fr": ("Nouveau devis", "{provider} vous a envoyé un devis de {amount}."),
        "ar": ("عرض سعر جديد", "أرسل لك {provider} عرض سعر بقيمة {amount}."),
        "en": ("New quote", "{provider} sent you a quote for {amount}."),
        "es": ("Nuevo presupuesto", "{provider} te ha enviado un presupuesto de {amount}."),
    },
    "quote_accepted": {
        "fr": ("Devis accepté", "{customer} a accepté votre devis. Nouvelle réservation : {reference}."),
        "ar": ("تم قبول عرض السعر", "قبل {customer} عرض السعر. حجز جديد: {reference}."),
        "en": ("Quote accepted", "{customer} accepted your quote. New booking: {reference}."),
        "es": ("Presupuesto aceptado", "{customer} aceptó tu presupuesto. Nueva reserva: {reference}."),
    },
    "review_received": {
        "fr": ("Nouvel avis", "{customer} vous a donné {rating}/5."),
        "ar": ("تقييم جديد", "قيّمك {customer} بـ {rating}/5."),
        "en": ("New review", "{customer} rated you {rating}/5."),
        "es": ("Nueva opinión", "{customer} te ha valorado con {rating}/5."),
    },
    "message_received": {
        "fr": ("Nouveau message", "{sender} : {preview}"),
        "ar": ("رسالة جديدة", "{sender}: {preview}"),
        "en": ("New message", "{sender}: {preview}"),
        "es": ("Nuevo mensaje", "{sender}: {preview}"),
    },
    "dispute_opened": {
        "fr": ("Litige ouvert", "Un litige a été ouvert pour {reference}. Notre équipe va l'examiner."),
        "ar": ("نزاع مفتوح", "تم فتح نزاع بخصوص {reference}. سيقوم فريقنا بمراجعته."),
        "en": ("Dispute opened", "A dispute was opened for {reference}. Our team will review it."),
        "es": ("Disputa abierta", "Se ha abierto una disputa sobre {reference}. Nuestro equipo la revisará."),
    },
    "dispute_message": {
        "fr": ("Litige {reference}", "Nouveau message dans le litige."),
        "ar": ("النزاع {reference}", "رسالة جديدة في النزاع."),
        "en": ("Dispute {reference}", "New message in the dispute."),
        "es": ("Disputa {reference}", "Nuevo mensaje en la disputa."),
    },
    "dispute_resolved": {
        "fr": ("Litige résolu", "Le litige concernant {reference} a été résolu."),
        "ar": ("تم حل النزاع", "تم حل النزاع بخصوص {reference}."),
        "en": ("Dispute resolved", "The dispute about {reference} has been resolved."),
        "es": ("Disputa resuelta", "La disputa sobre {reference} se ha resuelto."),
    },
    "provider_approved": {
        "fr": ("Profil approuvé", "Votre profil professionnel est en ligne. Bienvenue sur Maalem !"),
        "ar": ("تمت الموافقة على ملفك", "ملفك المهني منشور الآن. مرحبا بك في معلم!"),
        "en": ("Profile approved", "Your professional profile is live. Welcome to Maalem!"),
        "es": ("Perfil aprobado", "Tu perfil profesional ya está publicado. ¡Bienvenido a Maalem!"),
    },
    "provider_rejected": {
        "fr": ("Profil à compléter", "Votre profil n'a pas été accepté. Corrigez-le et renvoyez-le. {note}"),
        "ar": ("ملفك يحتاج إلى إكمال", "لم يُقبل ملفك المهني. صحّحه ثم أرسله من جديد. {note}"),
        "en": ("Profile to complete", "Your profile wasn't accepted. Correct it and send it again. {note}"),
        "es": ("Perfil por completar", "No hemos aceptado tu perfil. Corrígelo y envíalo de nuevo. {note}"),
    },
    "provider_suspended": {
        "fr": ("Profil suspendu", "Votre profil professionnel n'est plus visible. {note}"),
        "ar": ("تم تعليق ملفك", "ملفك المهني لم يعد ظاهرا. {note}"),
        "en": ("Profile suspended", "Your professional profile is no longer visible. {note}"),
        "es": ("Perfil suspendido", "Tu perfil profesional ya no es visible. {note}"),
    },
    "account_suspended": {
        "fr": ("Compte suspendu", "Votre compte Maalem est suspendu. {note}"),
        "ar": ("تم تعليق حسابك", "تم تعليق حسابك في معلم. {note}"),
        "en": ("Account suspended", "Your Maalem account is suspended. {note}"),
        "es": ("Cuenta suspendida", "Tu cuenta de Maalem está suspendida. {note}"),
    },
    "account_restored": {
        "fr": ("Compte rétabli", "Votre compte Maalem est de nouveau ouvert. Vous pouvez vous connecter."),
        "ar": ("تمت استعادة حسابك", "حسابك في معلم مفتوح من جديد. يمكنك تسجيل الدخول."),
        "en": ("Account restored", "Your Maalem account is open again. You can log in."),
        "es": ("Cuenta restablecida", "Tu cuenta de Maalem vuelve a estar abierta. Ya puedes entrar."),
    },
    "payout_rejected": {
        "fr": ("Virement refusé", "Votre demande {reference} de {amount} a été refusée. {note}"),
        "ar": ("تم رفض التحويل", "تم رفض طلب التحويل {reference} بقيمة {amount}. {note}"),
        "en": ("Transfer refused", "Your request {reference} for {amount} was refused. {note}"),
        "es": ("Transferencia rechazada", "Tu solicitud {reference} de {amount} se ha rechazado. {note}"),
    },
    "payout_paid": {
        "fr": ("Virement effectué", "Votre virement {reference} de {amount} a été effectué."),
        "ar": ("تم التحويل", "تم تحويل {amount} ({reference}) إلى حسابك."),
        "en": ("Transfer sent", "Your transfer {reference} of {amount} has been sent."),
        "es": ("Transferencia realizada", "Se ha realizado tu transferencia {reference} de {amount}."),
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
        "provider_rejected",
        "provider_suspended",
        "account_suspended",
        "account_restored",
        "payout_paid",
        "payout_rejected",
    }
)

WHAT = {
    "consultation": {"fr": "une consultation", "ar": "استشارة", "en": "a consultation", "es": "una consulta"},
    "service": {"fr": "une intervention", "ar": "خدمة", "en": "a service visit", "es": "un servicio"},
}
