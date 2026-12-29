// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navSearch => 'Buscar un profesional';

  @override
  String get navBookings => 'Reservas';

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navNotifications => 'Notificaciones';

  @override
  String get navAccount => 'Mi cuenta';

  @override
  String get navPro => 'Área profesional';

  @override
  String get navStaff => 'Back office';

  @override
  String get navLogin => 'Iniciar sesión';

  @override
  String get navRegister => 'Registrarse';

  @override
  String get navLogout => 'Cerrar sesión';

  @override
  String get navLanguage => 'Idioma';

  @override
  String get navMenu => 'Menú';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonSend => 'Enviar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get commonFrom => 'Desde';

  @override
  String get commonFree => 'Gratis';

  @override
  String get commonVerified => 'Verificado';

  @override
  String commonReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n opiniones', one: '$n opinión');
    return '$_temp0';
  }

  @override
  String commonJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n trabajos', one: '$n trabajo');
    return '$_temp0';
  }

  @override
  String commonYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n años de experiencia',
      one: '$n año de experiencia',
    );
    return '$_temp0';
  }

  @override
  String commonMinutes(int n) {
    return '$n min';
  }

  @override
  String get commonOptional => 'opcional';

  @override
  String get commonSaved => 'Guardado.';

  @override
  String get commonNone => 'Ninguno';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonStatus => 'Estado';

  @override
  String get commonDate => 'Fecha';

  @override
  String get commonPrevious => 'Anterior';

  @override
  String get commonNext => 'Siguiente';

  @override
  String commonPage(int n) {
    return 'Página $n';
  }

  @override
  String get unitsFixed => 'precio fijo';

  @override
  String get unitsHourly => '/ hora';

  @override
  String get unitsPerSqm => '/ m²';

  @override
  String get unitsOnQuote => 'con presupuesto';

  @override
  String get statusPending => 'Esperando al profesional';

  @override
  String get statusAwaitingPayment => 'Pendiente de pago';

  @override
  String get statusConfirmed => 'Confirmada';

  @override
  String get statusInProgress => 'En curso';

  @override
  String get statusCompleted => 'Terminada';

  @override
  String get statusDisputed => 'En disputa';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get statusDeclined => 'Rechazada';

  @override
  String get statusExpired => 'Caducada';

  @override
  String get statusRefunded => 'Reembolsada';

  @override
  String get kindService => 'Servicio';

  @override
  String get kindConsultation => 'Consulta';

  @override
  String get homeTitle => 'Profesionales de confianza, cerca de ti';

  @override
  String get homeSubtitle =>
      'Fontaneros, electricistas, pintores, técnicos… en todo Marruecos. Compara, reserva y paga con total seguridad.';

  @override
  String get homeSearchPlaceholder => 'Ej. fuga de agua, aire acondicionado, pintura…';

  @override
  String get homeSearchButton => 'Buscar';

  @override
  String get homeCities => 'Maalem en tu ciudad';

  @override
  String get homeCategories => 'Servicios populares';

  @override
  String get homeTopPros => 'Profesionales recomendados';

  @override
  String get homeHow => 'Cómo funciona';

  @override
  String get homeStep1 => 'Describe lo que necesitas';

  @override
  String get homeStep1Text => 'Elige un servicio o pide una consulta a bajo coste para obtener un diagnóstico.';

  @override
  String get homeStep2 => 'Elige un profesional';

  @override
  String get homeStep2Text =>
      'Compara las opiniones, los precios y la disponibilidad de los profesionales de tu barrio.';

  @override
  String get homeStep3 => 'Paga de forma segura';

  @override
  String get homeStep3Text =>
      'Ves el precio total antes de pagar. El profesional cobra cuando el trabajo está terminado.';

  @override
  String get homeBecomePro => '¿Eres artesano o técnico?';

  @override
  String get homeBecomeProText =>
      'Crea tu perfil gratis, fija tus precios y recibe solicitudes de clientes de tu ciudad.';

  @override
  String get homeBecomeProCta => 'Hazte profesional en Maalem';

  @override
  String get searchTitle => 'Buscar un profesional';

  @override
  String get searchCategory => 'Servicio';

  @override
  String get searchCity => 'Ciudad';

  @override
  String get searchAllCities => 'Todo Marruecos';

  @override
  String get searchAllCategories => 'Todos los servicios';

  @override
  String get searchDistrict => 'Barrio';

  @override
  String get searchAllDistricts => 'Toda la ciudad';

  @override
  String get searchKeywords => 'Palabras clave';

  @override
  String get searchSort => 'Ordenar por';

  @override
  String get searchSortRecommended => 'Recomendados';

  @override
  String get searchSortRating => 'Mejor valorados';

  @override
  String get searchSortPrice => 'Precio más bajo';

  @override
  String get searchSortReviews => 'Más opiniones';

  @override
  String get searchSortNewest => 'Más recientes';

  @override
  String get searchMinRating => 'Valoración mínima';

  @override
  String get searchMaxPrice => 'Precio máximo (MAD)';

  @override
  String get searchAvailableOn => 'Disponible el';

  @override
  String get searchConsultations => 'Ofrece consultas';

  @override
  String get searchVerified => 'Identidad verificada';

  @override
  String get searchApply => 'Filtrar';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n profesionales', one: '$n profesional');
    return '$_temp0';
  }

  @override
  String get searchEmpty => 'Todavía ningún profesional coincide con estos criterios.';

  @override
  String get providerAbout => 'Sobre mí';

  @override
  String get providerServices => 'Servicios y precios';

  @override
  String get providerPortfolio => 'Trabajos realizados';

  @override
  String get providerReviews => 'Opiniones de clientes';

  @override
  String get providerHours => 'Horario';

  @override
  String get providerDistricts => 'Zonas de trabajo';

  @override
  String get providerWholeCity => 'Toda la ciudad';

  @override
  String get providerBook => 'Reservar';

  @override
  String get providerConsult => 'Pedir una consulta';

  @override
  String providerConsultationPrice(String price) {
    return 'Consulta: $price';
  }

  @override
  String get providerConsultationHint =>
      'El profesional evalúa tu problema y te envía un presupuesto antes de empezar.';

  @override
  String get providerMessage => 'Enviar un mensaje';

  @override
  String get providerMessagePlaceholder => 'Hola, me gustaría saber si…';

  @override
  String providerMemberSince(String date) {
    return 'Miembro desde $date';
  }

  @override
  String get providerLanguages => 'Idiomas';

  @override
  String get providerNoReviews => 'Todavía no hay opiniones.';

  @override
  String get providerReplyFrom => 'Respuesta del profesional';

  @override
  String get providerClosed => 'Cerrado';

  @override
  String bookTitle(String name) {
    return 'Reservar a $name';
  }

  @override
  String bookConsultationTitle(String name) {
    return 'Consulta con $name';
  }

  @override
  String get bookService => 'Servicio';

  @override
  String get bookCategory => 'Especialidad';

  @override
  String get bookQuantityHours => 'Número de horas';

  @override
  String get bookQuantitySqm => 'Superficie (m²)';

  @override
  String get bookSlot => 'Elige una hora';

  @override
  String get bookNoSlots => 'No hay horas libres en estos días.';

  @override
  String get bookEarlier => 'Días anteriores';

  @override
  String get bookLater => 'Días siguientes';

  @override
  String get bookDistrict => 'Barrio';

  @override
  String get bookAddress => 'Dirección';

  @override
  String get bookAddressDetails => 'Más detalles (piso, referencia…)';

  @override
  String get bookAddressPrivacy => 'Tu dirección exacta solo se comparte con el profesional cuando acepta.';

  @override
  String get bookDescription => 'Describe el problema';

  @override
  String get bookDescriptionHint => 'Cuanto más precisa sea tu descripción, antes podrá responderte.';

  @override
  String get bookMode => 'Tipo de consulta';

  @override
  String get bookOnSite => 'En persona';

  @override
  String get bookRemote => 'Por teléfono / vídeo';

  @override
  String get bookSummary => 'Resumen';

  @override
  String get bookPrice => 'Precio del profesional';

  @override
  String get bookFee => 'Gastos de servicio';

  @override
  String get bookOnQuote => 'Precio con presupuesto';

  @override
  String get bookOnQuoteHint =>
      'El profesional te propondrá un precio al aceptar la solicitud. Solo pagas si estás de acuerdo.';

  @override
  String bookFreeCancellation(int h) {
    return 'Cancelación gratuita hasta $h h antes de la cita.';
  }

  @override
  String get bookPayLater => 'Solo pagas cuando el profesional acepta.';

  @override
  String get bookSubmit => 'Enviar la solicitud';

  @override
  String get bookLoginRequired => 'Inicia sesión para reservar.';

  @override
  String get bookPickSlot => 'Elige una hora.';

  @override
  String get bookingsTitle => 'Mis reservas';

  @override
  String get bookingsActive => 'En curso';

  @override
  String get bookingsPast => 'Historial';

  @override
  String get bookingsEmpty => 'Todavía no tienes reservas.';

  @override
  String bookingsWith(String name) {
    return 'con $name';
  }

  @override
  String get bookingsReference => 'Referencia';

  @override
  String get bookingsWhen => 'Cita';

  @override
  String get bookingsWhere => 'Dirección';

  @override
  String get bookingsDescription => 'Tu solicitud';

  @override
  String get bookingsProviderNote => 'Mensaje del profesional';

  @override
  String get bookingsContact => 'Contacto';

  @override
  String bookingsPay(String amount) {
    return 'Pagar $amount';
  }

  @override
  String bookingsExpiresAt(String date) {
    return 'Antes del $date';
  }

  @override
  String get bookingsCancel => 'Cancelar la reserva';

  @override
  String get bookingsCancelReason => 'Motivo (opcional)';

  @override
  String get bookingsCancelWarning => 'Según las condiciones de cancelación, pueden aplicarse gastos.';

  @override
  String get bookingsReview => 'Dejar una opinión';

  @override
  String get bookingsRating => 'Valoración';

  @override
  String get bookingsComment => 'Comentario';

  @override
  String get bookingsSendReview => 'Publicar la opinión';

  @override
  String get bookingsConfirmCompletion => 'Confirmar que el trabajo está terminado';

  @override
  String get bookingsConfirmCompletionHint =>
      'Entonces el pago se libera al profesional. Sin confirmación ni disputa, se libera automáticamente al terminar el plazo de reclamación.';

  @override
  String get bookingsDispute => 'Informar de un problema';

  @override
  String get bookingsDisputeReason => 'Motivo';

  @override
  String get bookingsDisputeDescription => 'Explica lo que pasó';

  @override
  String get bookingsOpenDispute => 'Abrir una disputa';

  @override
  String get bookingsViewDispute => 'Ver la disputa';

  @override
  String get bookingsQuotes => 'Presupuestos';

  @override
  String bookingsQuoteFrom(String title) {
    return 'Presupuesto: $title';
  }

  @override
  String bookingsValidUntil(String date) {
    return 'Válido hasta el $date';
  }

  @override
  String get bookingsAcceptQuote => 'Aceptar y reservar';

  @override
  String get bookingsDeclineQuote => 'Rechazar';

  @override
  String get bookingsChooseDate => 'Fecha y hora preferidas';

  @override
  String get bookingsFollowUp => 'Trabajo tras la consulta';

  @override
  String bookingsFromConsultation(String ref) {
    return 'Tras la consulta $ref';
  }

  @override
  String get bookingsHistory => 'Historial';

  @override
  String get bookingsPaymentSuccess => 'Pago recibido. Tu reserva está confirmada.';

  @override
  String get bookingsPaymentFailed => 'El pago no se ha completado. Puedes intentarlo de nuevo.';

  @override
  String get bookingsPaymentPending => 'Comprobando el pago…';

  @override
  String get bookingsMessage => 'Escribir al profesional';

  @override
  String bookingsRefunded(String amount) {
    return 'Reembolsado: $amount';
  }

  @override
  String get disputeReasonsNoShow => 'El profesional no vino';

  @override
  String get disputeReasonsPoorQuality => 'Trabajo mal hecho';

  @override
  String get disputeReasonsIncomplete => 'Trabajo sin terminar';

  @override
  String get disputeReasonsDamage => 'Daños causados';

  @override
  String get disputeReasonsOvercharge => 'Pidió un pago adicional';

  @override
  String get disputeReasonsCustomerIssue => 'Problema con el cliente';

  @override
  String get disputeReasonsOther => 'Otro';

  @override
  String disputesTitle(String ref) {
    return 'Disputa · $ref';
  }

  @override
  String get disputesOpen => 'Abierta';

  @override
  String get disputesUnderReview => 'En revisión';

  @override
  String get disputesResolved => 'Resuelta';

  @override
  String get disputesResolution => 'Decisión';

  @override
  String get disputesFullRefund => 'Reembolso total';

  @override
  String get disputesPartialRefund => 'Reembolso parcial';

  @override
  String get disputesRelease => 'Pago liberado al profesional';

  @override
  String get disputesTeam => 'Equipo de Maalem';

  @override
  String get disputesAddMessage => 'Añadir un mensaje o más detalles';

  @override
  String get messagesTitle => 'Mensajes';

  @override
  String get messagesEmpty => 'No hay conversaciones.';

  @override
  String get messagesPlaceholder => 'Tu mensaje…';

  @override
  String get messagesYou => 'Tú';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsEmpty => 'No hay notificaciones.';

  @override
  String get notificationsMarkAll => 'Marcar todo como leído';

  @override
  String get accountTitle => 'Mi cuenta';

  @override
  String get accountProfile => 'Perfil';

  @override
  String get accountFullName => 'Nombre completo';

  @override
  String get accountEmail => 'Correo electrónico';

  @override
  String get accountPhone => 'Teléfono';

  @override
  String get accountLanguage => 'Idioma';

  @override
  String get accountPassword => 'Contraseña';

  @override
  String get accountCurrentPassword => 'Contraseña actual';

  @override
  String get accountNewPassword => 'Nueva contraseña';

  @override
  String get accountChangePassword => 'Cambiar la contraseña';

  @override
  String get accountPasswordChanged => 'Contraseña cambiada. Vuelve a iniciar sesión en tus otros dispositivos.';

  @override
  String get accountPayments => 'Mis pagos';

  @override
  String get accountReviews => 'Mis opiniones';

  @override
  String get accountLogoutAll => 'Cerrar sesión en todos los dispositivos';

  @override
  String get accountDanger => 'Zona sensible';

  @override
  String get accountDeleteAccount => 'Eliminar mi cuenta';

  @override
  String get accountDeleteHint => 'Tus datos personales se anonimizarán. Las reservas en curso deben estar terminadas.';

  @override
  String get authLoginTitle => 'Iniciar sesión';

  @override
  String get authRegisterTitle => 'Crear una cuenta';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authPasswordHint => 'Mínimo 8 caracteres; evita las contraseñas habituales.';

  @override
  String get authFullName => 'Nombre y apellidos';

  @override
  String get authPhone => 'Teléfono (06…)';

  @override
  String get authLogin => 'Entrar';

  @override
  String get authRegister => 'Crear mi cuenta';

  @override
  String get authNoAccount => '¿Todavía no tienes cuenta?';

  @override
  String get authHaveAccount => '¿Ya estás registrado?';

  @override
  String get authTerms => 'Al crear una cuenta, aceptas las condiciones de uso de Maalem.';

  @override
  String get authForgot => '¿Has olvidado tu contraseña?';

  @override
  String get authForgotTitle => 'Contraseña olvidada';

  @override
  String get authForgotIntro =>
      'Escribe el correo de tu cuenta. Te enviaremos un enlace para elegir una nueva contraseña.';

  @override
  String get authSendLink => 'Enviar el enlace';

  @override
  String authLinkSent(String email) {
    return 'Si $email tiene una cuenta, acabamos de enviarle un enlace.';
  }

  @override
  String get authLinkSentHint => 'Es válido durante una hora. ¿No ha llegado? Mira en el correo no deseado.';

  @override
  String get authBackToLogin => 'Volver a iniciar sesión';

  @override
  String get proDashboard => 'Panel';

  @override
  String get proBookings => 'Solicitudes';

  @override
  String get proServices => 'Servicios';

  @override
  String get proAvailability => 'Disponibilidad';

  @override
  String get proProfile => 'Perfil profesional';

  @override
  String get proEarnings => 'Ingresos';

  @override
  String get proReviews => 'Opiniones';

  @override
  String get proOnboardingTitle => 'Hazte profesional en Maalem';

  @override
  String get proOnboardingIntro => 'Cuéntanos lo esencial. El resto lo completas después, a tu ritmo.';

  @override
  String get proDisplayName => 'Nombre visible (tú o tu empresa)';

  @override
  String get proCity => 'Tu ciudad';

  @override
  String get proHeadline => 'Frase de presentación';

  @override
  String get proBio => 'Presentación';

  @override
  String get proCategories => 'Tus oficios';

  @override
  String get proDistricts => 'Barrios atendidos';

  @override
  String get proDistrictsHint => 'No marques nada si trabajas en toda la ciudad.';

  @override
  String get proYears => 'Años de experiencia';

  @override
  String get proLanguages => 'Idiomas hablados';

  @override
  String get proAcceptsConsultations => 'Ofrezco consultas (diagnóstico / presupuesto)';

  @override
  String get proConsultationPrice => 'Precio de la consulta (MAD, 0 = gratis)';

  @override
  String get proConsultationMode => 'Tipo de consulta';

  @override
  String get proConsultationDuration => 'Duración de la consulta (minutos)';

  @override
  String get proBoth => 'En persona o a distancia';

  @override
  String get proCreate => 'Crear mi perfil';

  @override
  String get proStatusPending =>
      'El equipo de Maalem está revisando tu perfil. Mientras tanto, prepara tus servicios y tu horario.';

  @override
  String get proStatusApproved => 'Tu perfil está publicado.';

  @override
  String get proStatusSuspended => 'Tu perfil está suspendido. Contacta con soporte.';

  @override
  String get proStatusRejected =>
      'Tu perfil no ha sido aprobado. Corrige lo que indica el mensaje del equipo y envíalo de nuevo.';

  @override
  String get proPendingRequests => 'Nuevas solicitudes';

  @override
  String get proAwaitingPayment => 'Pendientes de pago';

  @override
  String get proUpcoming => 'Próximas';

  @override
  String get proCompleted => 'Terminadas';

  @override
  String get proOpenDisputes => 'Disputas';

  @override
  String get proChecklist => 'Completa tu perfil';

  @override
  String get proCheckBio => 'Añadir una presentación';

  @override
  String get proCheckAvatar => 'Añadir una foto';

  @override
  String get proCheckServices => 'Añadir al menos un servicio';

  @override
  String get proCheckAvailability => 'Definir tu horario';

  @override
  String get proCheckPortfolio => 'Mostrar tus trabajos';

  @override
  String get proCheckPayoutAccount => 'Añadir tu RIB para cobrar';

  @override
  String get proHeld => 'Retenidos (trabajos en curso)';

  @override
  String get proAvailable => 'Disponibles';

  @override
  String get proPayoutPending => 'Transferencia solicitada';

  @override
  String get proPaidOut => 'Pagados';

  @override
  String get proRequestPayout => 'Solicitar una transferencia';

  @override
  String proPayoutMin(String amount) {
    return 'Importe mínimo: $amount';
  }

  @override
  String get proPayouts => 'Transferencias';

  @override
  String get proEarningsList => 'Detalle por reserva';

  @override
  String get proCommission => 'Comisión';

  @override
  String get proNet => 'Neto para ti';

  @override
  String get proPayoutAccount => 'Cuenta bancaria';

  @override
  String get proAccountHolder => 'Titular de la cuenta';

  @override
  String get proRib => 'RIB (24 dígitos)';

  @override
  String proRibSaved(String last4) {
    return 'RIB guardado que termina en $last4';
  }

  @override
  String get proAddService => 'Añadir un servicio';

  @override
  String get proServiceTitle => 'Título';

  @override
  String get proServiceDescription => 'Descripción';

  @override
  String get proPricingUnit => 'Tarifa';

  @override
  String get proPrice => 'Precio (MAD)';

  @override
  String get proDuration => 'Duración estimada (minutos)';

  @override
  String get proActive => 'Visible';

  @override
  String get proHidden => 'Oculto';

  @override
  String get proWeeklyHours => 'Horario semanal';

  @override
  String get proHoursHint => 'Indica tus horas de trabajo. Los clientes solo pueden reservar dentro de ellas.';

  @override
  String get proAddPeriod => 'Añadir una franja';

  @override
  String get proTimeOff => 'Ausencias y vacaciones';

  @override
  String get proAddTimeOff => 'Bloquear un periodo';

  @override
  String get proStart => 'Inicio';

  @override
  String get proEnd => 'Fin';

  @override
  String get proReason => 'Motivo';

  @override
  String get proAvatar => 'Foto de perfil';

  @override
  String get proPortfolio => 'Trabajos realizados';

  @override
  String get proAddPhoto => 'Añadir una foto';

  @override
  String get proCaption => 'Pie de foto';

  @override
  String get proAccept => 'Aceptar';

  @override
  String get proAcceptPrice => 'Tu precio (MAD)';

  @override
  String get proAcceptNote => 'Mensaje para el cliente (opcional)';

  @override
  String get proDecline => 'Rechazar';

  @override
  String get proDeclineReason => 'Motivo del rechazo';

  @override
  String get proStartJob => 'Empezar el trabajo';

  @override
  String get proCompleteJob => 'Marcar como terminado';

  @override
  String get proCompleteNote => 'Informe (opcional)';

  @override
  String get proSendQuote => 'Enviar un presupuesto';

  @override
  String get proQuoteTitle => 'Trabajos propuestos';

  @override
  String get proQuoteAmount => 'Importe (MAD)';

  @override
  String get proQuoteDuration => 'Duración estimada (minutos)';

  @override
  String get proQuoteValidity => 'Validez (días)';

  @override
  String get proCustomer => 'Cliente';

  @override
  String get proAddressHidden => 'Dirección visible tras aceptar';

  @override
  String get proReply => 'Responder';

  @override
  String get proReplyPlaceholder => 'Tu respuesta pública…';

  @override
  String get languageNamesAr => 'Árabe / dariya';

  @override
  String get languageNamesFr => 'Francés';

  @override
  String get languageNamesEs => 'Español';

  @override
  String get languageNamesEn => 'Inglés';

  @override
  String get languageNamesZgh => 'Amazig';

  @override
  String get earningStatusHeld => 'Retenido';

  @override
  String get earningStatusAvailable => 'Disponible';

  @override
  String get earningStatusPaidOut => 'Pagado';

  @override
  String get earningStatusReversed => 'Anulado (reembolsado)';

  @override
  String get payoutStatusRequested => 'Solicitada';

  @override
  String get payoutStatusPaid => 'Hecha';

  @override
  String get payoutStatusRejected => 'Rechazada';

  @override
  String get providerStatusPending => 'Por validar';

  @override
  String get providerStatusApproved => 'Publicado';

  @override
  String get providerStatusSuspended => 'Suspendido';

  @override
  String get providerStatusRejected => 'Rechazado';

  @override
  String get proAreaViewPublic => 'Ver mi perfil público';

  @override
  String get proAreaRating => 'Valoración media';

  @override
  String get proAreaNoServices => 'Todavía no hay servicios.';

  @override
  String get proAreaNoTimeOff => 'No hay ausencias previstas.';

  @override
  String get proAreaNoReviews => 'Todavía no hay opiniones.';

  @override
  String get proAreaNoEarnings => 'Todavía no hay ingresos.';

  @override
  String get proAreaNoPayouts => 'No hay transferencias.';

  @override
  String get proAreaPayoutRequested => 'Transferencia solicitada. Se tramitará en 2 días laborables.';

  @override
  String get proAreaPayoutAccountMissing => 'Añade tu RIB en tu perfil para recibir las transferencias.';

  @override
  String get proAreaDay => 'Día';

  @override
  String get proAreaPeriods => 'Franjas';

  @override
  String get proAreaClosedDay => 'Descanso';

  @override
  String get proAreaSave => 'Guardar el horario';

  @override
  String get proAreaRemove => 'Quitar';

  @override
  String get proAreaDeletePhoto => 'Eliminar la foto';

  @override
  String get proAreaChangeAvatar => 'Cambiar la foto';

  @override
  String get proAreaUploadHint => 'JPEG, PNG o WebP, 5 MB como máximo.';

  @override
  String get proAreaGross => 'Importe';

  @override
  String proAreaRepliedOn(String date) {
    return 'Respuesta publicada el $date';
  }

  @override
  String get proAreaFilterPending => 'Por atender';

  @override
  String get proAreaConsultation => 'Consultas';

  @override
  String get proAreaMinutesShort => 'min';

  @override
  String get weekdays0 => 'Lunes';

  @override
  String get weekdays1 => 'Martes';

  @override
  String get weekdays2 => 'Miércoles';

  @override
  String get weekdays3 => 'Jueves';

  @override
  String get weekdays4 => 'Viernes';

  @override
  String get weekdays5 => 'Sábado';

  @override
  String get weekdays6 => 'Domingo';

  @override
  String get errorsGeneric => 'Se ha producido un error. Inténtalo de nuevo.';

  @override
  String get errorsNotFound => 'No encontrado.';

  @override
  String get errorsForbidden => 'Acceso denegado.';

  @override
  String get errorsNotAuthenticated => 'Inicia sesión para continuar.';

  @override
  String get errorsValidationError => 'Algunos campos no son válidos.';

  @override
  String get errorsInvalidCredentials => 'Correo electrónico o contraseña incorrectos.';

  @override
  String get errorsEmailTaken => 'Ya existe una cuenta con este correo electrónico.';

  @override
  String get errorsWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get errorsSlotUnavailable => 'Esta hora ya no está disponible. Elige otra.';

  @override
  String get errorsDistrictNotServed => 'Este profesional no trabaja en este barrio.';

  @override
  String get errorsProviderUnavailable => 'Este profesional no acepta reservas por el momento.';

  @override
  String get errorsCannotBookYourself => 'No puedes reservar tus propios servicios.';

  @override
  String get errorsAmountRequired => 'Indica un precio para aceptar esta solicitud.';

  @override
  String get errorsTooEarly => 'Todavía es pronto para esta acción.';

  @override
  String get errorsInvalidState => 'Esta acción ya no es posible.';

  @override
  String get errorsPayoutBelowMinimum => 'El importe disponible es inferior a la transferencia mínima.';

  @override
  String get errorsPayoutAccountMissing => 'Añade tu RIB antes de solicitar una transferencia.';

  @override
  String get errorsInvalidRib => 'Un RIB marroquí tiene 24 dígitos.';

  @override
  String get errorsConsultationPriceTooHigh => 'El precio de la consulta es demasiado alto para estos oficios.';

  @override
  String get errorsDisputeWindowClosed => 'El plazo para informar de un problema ha terminado.';

  @override
  String get errorsAlreadyReviewed => 'Ya has dejado una opinión.';

  @override
  String get errorsInvalidImage => 'Imagen no válida (JPEG, PNG o WebP, 5 MB máx.).';

  @override
  String get errorsImageTooLarge => 'Imagen demasiado pesada (5 MB máx.).';

  @override
  String get errorsTooManyRequests => 'Demasiados intentos. Espera un momento.';

  @override
  String get errorsInvalidAvailability => 'Franjas horarias no válidas o que se solapan.';

  @override
  String get errorsCategoryNotInProfile => 'Añade primero este oficio a tu perfil.';

  @override
  String get errorsUnknownCity => 'Esta ciudad todavía no está disponible.';

  @override
  String get errorsUnknownDistrict => 'Uno de los barrios no pertenece a esta ciudad.';

  @override
  String get appName => 'Maalem';

  @override
  String get appRetry => 'Reintentar';

  @override
  String get appRequired => 'Campo obligatorio';

  @override
  String get appTooShort => 'Demasiado corto';

  @override
  String get appSignInToBook => 'Inicia sesión para ver y seguir tus reservas.';

  @override
  String get appSignInToMessage => 'Inicia sesión para hablar con los profesionales.';

  @override
  String get appSignInToAccount => 'Inicia sesión para gestionar tu cuenta.';

  @override
  String get appTabExplore => 'Explorar';

  @override
  String get appTabPro => 'Área profesional';

  @override
  String get appTabAccount => 'Cuenta';

  @override
  String get appUnsavedChanges => '¿Salir sin guardar?';

  @override
  String get appDiscard => 'Salir';

  @override
  String get errorsNetwork => 'No se puede conectar con Maalem. Comprueba tu conexión.';

  @override
  String get authRoleCustomer => 'Busco un profesional';

  @override
  String get authRoleCustomerText => 'Reservar y pagar en línea';

  @override
  String get authRoleProvider => 'Soy profesional';

  @override
  String get authRoleProviderText => 'Recibir solicitudes';

  @override
  String get authCity => 'Tu ciudad';

  @override
  String get proStep1 => 'Tu oficio';

  @override
  String get proStep1Text => 'Un minuto para empezar.';

  @override
  String get proStep2 => 'Servicios y horario';

  @override
  String get proStep2Text => 'Tus precios, días y fotos.';

  @override
  String get proStep3 => 'Publicación';

  @override
  String get proStep3Text => 'Nuestro equipo revisa y llegan las solicitudes.';

  @override
  String get proHeadlineExample => 'Ej.: fontanero en Casablanca desde hace 10 años';

  @override
  String get proCorrectProfile => 'Corregir mi perfil';

  @override
  String get proSendAgain => 'Enviarlo de nuevo';

  @override
  String proStepsDone(int done, int all) {
    return '$done de $all';
  }

  @override
  String get proNoRequests => 'No hay solicitudes nuevas. Llegan aquí y como notificación.';

  @override
  String get errorsAccountSuspended => 'Esta cuenta está suspendida. Contacta con soporte para saber más.';

  @override
  String get appTabHome => 'Inicio';

  @override
  String get appWelcome => '¿Qué te trae por aquí?';

  @override
  String get appHaveAccount => 'Ya tengo una cuenta';

  @override
  String get appChangeLater => 'Podrás cambiarlo más tarde, en tu cuenta.';

  @override
  String get appSeeAsCustomerText => 'Ver la app como cliente.';

  @override
  String get appBackToProText => 'Solicitudes, horarios e ingresos.';

  @override
  String get appShowPassword => 'Mostrar la contraseña';

  @override
  String get appHidePassword => 'Ocultar la contraseña';
}
