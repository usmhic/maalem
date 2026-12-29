// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navSearch => 'Trouver un pro';

  @override
  String get navBookings => 'Réservations';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navAccount => 'Mon compte';

  @override
  String get navPro => 'Espace pro';

  @override
  String get navStaff => 'Back-office';

  @override
  String get navLogin => 'Connexion';

  @override
  String get navRegister => 'Inscription';

  @override
  String get navLogout => 'Déconnexion';

  @override
  String get navLanguage => 'Langue';

  @override
  String get navMenu => 'Menu';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonSend => 'Envoyer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get commonFrom => 'À partir de';

  @override
  String get commonFree => 'Gratuit';

  @override
  String get commonVerified => 'Vérifié';

  @override
  String commonReviews(int n) {
    return '$n avis';
  }

  @override
  String commonJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n interventions', one: '$n intervention');
    return '$_temp0';
  }

  @override
  String commonYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans d’expérience',
      one: '$n an d’expérience',
    );
    return '$_temp0';
  }

  @override
  String commonMinutes(int n) {
    return '$n min';
  }

  @override
  String get commonOptional => 'facultatif';

  @override
  String get commonSaved => 'Enregistré.';

  @override
  String get commonNone => 'Aucun';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonStatus => 'Statut';

  @override
  String get commonDate => 'Date';

  @override
  String get commonPrevious => 'Précédent';

  @override
  String get commonNext => 'Suivant';

  @override
  String commonPage(int n) {
    return 'Page $n';
  }

  @override
  String get unitsFixed => 'prix fixe';

  @override
  String get unitsHourly => '/ heure';

  @override
  String get unitsPerSqm => '/ m²';

  @override
  String get unitsOnQuote => 'sur devis';

  @override
  String get statusPending => 'En attente du pro';

  @override
  String get statusAwaitingPayment => 'À payer';

  @override
  String get statusConfirmed => 'Confirmée';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusCompleted => 'Terminée';

  @override
  String get statusDisputed => 'Litige en cours';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get statusDeclined => 'Refusée';

  @override
  String get statusExpired => 'Expirée';

  @override
  String get statusRefunded => 'Remboursée';

  @override
  String get kindService => 'Intervention';

  @override
  String get kindConsultation => 'Consultation';

  @override
  String get homeTitle => 'Des pros de confiance, près de chez vous';

  @override
  String get homeSubtitle =>
      'Plombiers, électriciens, peintres, techniciens… partout au Maroc. Comparez, réservez et payez en toute sécurité.';

  @override
  String get homeSearchPlaceholder => 'Ex. fuite d’eau, climatiseur, peinture…';

  @override
  String get homeSearchButton => 'Rechercher';

  @override
  String get homeCities => 'Maalem dans votre ville';

  @override
  String get homeCategories => 'Services populaires';

  @override
  String get homeTopPros => 'Pros recommandés';

  @override
  String get homeHow => 'Comment ça marche';

  @override
  String get homeStep1 => 'Décrivez votre besoin';

  @override
  String get homeStep1Text => 'Choisissez un service ou demandez une consultation à petit prix pour un diagnostic.';

  @override
  String get homeStep2 => 'Choisissez un pro';

  @override
  String get homeStep2Text => 'Comparez les avis, les prix et les disponibilités des professionnels de votre quartier.';

  @override
  String get homeStep3 => 'Payez en sécurité';

  @override
  String get homeStep3Text => 'Le prix total est affiché avant paiement. Le pro est payé une fois le travail terminé.';

  @override
  String get homeBecomePro => 'Vous êtes artisan ou technicien ?';

  @override
  String get homeBecomeProText =>
      'Créez votre profil gratuitement, fixez vos prix et recevez des demandes de clients dans votre ville.';

  @override
  String get homeBecomeProCta => 'Devenir pro sur Maalem';

  @override
  String get searchTitle => 'Trouver un professionnel';

  @override
  String get searchCategory => 'Service';

  @override
  String get searchCity => 'Ville';

  @override
  String get searchAllCities => 'Tout le Maroc';

  @override
  String get searchAllCategories => 'Tous les services';

  @override
  String get searchDistrict => 'Quartier';

  @override
  String get searchAllDistricts => 'Toute la ville';

  @override
  String get searchKeywords => 'Mots-clés';

  @override
  String get searchSort => 'Trier par';

  @override
  String get searchSortRecommended => 'Recommandés';

  @override
  String get searchSortRating => 'Mieux notés';

  @override
  String get searchSortPrice => 'Prix le plus bas';

  @override
  String get searchSortReviews => 'Plus d’avis';

  @override
  String get searchSortNewest => 'Nouveaux';

  @override
  String get searchMinRating => 'Note minimale';

  @override
  String get searchMaxPrice => 'Prix max (MAD)';

  @override
  String get searchAvailableOn => 'Disponible le';

  @override
  String get searchConsultations => 'Propose des consultations';

  @override
  String get searchVerified => 'Identité vérifiée';

  @override
  String get searchApply => 'Filtrer';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n professionnels', one: '$n professionnel');
    return '$_temp0';
  }

  @override
  String get searchEmpty => 'Aucun professionnel ne correspond à ces critères pour le moment.';

  @override
  String get providerAbout => 'À propos';

  @override
  String get providerServices => 'Services et tarifs';

  @override
  String get providerPortfolio => 'Réalisations';

  @override
  String get providerReviews => 'Avis clients';

  @override
  String get providerHours => 'Horaires';

  @override
  String get providerDistricts => 'Zones d’intervention';

  @override
  String get providerWholeCity => 'Toute la ville';

  @override
  String get providerBook => 'Réserver';

  @override
  String get providerConsult => 'Demander une consultation';

  @override
  String providerConsultationPrice(String price) {
    return 'Consultation : $price';
  }

  @override
  String get providerConsultationHint => 'Le pro évalue votre problème et vous envoie un devis avant les travaux.';

  @override
  String get providerMessage => 'Envoyer un message';

  @override
  String get providerMessagePlaceholder => 'Bonjour, je voudrais savoir si…';

  @override
  String providerMemberSince(String date) {
    return 'Membre depuis $date';
  }

  @override
  String get providerLanguages => 'Langues';

  @override
  String get providerNoReviews => 'Pas encore d’avis.';

  @override
  String get providerReplyFrom => 'Réponse du pro';

  @override
  String get providerClosed => 'Fermé';

  @override
  String bookTitle(String name) {
    return 'Réserver $name';
  }

  @override
  String bookConsultationTitle(String name) {
    return 'Consultation avec $name';
  }

  @override
  String get bookService => 'Service';

  @override
  String get bookCategory => 'Domaine';

  @override
  String get bookQuantityHours => 'Nombre d’heures';

  @override
  String get bookQuantitySqm => 'Surface (m²)';

  @override
  String get bookSlot => 'Choisissez un créneau';

  @override
  String get bookNoSlots => 'Aucun créneau libre ces jours-ci.';

  @override
  String get bookEarlier => 'Jours précédents';

  @override
  String get bookLater => 'Jours suivants';

  @override
  String get bookDistrict => 'Quartier';

  @override
  String get bookAddress => 'Adresse';

  @override
  String get bookAddressDetails => 'Complément (étage, repère…)';

  @override
  String get bookAddressPrivacy => 'Votre adresse exacte n’est communiquée au pro qu’après acceptation.';

  @override
  String get bookDescription => 'Décrivez le problème';

  @override
  String get bookDescriptionHint => 'Plus votre description est précise, plus le pro peut vous répondre rapidement.';

  @override
  String get bookMode => 'Type de consultation';

  @override
  String get bookOnSite => 'Sur place';

  @override
  String get bookRemote => 'Par téléphone / vidéo';

  @override
  String get bookSummary => 'Récapitulatif';

  @override
  String get bookPrice => 'Prix du professionnel';

  @override
  String get bookFee => 'Frais de service';

  @override
  String get bookOnQuote => 'Prix sur devis';

  @override
  String get bookOnQuoteHint =>
      'Le pro vous proposera un prix en acceptant la demande. Vous payez seulement si vous êtes d’accord.';

  @override
  String bookFreeCancellation(int h) {
    return 'Annulation gratuite jusqu’à $h h avant le rendez-vous.';
  }

  @override
  String get bookPayLater => 'Vous ne payez qu’après acceptation par le pro.';

  @override
  String get bookSubmit => 'Envoyer la demande';

  @override
  String get bookLoginRequired => 'Connectez-vous pour réserver.';

  @override
  String get bookPickSlot => 'Choisissez un créneau.';

  @override
  String get bookingsTitle => 'Mes réservations';

  @override
  String get bookingsActive => 'En cours';

  @override
  String get bookingsPast => 'Historique';

  @override
  String get bookingsEmpty => 'Aucune réservation pour le moment.';

  @override
  String bookingsWith(String name) {
    return 'avec $name';
  }

  @override
  String get bookingsReference => 'Référence';

  @override
  String get bookingsWhen => 'Rendez-vous';

  @override
  String get bookingsWhere => 'Adresse';

  @override
  String get bookingsDescription => 'Votre demande';

  @override
  String get bookingsProviderNote => 'Message du pro';

  @override
  String get bookingsContact => 'Contact';

  @override
  String bookingsPay(String amount) {
    return 'Payer $amount';
  }

  @override
  String bookingsExpiresAt(String date) {
    return 'À faire avant le $date';
  }

  @override
  String get bookingsCancel => 'Annuler la réservation';

  @override
  String get bookingsCancelReason => 'Motif (facultatif)';

  @override
  String get bookingsCancelWarning => 'Selon les conditions d’annulation, des frais peuvent s’appliquer.';

  @override
  String get bookingsReview => 'Laisser un avis';

  @override
  String get bookingsRating => 'Note';

  @override
  String get bookingsComment => 'Commentaire';

  @override
  String get bookingsSendReview => 'Publier l’avis';

  @override
  String get bookingsConfirmCompletion => 'Confirmer que le travail est terminé';

  @override
  String get bookingsConfirmCompletionHint =>
      'Le paiement est alors versé au professionnel. Sans confirmation ni litige, il l’est automatiquement après le délai de réclamation.';

  @override
  String get bookingsDispute => 'Signaler un problème';

  @override
  String get bookingsDisputeReason => 'Motif';

  @override
  String get bookingsDisputeDescription => 'Expliquez ce qui s’est passé';

  @override
  String get bookingsOpenDispute => 'Ouvrir un litige';

  @override
  String get bookingsViewDispute => 'Voir le litige';

  @override
  String get bookingsQuotes => 'Devis';

  @override
  String bookingsQuoteFrom(String title) {
    return 'Devis : $title';
  }

  @override
  String bookingsValidUntil(String date) {
    return 'Valable jusqu’au $date';
  }

  @override
  String get bookingsAcceptQuote => 'Accepter et réserver';

  @override
  String get bookingsDeclineQuote => 'Refuser';

  @override
  String get bookingsChooseDate => 'Date et heure souhaitées';

  @override
  String get bookingsFollowUp => 'Intervention suite à la consultation';

  @override
  String bookingsFromConsultation(String ref) {
    return 'Suite à la consultation $ref';
  }

  @override
  String get bookingsHistory => 'Historique';

  @override
  String get bookingsPaymentSuccess => 'Paiement reçu. Votre réservation est confirmée.';

  @override
  String get bookingsPaymentFailed => 'Le paiement n’a pas abouti. Vous pouvez réessayer.';

  @override
  String get bookingsPaymentPending => 'Paiement en cours de vérification…';

  @override
  String get bookingsMessage => 'Écrire au pro';

  @override
  String bookingsRefunded(String amount) {
    return 'Remboursé : $amount';
  }

  @override
  String get disputeReasonsNoShow => 'Le pro n’est pas venu';

  @override
  String get disputeReasonsPoorQuality => 'Travail mal fait';

  @override
  String get disputeReasonsIncomplete => 'Travail inachevé';

  @override
  String get disputeReasonsDamage => 'Dégâts causés';

  @override
  String get disputeReasonsOvercharge => 'Demande de paiement supplémentaire';

  @override
  String get disputeReasonsCustomerIssue => 'Problème avec le client';

  @override
  String get disputeReasonsOther => 'Autre';

  @override
  String disputesTitle(String ref) {
    return 'Litige · $ref';
  }

  @override
  String get disputesOpen => 'Ouvert';

  @override
  String get disputesUnderReview => 'En cours d’examen';

  @override
  String get disputesResolved => 'Résolu';

  @override
  String get disputesResolution => 'Décision';

  @override
  String get disputesFullRefund => 'Remboursement total';

  @override
  String get disputesPartialRefund => 'Remboursement partiel';

  @override
  String get disputesRelease => 'Paiement versé au professionnel';

  @override
  String get disputesTeam => 'Équipe Maalem';

  @override
  String get disputesAddMessage => 'Ajouter un message ou une précision';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'Aucune conversation.';

  @override
  String get messagesPlaceholder => 'Votre message…';

  @override
  String get messagesYou => 'Vous';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Aucune notification.';

  @override
  String get notificationsMarkAll => 'Tout marquer comme lu';

  @override
  String get accountTitle => 'Mon compte';

  @override
  String get accountProfile => 'Profil';

  @override
  String get accountFullName => 'Nom complet';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPhone => 'Téléphone';

  @override
  String get accountLanguage => 'Langue';

  @override
  String get accountPassword => 'Mot de passe';

  @override
  String get accountCurrentPassword => 'Mot de passe actuel';

  @override
  String get accountNewPassword => 'Nouveau mot de passe';

  @override
  String get accountChangePassword => 'Changer le mot de passe';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié. Reconnectez-vous sur vos autres appareils.';

  @override
  String get accountPayments => 'Mes paiements';

  @override
  String get accountReviews => 'Mes avis';

  @override
  String get accountLogoutAll => 'Se déconnecter de tous les appareils';

  @override
  String get accountDanger => 'Zone sensible';

  @override
  String get accountDeleteAccount => 'Supprimer mon compte';

  @override
  String get accountDeleteHint =>
      'Vos données personnelles seront anonymisées. Les réservations en cours doivent être terminées.';

  @override
  String get authLoginTitle => 'Connexion';

  @override
  String get authRegisterTitle => 'Créer un compte';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authPasswordHint => '8 caractères minimum, évitez les mots de passe courants.';

  @override
  String get authFullName => 'Nom et prénom';

  @override
  String get authPhone => 'Téléphone (06…)';

  @override
  String get authLogin => 'Se connecter';

  @override
  String get authRegister => 'Créer mon compte';

  @override
  String get authNoAccount => 'Pas encore de compte ?';

  @override
  String get authHaveAccount => 'Déjà inscrit ?';

  @override
  String get authTerms => 'En créant un compte, vous acceptez les conditions d’utilisation de Maalem.';

  @override
  String get authForgot => 'Mot de passe oublié ?';

  @override
  String get authForgotTitle => 'Mot de passe oublié';

  @override
  String get authForgotIntro =>
      'Indiquez l’e-mail de votre compte. Nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get authSendLink => 'Envoyer le lien';

  @override
  String authLinkSent(String email) {
    return 'Si un compte utilise $email, un lien vient d’être envoyé à cette adresse.';
  }

  @override
  String get authLinkSentHint => 'Il est valable une heure. Rien reçu ? Regardez dans les courriers indésirables.';

  @override
  String get authBackToLogin => 'Retour à la connexion';

  @override
  String get proDashboard => 'Tableau de bord';

  @override
  String get proBookings => 'Demandes';

  @override
  String get proServices => 'Services';

  @override
  String get proAvailability => 'Disponibilités';

  @override
  String get proProfile => 'Profil pro';

  @override
  String get proEarnings => 'Revenus';

  @override
  String get proReviews => 'Avis';

  @override
  String get proOnboardingTitle => 'Devenir professionnel sur Maalem';

  @override
  String get proOnboardingIntro => 'Dites-nous l’essentiel. Le reste se complète ensuite, à votre rythme.';

  @override
  String get proDisplayName => 'Nom affiché (vous ou votre entreprise)';

  @override
  String get proCity => 'Votre ville';

  @override
  String get proHeadline => 'Accroche';

  @override
  String get proBio => 'Présentation';

  @override
  String get proCategories => 'Vos métiers';

  @override
  String get proDistricts => 'Quartiers desservis';

  @override
  String get proDistrictsHint => 'Ne cochez rien si vous intervenez dans toute la ville.';

  @override
  String get proYears => 'Années d’expérience';

  @override
  String get proLanguages => 'Langues parlées';

  @override
  String get proAcceptsConsultations => 'Je propose des consultations (diagnostic / devis)';

  @override
  String get proConsultationPrice => 'Prix de la consultation (MAD, 0 = gratuite)';

  @override
  String get proConsultationMode => 'Mode de consultation';

  @override
  String get proConsultationDuration => 'Durée de la consultation (minutes)';

  @override
  String get proBoth => 'Sur place ou à distance';

  @override
  String get proCreate => 'Créer mon profil';

  @override
  String get proStatusPending =>
      'Votre profil est en cours de vérification par l’équipe Maalem. Préparez vos services et vos horaires en attendant.';

  @override
  String get proStatusApproved => 'Votre profil est en ligne.';

  @override
  String get proStatusSuspended => 'Votre profil est suspendu. Contactez le support.';

  @override
  String get proStatusRejected =>
      'Votre profil n’a pas été validé. Corrigez ce que dit le message de l’équipe, puis renvoyez-le.';

  @override
  String get proPendingRequests => 'Nouvelles demandes';

  @override
  String get proAwaitingPayment => 'En attente de paiement';

  @override
  String get proUpcoming => 'À venir';

  @override
  String get proCompleted => 'Terminées';

  @override
  String get proOpenDisputes => 'Litiges';

  @override
  String get proChecklist => 'Complétez votre profil';

  @override
  String get proCheckBio => 'Ajouter une présentation';

  @override
  String get proCheckAvatar => 'Ajouter une photo';

  @override
  String get proCheckServices => 'Ajouter au moins un service';

  @override
  String get proCheckAvailability => 'Définir vos horaires';

  @override
  String get proCheckPortfolio => 'Montrer vos réalisations';

  @override
  String get proCheckPayoutAccount => 'Renseigner votre RIB pour être payé';

  @override
  String get proHeld => 'Bloqués (travaux en cours)';

  @override
  String get proAvailable => 'Disponibles';

  @override
  String get proPayoutPending => 'Virement demandé';

  @override
  String get proPaidOut => 'Versés';

  @override
  String get proRequestPayout => 'Demander un virement';

  @override
  String proPayoutMin(String amount) {
    return 'Montant minimum : $amount';
  }

  @override
  String get proPayouts => 'Virements';

  @override
  String get proEarningsList => 'Détail par réservation';

  @override
  String get proCommission => 'Commission';

  @override
  String get proNet => 'Net pour vous';

  @override
  String get proPayoutAccount => 'Compte bancaire';

  @override
  String get proAccountHolder => 'Titulaire du compte';

  @override
  String get proRib => 'RIB (24 chiffres)';

  @override
  String proRibSaved(String last4) {
    return 'RIB enregistré se terminant par $last4';
  }

  @override
  String get proAddService => 'Ajouter un service';

  @override
  String get proServiceTitle => 'Intitulé';

  @override
  String get proServiceDescription => 'Description';

  @override
  String get proPricingUnit => 'Tarification';

  @override
  String get proPrice => 'Prix (MAD)';

  @override
  String get proDuration => 'Durée estimée (minutes)';

  @override
  String get proActive => 'Visible';

  @override
  String get proHidden => 'Masqué';

  @override
  String get proWeeklyHours => 'Horaires hebdomadaires';

  @override
  String get proHoursHint => 'Indiquez vos plages de travail. Les clients ne peuvent réserver que sur ces créneaux.';

  @override
  String get proAddPeriod => 'Ajouter une plage';

  @override
  String get proTimeOff => 'Absences et congés';

  @override
  String get proAddTimeOff => 'Bloquer une période';

  @override
  String get proStart => 'Début';

  @override
  String get proEnd => 'Fin';

  @override
  String get proReason => 'Motif';

  @override
  String get proAvatar => 'Photo de profil';

  @override
  String get proPortfolio => 'Réalisations';

  @override
  String get proAddPhoto => 'Ajouter une photo';

  @override
  String get proCaption => 'Légende';

  @override
  String get proAccept => 'Accepter';

  @override
  String get proAcceptPrice => 'Votre prix (MAD)';

  @override
  String get proAcceptNote => 'Message au client (facultatif)';

  @override
  String get proDecline => 'Refuser';

  @override
  String get proDeclineReason => 'Motif du refus';

  @override
  String get proStartJob => 'Commencer l’intervention';

  @override
  String get proCompleteJob => 'Marquer comme terminée';

  @override
  String get proCompleteNote => 'Compte rendu (facultatif)';

  @override
  String get proSendQuote => 'Envoyer un devis';

  @override
  String get proQuoteTitle => 'Travaux proposés';

  @override
  String get proQuoteAmount => 'Montant (MAD)';

  @override
  String get proQuoteDuration => 'Durée estimée (minutes)';

  @override
  String get proQuoteValidity => 'Validité (jours)';

  @override
  String get proCustomer => 'Client';

  @override
  String get proAddressHidden => 'Adresse visible après acceptation';

  @override
  String get proReply => 'Répondre';

  @override
  String get proReplyPlaceholder => 'Votre réponse publique…';

  @override
  String get languageNamesAr => 'Arabe / Darija';

  @override
  String get languageNamesFr => 'Français';

  @override
  String get languageNamesEs => 'Espagnol';

  @override
  String get languageNamesEn => 'Anglais';

  @override
  String get languageNamesZgh => 'Amazigh';

  @override
  String get earningStatusHeld => 'Bloqué';

  @override
  String get earningStatusAvailable => 'Disponible';

  @override
  String get earningStatusPaidOut => 'Versé';

  @override
  String get earningStatusReversed => 'Annulé (remboursé)';

  @override
  String get payoutStatusRequested => 'Demandé';

  @override
  String get payoutStatusPaid => 'Effectué';

  @override
  String get payoutStatusRejected => 'Rejeté';

  @override
  String get providerStatusPending => 'À valider';

  @override
  String get providerStatusApproved => 'En ligne';

  @override
  String get providerStatusSuspended => 'Suspendu';

  @override
  String get providerStatusRejected => 'Refusé';

  @override
  String get proAreaViewPublic => 'Voir mon profil public';

  @override
  String get proAreaRating => 'Note moyenne';

  @override
  String get proAreaNoServices => 'Aucun service pour le moment.';

  @override
  String get proAreaNoTimeOff => 'Aucune absence prévue.';

  @override
  String get proAreaNoReviews => 'Aucun avis pour le moment.';

  @override
  String get proAreaNoEarnings => 'Aucun revenu pour le moment.';

  @override
  String get proAreaNoPayouts => 'Aucun virement.';

  @override
  String get proAreaPayoutRequested => 'Virement demandé. Il sera traité sous 2 jours ouvrés.';

  @override
  String get proAreaPayoutAccountMissing => 'Ajoutez votre RIB dans votre profil pour recevoir vos virements.';

  @override
  String get proAreaDay => 'Jour';

  @override
  String get proAreaPeriods => 'Plages';

  @override
  String get proAreaClosedDay => 'Repos';

  @override
  String get proAreaSave => 'Enregistrer les horaires';

  @override
  String get proAreaRemove => 'Retirer';

  @override
  String get proAreaDeletePhoto => 'Supprimer la photo';

  @override
  String get proAreaChangeAvatar => 'Changer la photo';

  @override
  String get proAreaUploadHint => 'JPEG, PNG ou WebP, 5 Mo maximum.';

  @override
  String get proAreaGross => 'Montant';

  @override
  String proAreaRepliedOn(String date) {
    return 'Réponse publiée le $date';
  }

  @override
  String get proAreaFilterPending => 'À traiter';

  @override
  String get proAreaConsultation => 'Consultations';

  @override
  String get proAreaMinutesShort => 'min';

  @override
  String get weekdays0 => 'Lundi';

  @override
  String get weekdays1 => 'Mardi';

  @override
  String get weekdays2 => 'Mercredi';

  @override
  String get weekdays3 => 'Jeudi';

  @override
  String get weekdays4 => 'Vendredi';

  @override
  String get weekdays5 => 'Samedi';

  @override
  String get weekdays6 => 'Dimanche';

  @override
  String get errorsGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get errorsNotFound => 'Introuvable.';

  @override
  String get errorsForbidden => 'Accès refusé.';

  @override
  String get errorsNotAuthenticated => 'Connectez-vous pour continuer.';

  @override
  String get errorsValidationError => 'Certains champs sont invalides.';

  @override
  String get errorsInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get errorsEmailTaken => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get errorsWeakPassword => 'Mot de passe trop faible.';

  @override
  String get errorsSlotUnavailable => 'Ce créneau n’est plus disponible. Choisissez-en un autre.';

  @override
  String get errorsDistrictNotServed => 'Ce professionnel n’intervient pas dans ce quartier.';

  @override
  String get errorsProviderUnavailable => 'Ce professionnel n’accepte pas de réservations pour le moment.';

  @override
  String get errorsCannotBookYourself => 'Vous ne pouvez pas réserver vos propres services.';

  @override
  String get errorsAmountRequired => 'Indiquez un prix pour accepter cette demande.';

  @override
  String get errorsTooEarly => 'Il est trop tôt pour cette action.';

  @override
  String get errorsInvalidState => 'Cette action n’est plus possible.';

  @override
  String get errorsPayoutBelowMinimum => 'Le montant disponible est inférieur au minimum de virement.';

  @override
  String get errorsPayoutAccountMissing => 'Ajoutez votre RIB avant de demander un virement.';

  @override
  String get errorsInvalidRib => 'Un RIB marocain comporte 24 chiffres.';

  @override
  String get errorsConsultationPriceTooHigh => 'Prix de consultation trop élevé pour ces métiers.';

  @override
  String get errorsDisputeWindowClosed => 'Le délai pour signaler un problème est dépassé.';

  @override
  String get errorsAlreadyReviewed => 'Vous avez déjà laissé un avis.';

  @override
  String get errorsInvalidImage => 'Image invalide (JPEG, PNG ou WebP, 5 Mo max).';

  @override
  String get errorsImageTooLarge => 'Image trop lourde (5 Mo max).';

  @override
  String get errorsTooManyRequests => 'Trop de tentatives. Patientez un moment.';

  @override
  String get errorsInvalidAvailability => 'Plages horaires invalides ou qui se chevauchent.';

  @override
  String get errorsCategoryNotInProfile => 'Ajoutez d’abord ce métier à votre profil.';

  @override
  String get errorsUnknownCity => 'Cette ville n’est pas encore disponible.';

  @override
  String get errorsUnknownDistrict => 'Un des quartiers n’existe pas dans cette ville.';

  @override
  String get appName => 'Maalem';

  @override
  String get appRetry => 'Réessayer';

  @override
  String get appRequired => 'Champ obligatoire';

  @override
  String get appTooShort => 'Trop court';

  @override
  String get appSignInToBook => 'Connectez-vous pour voir et suivre vos réservations.';

  @override
  String get appSignInToMessage => 'Connectez-vous pour échanger avec les professionnels.';

  @override
  String get appSignInToAccount => 'Connectez-vous pour gérer votre compte.';

  @override
  String get appTabExplore => 'Explorer';

  @override
  String get appTabPro => 'Espace pro';

  @override
  String get appTabAccount => 'Compte';

  @override
  String get appUnsavedChanges => 'Quitter sans enregistrer ?';

  @override
  String get appDiscard => 'Quitter';

  @override
  String get errorsNetwork => 'Impossible de joindre Maalem. Vérifiez votre connexion.';

  @override
  String get authRoleCustomer => 'Je cherche un pro';

  @override
  String get authRoleCustomerText => 'Réserver et payer en ligne';

  @override
  String get authRoleProvider => 'Je suis un pro';

  @override
  String get authRoleProviderText => 'Recevoir des demandes';

  @override
  String get authCity => 'Votre ville';

  @override
  String get proStep1 => 'Votre métier';

  @override
  String get proStep1Text => 'Une minute pour commencer.';

  @override
  String get proStep2 => 'Services et horaires';

  @override
  String get proStep2Text => 'Vos prix, vos jours, vos photos.';

  @override
  String get proStep3 => 'Mise en ligne';

  @override
  String get proStep3Text => 'Notre équipe vérifie, puis les demandes arrivent.';

  @override
  String get proHeadlineExample => 'Ex. : plombier à Casablanca depuis 10 ans';

  @override
  String get proCorrectProfile => 'Corriger mon profil';

  @override
  String get proSendAgain => 'Renvoyer pour validation';

  @override
  String proStepsDone(int done, int all) {
    return '$done sur $all';
  }

  @override
  String get proNoRequests => 'Aucune nouvelle demande. Elles arrivent ici et par notification.';

  @override
  String get errorsAccountSuspended => 'Ce compte est suspendu. Écrivez au support pour en savoir plus.';

  @override
  String get appTabHome => 'Accueil';

  @override
  String get appWelcome => 'Qu’est-ce qui vous amène ?';

  @override
  String get appHaveAccount => 'J’ai déjà un compte';

  @override
  String get appChangeLater => 'Vous pourrez changer plus tard, dans votre compte.';

  @override
  String get appSeeAsCustomerText => 'Voir l’app comme un client.';

  @override
  String get appBackToProText => 'Demandes, horaires et revenus.';

  @override
  String get appShowPassword => 'Afficher le mot de passe';

  @override
  String get appHidePassword => 'Masquer le mot de passe';
}
