import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en'), Locale('es'), Locale('fr')];

  /// No description provided for @navSearch.
  ///
  /// In fr, this message translates to:
  /// **'Trouver un pro'**
  String get navSearch;

  /// No description provided for @navBookings.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get navBookings;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navAccount.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get navAccount;

  /// No description provided for @navPro.
  ///
  /// In fr, this message translates to:
  /// **'Espace pro'**
  String get navPro;

  /// No description provided for @navStaff.
  ///
  /// In fr, this message translates to:
  /// **'Back-office'**
  String get navStaff;

  /// No description provided for @navLogin.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get navLogin;

  /// No description provided for @navRegister.
  ///
  /// In fr, this message translates to:
  /// **'Inscription'**
  String get navRegister;

  /// No description provided for @navLogout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get navLogout;

  /// No description provided for @navLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get navLanguage;

  /// No description provided for @navMenu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get commonSend;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get commonAdd;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get commonSeeAll;

  /// No description provided for @commonFrom.
  ///
  /// In fr, this message translates to:
  /// **'À partir de'**
  String get commonFrom;

  /// No description provided for @commonFree.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit'**
  String get commonFree;

  /// No description provided for @commonVerified.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié'**
  String get commonVerified;

  /// No description provided for @commonReviews.
  ///
  /// In fr, this message translates to:
  /// **'{n} avis'**
  String commonReviews(int n);

  /// No description provided for @commonJobs.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, one{{n} intervention} other{{n} interventions}}'**
  String commonJobs(int n);

  /// No description provided for @commonYears.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, one{{n} an d’expérience} other{{n} ans d’expérience}}'**
  String commonYears(int n);

  /// No description provided for @commonMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{n} min'**
  String commonMinutes(int n);

  /// No description provided for @commonOptional.
  ///
  /// In fr, this message translates to:
  /// **'facultatif'**
  String get commonOptional;

  /// No description provided for @commonSaved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré.'**
  String get commonSaved;

  /// No description provided for @commonNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get commonNone;

  /// No description provided for @commonTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get commonStatus;

  /// No description provided for @commonDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get commonPrevious;

  /// No description provided for @commonNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get commonNext;

  /// No description provided for @commonPage.
  ///
  /// In fr, this message translates to:
  /// **'Page {n}'**
  String commonPage(int n);

  /// No description provided for @unitsFixed.
  ///
  /// In fr, this message translates to:
  /// **'prix fixe'**
  String get unitsFixed;

  /// No description provided for @unitsHourly.
  ///
  /// In fr, this message translates to:
  /// **'/ heure'**
  String get unitsHourly;

  /// No description provided for @unitsPerSqm.
  ///
  /// In fr, this message translates to:
  /// **'/ m²'**
  String get unitsPerSqm;

  /// No description provided for @unitsOnQuote.
  ///
  /// In fr, this message translates to:
  /// **'sur devis'**
  String get unitsOnQuote;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente du pro'**
  String get statusPending;

  /// No description provided for @statusAwaitingPayment.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get statusAwaitingPayment;

  /// No description provided for @statusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get statusConfirmed;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get statusCompleted;

  /// No description provided for @statusDisputed.
  ///
  /// In fr, this message translates to:
  /// **'Litige en cours'**
  String get statusDisputed;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @statusDeclined.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get statusDeclined;

  /// No description provided for @statusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get statusExpired;

  /// No description provided for @statusRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursée'**
  String get statusRefunded;

  /// No description provided for @kindService.
  ///
  /// In fr, this message translates to:
  /// **'Intervention'**
  String get kindService;

  /// No description provided for @kindConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Consultation'**
  String get kindConsultation;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Des pros de confiance, près de chez vous'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Plombiers, électriciens, peintres, techniciens… partout au Maroc. Comparez, réservez et payez en toute sécurité.'**
  String get homeSubtitle;

  /// No description provided for @homeSearchPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Ex. fuite d’eau, climatiseur, peinture…'**
  String get homeSearchPlaceholder;

  /// No description provided for @homeSearchButton.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get homeSearchButton;

  /// No description provided for @homeCities.
  ///
  /// In fr, this message translates to:
  /// **'Maalem dans votre ville'**
  String get homeCities;

  /// No description provided for @homeCategories.
  ///
  /// In fr, this message translates to:
  /// **'Services populaires'**
  String get homeCategories;

  /// No description provided for @homeTopPros.
  ///
  /// In fr, this message translates to:
  /// **'Pros recommandés'**
  String get homeTopPros;

  /// No description provided for @homeHow.
  ///
  /// In fr, this message translates to:
  /// **'Comment ça marche'**
  String get homeHow;

  /// No description provided for @homeStep1.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre besoin'**
  String get homeStep1;

  /// No description provided for @homeStep1Text.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un service ou demandez une consultation à petit prix pour un diagnostic.'**
  String get homeStep1Text;

  /// No description provided for @homeStep2.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un pro'**
  String get homeStep2;

  /// No description provided for @homeStep2Text.
  ///
  /// In fr, this message translates to:
  /// **'Comparez les avis, les prix et les disponibilités des professionnels de votre quartier.'**
  String get homeStep2Text;

  /// No description provided for @homeStep3.
  ///
  /// In fr, this message translates to:
  /// **'Payez en sécurité'**
  String get homeStep3;

  /// No description provided for @homeStep3Text.
  ///
  /// In fr, this message translates to:
  /// **'Le prix total est affiché avant paiement. Le pro est payé une fois le travail terminé.'**
  String get homeStep3Text;

  /// No description provided for @homeBecomePro.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes artisan ou technicien ?'**
  String get homeBecomePro;

  /// No description provided for @homeBecomeProText.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre profil gratuitement, fixez vos prix et recevez des demandes de clients dans votre ville.'**
  String get homeBecomeProText;

  /// No description provided for @homeBecomeProCta.
  ///
  /// In fr, this message translates to:
  /// **'Devenir pro sur Maalem'**
  String get homeBecomeProCta;

  /// No description provided for @searchTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trouver un professionnel'**
  String get searchTitle;

  /// No description provided for @searchCategory.
  ///
  /// In fr, this message translates to:
  /// **'Service'**
  String get searchCategory;

  /// No description provided for @searchCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get searchCity;

  /// No description provided for @searchAllCities.
  ///
  /// In fr, this message translates to:
  /// **'Tout le Maroc'**
  String get searchAllCities;

  /// No description provided for @searchAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Tous les services'**
  String get searchAllCategories;

  /// No description provided for @searchDistrict.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get searchDistrict;

  /// No description provided for @searchAllDistricts.
  ///
  /// In fr, this message translates to:
  /// **'Toute la ville'**
  String get searchAllDistricts;

  /// No description provided for @searchKeywords.
  ///
  /// In fr, this message translates to:
  /// **'Mots-clés'**
  String get searchKeywords;

  /// No description provided for @searchSort.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get searchSort;

  /// No description provided for @searchSortRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandés'**
  String get searchSortRecommended;

  /// No description provided for @searchSortRating.
  ///
  /// In fr, this message translates to:
  /// **'Mieux notés'**
  String get searchSortRating;

  /// No description provided for @searchSortPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix le plus bas'**
  String get searchSortPrice;

  /// No description provided for @searchSortReviews.
  ///
  /// In fr, this message translates to:
  /// **'Plus d’avis'**
  String get searchSortReviews;

  /// No description provided for @searchSortNewest.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux'**
  String get searchSortNewest;

  /// No description provided for @searchMinRating.
  ///
  /// In fr, this message translates to:
  /// **'Note minimale'**
  String get searchMinRating;

  /// No description provided for @searchMaxPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix max (MAD)'**
  String get searchMaxPrice;

  /// No description provided for @searchAvailableOn.
  ///
  /// In fr, this message translates to:
  /// **'Disponible le'**
  String get searchAvailableOn;

  /// No description provided for @searchConsultations.
  ///
  /// In fr, this message translates to:
  /// **'Propose des consultations'**
  String get searchConsultations;

  /// No description provided for @searchVerified.
  ///
  /// In fr, this message translates to:
  /// **'Identité vérifiée'**
  String get searchVerified;

  /// No description provided for @searchApply.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get searchApply;

  /// No description provided for @searchResults.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, one{{n} professionnel} other{{n} professionnels}}'**
  String searchResults(int n);

  /// No description provided for @searchEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun professionnel ne correspond à ces critères pour le moment.'**
  String get searchEmpty;

  /// No description provided for @providerAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get providerAbout;

  /// No description provided for @providerServices.
  ///
  /// In fr, this message translates to:
  /// **'Services et tarifs'**
  String get providerServices;

  /// No description provided for @providerPortfolio.
  ///
  /// In fr, this message translates to:
  /// **'Réalisations'**
  String get providerPortfolio;

  /// No description provided for @providerReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis clients'**
  String get providerReviews;

  /// No description provided for @providerHours.
  ///
  /// In fr, this message translates to:
  /// **'Horaires'**
  String get providerHours;

  /// No description provided for @providerDistricts.
  ///
  /// In fr, this message translates to:
  /// **'Zones d’intervention'**
  String get providerDistricts;

  /// No description provided for @providerWholeCity.
  ///
  /// In fr, this message translates to:
  /// **'Toute la ville'**
  String get providerWholeCity;

  /// No description provided for @providerBook.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get providerBook;

  /// No description provided for @providerConsult.
  ///
  /// In fr, this message translates to:
  /// **'Demander une consultation'**
  String get providerConsult;

  /// No description provided for @providerConsultationPrice.
  ///
  /// In fr, this message translates to:
  /// **'Consultation : {price}'**
  String providerConsultationPrice(String price);

  /// No description provided for @providerConsultationHint.
  ///
  /// In fr, this message translates to:
  /// **'Le pro évalue votre problème et vous envoie un devis avant les travaux.'**
  String get providerConsultationHint;

  /// No description provided for @providerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un message'**
  String get providerMessage;

  /// No description provided for @providerMessagePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, je voudrais savoir si…'**
  String get providerMessagePlaceholder;

  /// No description provided for @providerMemberSince.
  ///
  /// In fr, this message translates to:
  /// **'Membre depuis {date}'**
  String providerMemberSince(String date);

  /// No description provided for @providerLanguages.
  ///
  /// In fr, this message translates to:
  /// **'Langues'**
  String get providerLanguages;

  /// No description provided for @providerNoReviews.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d’avis.'**
  String get providerNoReviews;

  /// No description provided for @providerReplyFrom.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du pro'**
  String get providerReplyFrom;

  /// No description provided for @providerClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get providerClosed;

  /// No description provided for @bookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réserver {name}'**
  String bookTitle(String name);

  /// No description provided for @bookConsultationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Consultation avec {name}'**
  String bookConsultationTitle(String name);

  /// No description provided for @bookService.
  ///
  /// In fr, this message translates to:
  /// **'Service'**
  String get bookService;

  /// No description provided for @bookCategory.
  ///
  /// In fr, this message translates to:
  /// **'Domaine'**
  String get bookCategory;

  /// No description provided for @bookQuantityHours.
  ///
  /// In fr, this message translates to:
  /// **'Nombre d’heures'**
  String get bookQuantityHours;

  /// No description provided for @bookQuantitySqm.
  ///
  /// In fr, this message translates to:
  /// **'Surface (m²)'**
  String get bookQuantitySqm;

  /// No description provided for @bookSlot.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un créneau'**
  String get bookSlot;

  /// No description provided for @bookNoSlots.
  ///
  /// In fr, this message translates to:
  /// **'Aucun créneau libre ces jours-ci.'**
  String get bookNoSlots;

  /// No description provided for @bookEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Jours précédents'**
  String get bookEarlier;

  /// No description provided for @bookLater.
  ///
  /// In fr, this message translates to:
  /// **'Jours suivants'**
  String get bookLater;

  /// No description provided for @bookDistrict.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get bookDistrict;

  /// No description provided for @bookAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get bookAddress;

  /// No description provided for @bookAddressDetails.
  ///
  /// In fr, this message translates to:
  /// **'Complément (étage, repère…)'**
  String get bookAddressDetails;

  /// No description provided for @bookAddressPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Votre adresse exacte n’est communiquée au pro qu’après acceptation.'**
  String get bookAddressPrivacy;

  /// No description provided for @bookDescription.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème'**
  String get bookDescription;

  /// No description provided for @bookDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Plus votre description est précise, plus le pro peut vous répondre rapidement.'**
  String get bookDescriptionHint;

  /// No description provided for @bookMode.
  ///
  /// In fr, this message translates to:
  /// **'Type de consultation'**
  String get bookMode;

  /// No description provided for @bookOnSite.
  ///
  /// In fr, this message translates to:
  /// **'Sur place'**
  String get bookOnSite;

  /// No description provided for @bookRemote.
  ///
  /// In fr, this message translates to:
  /// **'Par téléphone / vidéo'**
  String get bookRemote;

  /// No description provided for @bookSummary.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get bookSummary;

  /// No description provided for @bookPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix du professionnel'**
  String get bookPrice;

  /// No description provided for @bookFee.
  ///
  /// In fr, this message translates to:
  /// **'Frais de service'**
  String get bookFee;

  /// No description provided for @bookOnQuote.
  ///
  /// In fr, this message translates to:
  /// **'Prix sur devis'**
  String get bookOnQuote;

  /// No description provided for @bookOnQuoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Le pro vous proposera un prix en acceptant la demande. Vous payez seulement si vous êtes d’accord.'**
  String get bookOnQuoteHint;

  /// No description provided for @bookFreeCancellation.
  ///
  /// In fr, this message translates to:
  /// **'Annulation gratuite jusqu’à {h} h avant le rendez-vous.'**
  String bookFreeCancellation(int h);

  /// No description provided for @bookPayLater.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne payez qu’après acceptation par le pro.'**
  String get bookPayLater;

  /// No description provided for @bookSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get bookSubmit;

  /// No description provided for @bookLoginRequired.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour réserver.'**
  String get bookLoginRequired;

  /// No description provided for @bookPickSlot.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un créneau.'**
  String get bookPickSlot;

  /// No description provided for @bookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes réservations'**
  String get bookingsTitle;

  /// No description provided for @bookingsActive.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get bookingsActive;

  /// No description provided for @bookingsPast.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get bookingsPast;

  /// No description provided for @bookingsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation pour le moment.'**
  String get bookingsEmpty;

  /// No description provided for @bookingsWith.
  ///
  /// In fr, this message translates to:
  /// **'avec {name}'**
  String bookingsWith(String name);

  /// No description provided for @bookingsReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get bookingsReference;

  /// No description provided for @bookingsWhen.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get bookingsWhen;

  /// No description provided for @bookingsWhere.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get bookingsWhere;

  /// No description provided for @bookingsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande'**
  String get bookingsDescription;

  /// No description provided for @bookingsProviderNote.
  ///
  /// In fr, this message translates to:
  /// **'Message du pro'**
  String get bookingsProviderNote;

  /// No description provided for @bookingsContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get bookingsContact;

  /// No description provided for @bookingsPay.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String bookingsPay(String amount);

  /// No description provided for @bookingsExpiresAt.
  ///
  /// In fr, this message translates to:
  /// **'À faire avant le {date}'**
  String bookingsExpiresAt(String date);

  /// No description provided for @bookingsCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get bookingsCancel;

  /// No description provided for @bookingsCancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (facultatif)'**
  String get bookingsCancelReason;

  /// No description provided for @bookingsCancelWarning.
  ///
  /// In fr, this message translates to:
  /// **'Selon les conditions d’annulation, des frais peuvent s’appliquer.'**
  String get bookingsCancelWarning;

  /// No description provided for @bookingsReview.
  ///
  /// In fr, this message translates to:
  /// **'Laisser un avis'**
  String get bookingsReview;

  /// No description provided for @bookingsRating.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get bookingsRating;

  /// No description provided for @bookingsComment.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get bookingsComment;

  /// No description provided for @bookingsSendReview.
  ///
  /// In fr, this message translates to:
  /// **'Publier l’avis'**
  String get bookingsSendReview;

  /// No description provided for @bookingsConfirmCompletion.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer que le travail est terminé'**
  String get bookingsConfirmCompletion;

  /// No description provided for @bookingsConfirmCompletionHint.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement est alors versé au professionnel. Sans confirmation ni litige, il l’est automatiquement après le délai de réclamation.'**
  String get bookingsConfirmCompletionHint;

  /// No description provided for @bookingsDispute.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get bookingsDispute;

  /// No description provided for @bookingsDisputeReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get bookingsDisputeReason;

  /// No description provided for @bookingsDisputeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Expliquez ce qui s’est passé'**
  String get bookingsDisputeDescription;

  /// No description provided for @bookingsOpenDispute.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir un litige'**
  String get bookingsOpenDispute;

  /// No description provided for @bookingsViewDispute.
  ///
  /// In fr, this message translates to:
  /// **'Voir le litige'**
  String get bookingsViewDispute;

  /// No description provided for @bookingsQuotes.
  ///
  /// In fr, this message translates to:
  /// **'Devis'**
  String get bookingsQuotes;

  /// No description provided for @bookingsQuoteFrom.
  ///
  /// In fr, this message translates to:
  /// **'Devis : {title}'**
  String bookingsQuoteFrom(String title);

  /// No description provided for @bookingsValidUntil.
  ///
  /// In fr, this message translates to:
  /// **'Valable jusqu’au {date}'**
  String bookingsValidUntil(String date);

  /// No description provided for @bookingsAcceptQuote.
  ///
  /// In fr, this message translates to:
  /// **'Accepter et réserver'**
  String get bookingsAcceptQuote;

  /// No description provided for @bookingsDeclineQuote.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get bookingsDeclineQuote;

  /// No description provided for @bookingsChooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Date et heure souhaitées'**
  String get bookingsChooseDate;

  /// No description provided for @bookingsFollowUp.
  ///
  /// In fr, this message translates to:
  /// **'Intervention suite à la consultation'**
  String get bookingsFollowUp;

  /// No description provided for @bookingsFromConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Suite à la consultation {ref}'**
  String bookingsFromConsultation(String ref);

  /// No description provided for @bookingsHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get bookingsHistory;

  /// No description provided for @bookingsPaymentSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu. Votre réservation est confirmée.'**
  String get bookingsPaymentSuccess;

  /// No description provided for @bookingsPaymentFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement n’a pas abouti. Vous pouvez réessayer.'**
  String get bookingsPaymentFailed;

  /// No description provided for @bookingsPaymentPending.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en cours de vérification…'**
  String get bookingsPaymentPending;

  /// No description provided for @bookingsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Écrire au pro'**
  String get bookingsMessage;

  /// No description provided for @bookingsRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé : {amount}'**
  String bookingsRefunded(String amount);

  /// No description provided for @disputeReasonsNoShow.
  ///
  /// In fr, this message translates to:
  /// **'Le pro n’est pas venu'**
  String get disputeReasonsNoShow;

  /// No description provided for @disputeReasonsPoorQuality.
  ///
  /// In fr, this message translates to:
  /// **'Travail mal fait'**
  String get disputeReasonsPoorQuality;

  /// No description provided for @disputeReasonsIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Travail inachevé'**
  String get disputeReasonsIncomplete;

  /// No description provided for @disputeReasonsDamage.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts causés'**
  String get disputeReasonsDamage;

  /// No description provided for @disputeReasonsOvercharge.
  ///
  /// In fr, this message translates to:
  /// **'Demande de paiement supplémentaire'**
  String get disputeReasonsOvercharge;

  /// No description provided for @disputeReasonsCustomerIssue.
  ///
  /// In fr, this message translates to:
  /// **'Problème avec le client'**
  String get disputeReasonsCustomerIssue;

  /// No description provided for @disputeReasonsOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get disputeReasonsOther;

  /// No description provided for @disputesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Litige · {ref}'**
  String disputesTitle(String ref);

  /// No description provided for @disputesOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get disputesOpen;

  /// No description provided for @disputesUnderReview.
  ///
  /// In fr, this message translates to:
  /// **'En cours d’examen'**
  String get disputesUnderReview;

  /// No description provided for @disputesResolved.
  ///
  /// In fr, this message translates to:
  /// **'Résolu'**
  String get disputesResolved;

  /// No description provided for @disputesResolution.
  ///
  /// In fr, this message translates to:
  /// **'Décision'**
  String get disputesResolution;

  /// No description provided for @disputesFullRefund.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement total'**
  String get disputesFullRefund;

  /// No description provided for @disputesPartialRefund.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement partiel'**
  String get disputesPartialRefund;

  /// No description provided for @disputesRelease.
  ///
  /// In fr, this message translates to:
  /// **'Paiement versé au professionnel'**
  String get disputesRelease;

  /// No description provided for @disputesTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe Maalem'**
  String get disputesTeam;

  /// No description provided for @disputesAddMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un message ou une précision'**
  String get disputesAddMessage;

  /// No description provided for @messagesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation.'**
  String get messagesEmpty;

  /// No description provided for @messagesPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Votre message…'**
  String get messagesPlaceholder;

  /// No description provided for @messagesYou.
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get messagesYou;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsMarkAll;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get accountTitle;

  /// No description provided for @accountProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get accountProfile;

  /// No description provided for @accountFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get accountFullName;

  /// No description provided for @accountEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get accountEmail;

  /// No description provided for @accountPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get accountPhone;

  /// No description provided for @accountLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get accountLanguage;

  /// No description provided for @accountPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get accountPassword;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get accountCurrentPassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get accountNewPassword;

  /// No description provided for @accountChangePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get accountChangePassword;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié. Reconnectez-vous sur vos autres appareils.'**
  String get accountPasswordChanged;

  /// No description provided for @accountPayments.
  ///
  /// In fr, this message translates to:
  /// **'Mes paiements'**
  String get accountPayments;

  /// No description provided for @accountReviews.
  ///
  /// In fr, this message translates to:
  /// **'Mes avis'**
  String get accountReviews;

  /// No description provided for @accountLogoutAll.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de tous les appareils'**
  String get accountLogoutAll;

  /// No description provided for @accountDanger.
  ///
  /// In fr, this message translates to:
  /// **'Zone sensible'**
  String get accountDanger;

  /// No description provided for @accountDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get accountDeleteAccount;

  /// No description provided for @accountDeleteHint.
  ///
  /// In fr, this message translates to:
  /// **'Vos données personnelles seront anonymisées. Les réservations en cours doivent être terminées.'**
  String get accountDeleteHint;

  /// No description provided for @authLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authLoginTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authRegisterTitle;

  /// No description provided for @authEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum, évitez les mots de passe courants.'**
  String get authPasswordHint;

  /// No description provided for @authFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom et prénom'**
  String get authFullName;

  /// No description provided for @authPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (06…)'**
  String get authPhone;

  /// No description provided for @authLogin.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get authRegister;

  /// No description provided for @authNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà inscrit ?'**
  String get authHaveAccount;

  /// No description provided for @authTerms.
  ///
  /// In fr, this message translates to:
  /// **'En créant un compte, vous acceptez les conditions d’utilisation de Maalem.'**
  String get authTerms;

  /// No description provided for @authForgot.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgot;

  /// No description provided for @authForgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get authForgotTitle;

  /// No description provided for @authForgotIntro.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez l’e-mail de votre compte. Nous vous enverrons un lien pour choisir un nouveau mot de passe.'**
  String get authForgotIntro;

  /// No description provided for @authSendLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get authSendLink;

  /// No description provided for @authLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte utilise {email}, un lien vient d’être envoyé à cette adresse.'**
  String authLinkSent(String email);

  /// No description provided for @authLinkSentHint.
  ///
  /// In fr, this message translates to:
  /// **'Il est valable une heure. Rien reçu ? Regardez dans les courriers indésirables.'**
  String get authLinkSentHint;

  /// No description provided for @authBackToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get authBackToLogin;

  /// No description provided for @proDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get proDashboard;

  /// No description provided for @proBookings.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get proBookings;

  /// No description provided for @proServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get proServices;

  /// No description provided for @proAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilités'**
  String get proAvailability;

  /// No description provided for @proProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil pro'**
  String get proProfile;

  /// No description provided for @proEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get proEarnings;

  /// No description provided for @proReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get proReviews;

  /// No description provided for @proOnboardingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Devenir professionnel sur Maalem'**
  String get proOnboardingTitle;

  /// No description provided for @proOnboardingIntro.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous l’essentiel. Le reste se complète ensuite, à votre rythme.'**
  String get proOnboardingIntro;

  /// No description provided for @proDisplayName.
  ///
  /// In fr, this message translates to:
  /// **'Nom affiché (vous ou votre entreprise)'**
  String get proDisplayName;

  /// No description provided for @proCity.
  ///
  /// In fr, this message translates to:
  /// **'Votre ville'**
  String get proCity;

  /// No description provided for @proHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Accroche'**
  String get proHeadline;

  /// No description provided for @proBio.
  ///
  /// In fr, this message translates to:
  /// **'Présentation'**
  String get proBio;

  /// No description provided for @proCategories.
  ///
  /// In fr, this message translates to:
  /// **'Vos métiers'**
  String get proCategories;

  /// No description provided for @proDistricts.
  ///
  /// In fr, this message translates to:
  /// **'Quartiers desservis'**
  String get proDistricts;

  /// No description provided for @proDistrictsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ne cochez rien si vous intervenez dans toute la ville.'**
  String get proDistrictsHint;

  /// No description provided for @proYears.
  ///
  /// In fr, this message translates to:
  /// **'Années d’expérience'**
  String get proYears;

  /// No description provided for @proLanguages.
  ///
  /// In fr, this message translates to:
  /// **'Langues parlées'**
  String get proLanguages;

  /// No description provided for @proAcceptsConsultations.
  ///
  /// In fr, this message translates to:
  /// **'Je propose des consultations (diagnostic / devis)'**
  String get proAcceptsConsultations;

  /// No description provided for @proConsultationPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix de la consultation (MAD, 0 = gratuite)'**
  String get proConsultationPrice;

  /// No description provided for @proConsultationMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode de consultation'**
  String get proConsultationMode;

  /// No description provided for @proConsultationDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée de la consultation (minutes)'**
  String get proConsultationDuration;

  /// No description provided for @proBoth.
  ///
  /// In fr, this message translates to:
  /// **'Sur place ou à distance'**
  String get proBoth;

  /// No description provided for @proCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon profil'**
  String get proCreate;

  /// No description provided for @proStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil est en cours de vérification par l’équipe Maalem. Préparez vos services et vos horaires en attendant.'**
  String get proStatusPending;

  /// No description provided for @proStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil est en ligne.'**
  String get proStatusApproved;

  /// No description provided for @proStatusSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil est suspendu. Contactez le support.'**
  String get proStatusSuspended;

  /// No description provided for @proStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil n’a pas été validé. Corrigez ce que dit le message de l’équipe, puis renvoyez-le.'**
  String get proStatusRejected;

  /// No description provided for @proPendingRequests.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles demandes'**
  String get proPendingRequests;

  /// No description provided for @proAwaitingPayment.
  ///
  /// In fr, this message translates to:
  /// **'En attente de paiement'**
  String get proAwaitingPayment;

  /// No description provided for @proUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get proUpcoming;

  /// No description provided for @proCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get proCompleted;

  /// No description provided for @proOpenDisputes.
  ///
  /// In fr, this message translates to:
  /// **'Litiges'**
  String get proOpenDisputes;

  /// No description provided for @proChecklist.
  ///
  /// In fr, this message translates to:
  /// **'Complétez votre profil'**
  String get proChecklist;

  /// No description provided for @proCheckBio.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une présentation'**
  String get proCheckBio;

  /// No description provided for @proCheckAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get proCheckAvatar;

  /// No description provided for @proCheckServices.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au moins un service'**
  String get proCheckServices;

  /// No description provided for @proCheckAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Définir vos horaires'**
  String get proCheckAvailability;

  /// No description provided for @proCheckPortfolio.
  ///
  /// In fr, this message translates to:
  /// **'Montrer vos réalisations'**
  String get proCheckPortfolio;

  /// No description provided for @proCheckPayoutAccount.
  ///
  /// In fr, this message translates to:
  /// **'Renseigner votre RIB pour être payé'**
  String get proCheckPayoutAccount;

  /// No description provided for @proHeld.
  ///
  /// In fr, this message translates to:
  /// **'Bloqués (travaux en cours)'**
  String get proHeld;

  /// No description provided for @proAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponibles'**
  String get proAvailable;

  /// No description provided for @proPayoutPending.
  ///
  /// In fr, this message translates to:
  /// **'Virement demandé'**
  String get proPayoutPending;

  /// No description provided for @proPaidOut.
  ///
  /// In fr, this message translates to:
  /// **'Versés'**
  String get proPaidOut;

  /// No description provided for @proRequestPayout.
  ///
  /// In fr, this message translates to:
  /// **'Demander un virement'**
  String get proRequestPayout;

  /// No description provided for @proPayoutMin.
  ///
  /// In fr, this message translates to:
  /// **'Montant minimum : {amount}'**
  String proPayoutMin(String amount);

  /// No description provided for @proPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Virements'**
  String get proPayouts;

  /// No description provided for @proEarningsList.
  ///
  /// In fr, this message translates to:
  /// **'Détail par réservation'**
  String get proEarningsList;

  /// No description provided for @proCommission.
  ///
  /// In fr, this message translates to:
  /// **'Commission'**
  String get proCommission;

  /// No description provided for @proNet.
  ///
  /// In fr, this message translates to:
  /// **'Net pour vous'**
  String get proNet;

  /// No description provided for @proPayoutAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte bancaire'**
  String get proPayoutAccount;

  /// No description provided for @proAccountHolder.
  ///
  /// In fr, this message translates to:
  /// **'Titulaire du compte'**
  String get proAccountHolder;

  /// No description provided for @proRib.
  ///
  /// In fr, this message translates to:
  /// **'RIB (24 chiffres)'**
  String get proRib;

  /// No description provided for @proRibSaved.
  ///
  /// In fr, this message translates to:
  /// **'RIB enregistré se terminant par {last4}'**
  String proRibSaved(String last4);

  /// No description provided for @proAddService.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un service'**
  String get proAddService;

  /// No description provided for @proServiceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Intitulé'**
  String get proServiceTitle;

  /// No description provided for @proServiceDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get proServiceDescription;

  /// No description provided for @proPricingUnit.
  ///
  /// In fr, this message translates to:
  /// **'Tarification'**
  String get proPricingUnit;

  /// No description provided for @proPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix (MAD)'**
  String get proPrice;

  /// No description provided for @proDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée estimée (minutes)'**
  String get proDuration;

  /// No description provided for @proActive.
  ///
  /// In fr, this message translates to:
  /// **'Visible'**
  String get proActive;

  /// No description provided for @proHidden.
  ///
  /// In fr, this message translates to:
  /// **'Masqué'**
  String get proHidden;

  /// No description provided for @proWeeklyHours.
  ///
  /// In fr, this message translates to:
  /// **'Horaires hebdomadaires'**
  String get proWeeklyHours;

  /// No description provided for @proHoursHint.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez vos plages de travail. Les clients ne peuvent réserver que sur ces créneaux.'**
  String get proHoursHint;

  /// No description provided for @proAddPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une plage'**
  String get proAddPeriod;

  /// No description provided for @proTimeOff.
  ///
  /// In fr, this message translates to:
  /// **'Absences et congés'**
  String get proTimeOff;

  /// No description provided for @proAddTimeOff.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer une période'**
  String get proAddTimeOff;

  /// No description provided for @proStart.
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get proStart;

  /// No description provided for @proEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get proEnd;

  /// No description provided for @proReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get proReason;

  /// No description provided for @proAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil'**
  String get proAvatar;

  /// No description provided for @proPortfolio.
  ///
  /// In fr, this message translates to:
  /// **'Réalisations'**
  String get proPortfolio;

  /// No description provided for @proAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get proAddPhoto;

  /// No description provided for @proCaption.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get proCaption;

  /// No description provided for @proAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get proAccept;

  /// No description provided for @proAcceptPrice.
  ///
  /// In fr, this message translates to:
  /// **'Votre prix (MAD)'**
  String get proAcceptPrice;

  /// No description provided for @proAcceptNote.
  ///
  /// In fr, this message translates to:
  /// **'Message au client (facultatif)'**
  String get proAcceptNote;

  /// No description provided for @proDecline.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get proDecline;

  /// No description provided for @proDeclineReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus'**
  String get proDeclineReason;

  /// No description provided for @proStartJob.
  ///
  /// In fr, this message translates to:
  /// **'Commencer l’intervention'**
  String get proStartJob;

  /// No description provided for @proCompleteJob.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme terminée'**
  String get proCompleteJob;

  /// No description provided for @proCompleteNote.
  ///
  /// In fr, this message translates to:
  /// **'Compte rendu (facultatif)'**
  String get proCompleteNote;

  /// No description provided for @proSendQuote.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un devis'**
  String get proSendQuote;

  /// No description provided for @proQuoteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Travaux proposés'**
  String get proQuoteTitle;

  /// No description provided for @proQuoteAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant (MAD)'**
  String get proQuoteAmount;

  /// No description provided for @proQuoteDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée estimée (minutes)'**
  String get proQuoteDuration;

  /// No description provided for @proQuoteValidity.
  ///
  /// In fr, this message translates to:
  /// **'Validité (jours)'**
  String get proQuoteValidity;

  /// No description provided for @proCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get proCustomer;

  /// No description provided for @proAddressHidden.
  ///
  /// In fr, this message translates to:
  /// **'Adresse visible après acceptation'**
  String get proAddressHidden;

  /// No description provided for @proReply.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get proReply;

  /// No description provided for @proReplyPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse publique…'**
  String get proReplyPlaceholder;

  /// No description provided for @languageNamesAr.
  ///
  /// In fr, this message translates to:
  /// **'Arabe / Darija'**
  String get languageNamesAr;

  /// No description provided for @languageNamesFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get languageNamesFr;

  /// No description provided for @languageNamesEs.
  ///
  /// In fr, this message translates to:
  /// **'Espagnol'**
  String get languageNamesEs;

  /// No description provided for @languageNamesEn.
  ///
  /// In fr, this message translates to:
  /// **'Anglais'**
  String get languageNamesEn;

  /// No description provided for @languageNamesZgh.
  ///
  /// In fr, this message translates to:
  /// **'Amazigh'**
  String get languageNamesZgh;

  /// No description provided for @earningStatusHeld.
  ///
  /// In fr, this message translates to:
  /// **'Bloqué'**
  String get earningStatusHeld;

  /// No description provided for @earningStatusAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get earningStatusAvailable;

  /// No description provided for @earningStatusPaidOut.
  ///
  /// In fr, this message translates to:
  /// **'Versé'**
  String get earningStatusPaidOut;

  /// No description provided for @earningStatusReversed.
  ///
  /// In fr, this message translates to:
  /// **'Annulé (remboursé)'**
  String get earningStatusReversed;

  /// No description provided for @payoutStatusRequested.
  ///
  /// In fr, this message translates to:
  /// **'Demandé'**
  String get payoutStatusRequested;

  /// No description provided for @payoutStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Effectué'**
  String get payoutStatusPaid;

  /// No description provided for @payoutStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejeté'**
  String get payoutStatusRejected;

  /// No description provided for @providerStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get providerStatusPending;

  /// No description provided for @providerStatusApproved.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get providerStatusApproved;

  /// No description provided for @providerStatusSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Suspendu'**
  String get providerStatusSuspended;

  /// No description provided for @providerStatusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get providerStatusRejected;

  /// No description provided for @proAreaViewPublic.
  ///
  /// In fr, this message translates to:
  /// **'Voir mon profil public'**
  String get proAreaViewPublic;

  /// No description provided for @proAreaRating.
  ///
  /// In fr, this message translates to:
  /// **'Note moyenne'**
  String get proAreaRating;

  /// No description provided for @proAreaNoServices.
  ///
  /// In fr, this message translates to:
  /// **'Aucun service pour le moment.'**
  String get proAreaNoServices;

  /// No description provided for @proAreaNoTimeOff.
  ///
  /// In fr, this message translates to:
  /// **'Aucune absence prévue.'**
  String get proAreaNoTimeOff;

  /// No description provided for @proAreaNoReviews.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour le moment.'**
  String get proAreaNoReviews;

  /// No description provided for @proAreaNoEarnings.
  ///
  /// In fr, this message translates to:
  /// **'Aucun revenu pour le moment.'**
  String get proAreaNoEarnings;

  /// No description provided for @proAreaNoPayouts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun virement.'**
  String get proAreaNoPayouts;

  /// No description provided for @proAreaPayoutRequested.
  ///
  /// In fr, this message translates to:
  /// **'Virement demandé. Il sera traité sous 2 jours ouvrés.'**
  String get proAreaPayoutRequested;

  /// No description provided for @proAreaPayoutAccountMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre RIB dans votre profil pour recevoir vos virements.'**
  String get proAreaPayoutAccountMissing;

  /// No description provided for @proAreaDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get proAreaDay;

  /// No description provided for @proAreaPeriods.
  ///
  /// In fr, this message translates to:
  /// **'Plages'**
  String get proAreaPeriods;

  /// No description provided for @proAreaClosedDay.
  ///
  /// In fr, this message translates to:
  /// **'Repos'**
  String get proAreaClosedDay;

  /// No description provided for @proAreaSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les horaires'**
  String get proAreaSave;

  /// No description provided for @proAreaRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get proAreaRemove;

  /// No description provided for @proAreaDeletePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la photo'**
  String get proAreaDeletePhoto;

  /// No description provided for @proAreaChangeAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get proAreaChangeAvatar;

  /// No description provided for @proAreaUploadHint.
  ///
  /// In fr, this message translates to:
  /// **'JPEG, PNG ou WebP, 5 Mo maximum.'**
  String get proAreaUploadHint;

  /// No description provided for @proAreaGross.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get proAreaGross;

  /// No description provided for @proAreaRepliedOn.
  ///
  /// In fr, this message translates to:
  /// **'Réponse publiée le {date}'**
  String proAreaRepliedOn(String date);

  /// No description provided for @proAreaFilterPending.
  ///
  /// In fr, this message translates to:
  /// **'À traiter'**
  String get proAreaFilterPending;

  /// No description provided for @proAreaConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Consultations'**
  String get proAreaConsultation;

  /// No description provided for @proAreaMinutesShort.
  ///
  /// In fr, this message translates to:
  /// **'min'**
  String get proAreaMinutesShort;

  /// No description provided for @weekdays0.
  ///
  /// In fr, this message translates to:
  /// **'Lundi'**
  String get weekdays0;

  /// No description provided for @weekdays1.
  ///
  /// In fr, this message translates to:
  /// **'Mardi'**
  String get weekdays1;

  /// No description provided for @weekdays2.
  ///
  /// In fr, this message translates to:
  /// **'Mercredi'**
  String get weekdays2;

  /// No description provided for @weekdays3.
  ///
  /// In fr, this message translates to:
  /// **'Jeudi'**
  String get weekdays3;

  /// No description provided for @weekdays4.
  ///
  /// In fr, this message translates to:
  /// **'Vendredi'**
  String get weekdays4;

  /// No description provided for @weekdays5.
  ///
  /// In fr, this message translates to:
  /// **'Samedi'**
  String get weekdays5;

  /// No description provided for @weekdays6.
  ///
  /// In fr, this message translates to:
  /// **'Dimanche'**
  String get weekdays6;

  /// No description provided for @errorsGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get errorsGeneric;

  /// No description provided for @errorsNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Introuvable.'**
  String get errorsNotFound;

  /// No description provided for @errorsForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé.'**
  String get errorsForbidden;

  /// No description provided for @errorsNotAuthenticated.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour continuer.'**
  String get errorsNotAuthenticated;

  /// No description provided for @errorsValidationError.
  ///
  /// In fr, this message translates to:
  /// **'Certains champs sont invalides.'**
  String get errorsValidationError;

  /// No description provided for @errorsInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get errorsInvalidCredentials;

  /// No description provided for @errorsEmailTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet e-mail.'**
  String get errorsEmailTaken;

  /// No description provided for @errorsWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible.'**
  String get errorsWeakPassword;

  /// No description provided for @errorsSlotUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce créneau n’est plus disponible. Choisissez-en un autre.'**
  String get errorsSlotUnavailable;

  /// No description provided for @errorsDistrictNotServed.
  ///
  /// In fr, this message translates to:
  /// **'Ce professionnel n’intervient pas dans ce quartier.'**
  String get errorsDistrictNotServed;

  /// No description provided for @errorsProviderUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce professionnel n’accepte pas de réservations pour le moment.'**
  String get errorsProviderUnavailable;

  /// No description provided for @errorsCannotBookYourself.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas réserver vos propres services.'**
  String get errorsCannotBookYourself;

  /// No description provided for @errorsAmountRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez un prix pour accepter cette demande.'**
  String get errorsAmountRequired;

  /// No description provided for @errorsTooEarly.
  ///
  /// In fr, this message translates to:
  /// **'Il est trop tôt pour cette action.'**
  String get errorsTooEarly;

  /// No description provided for @errorsInvalidState.
  ///
  /// In fr, this message translates to:
  /// **'Cette action n’est plus possible.'**
  String get errorsInvalidState;

  /// No description provided for @errorsPayoutBelowMinimum.
  ///
  /// In fr, this message translates to:
  /// **'Le montant disponible est inférieur au minimum de virement.'**
  String get errorsPayoutBelowMinimum;

  /// No description provided for @errorsPayoutAccountMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre RIB avant de demander un virement.'**
  String get errorsPayoutAccountMissing;

  /// No description provided for @errorsInvalidRib.
  ///
  /// In fr, this message translates to:
  /// **'Un RIB marocain comporte 24 chiffres.'**
  String get errorsInvalidRib;

  /// No description provided for @errorsConsultationPriceTooHigh.
  ///
  /// In fr, this message translates to:
  /// **'Prix de consultation trop élevé pour ces métiers.'**
  String get errorsConsultationPriceTooHigh;

  /// No description provided for @errorsDisputeWindowClosed.
  ///
  /// In fr, this message translates to:
  /// **'Le délai pour signaler un problème est dépassé.'**
  String get errorsDisputeWindowClosed;

  /// No description provided for @errorsAlreadyReviewed.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà laissé un avis.'**
  String get errorsAlreadyReviewed;

  /// No description provided for @errorsInvalidImage.
  ///
  /// In fr, this message translates to:
  /// **'Image invalide (JPEG, PNG ou WebP, 5 Mo max).'**
  String get errorsInvalidImage;

  /// No description provided for @errorsImageTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Image trop lourde (5 Mo max).'**
  String get errorsImageTooLarge;

  /// No description provided for @errorsTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patientez un moment.'**
  String get errorsTooManyRequests;

  /// No description provided for @errorsInvalidAvailability.
  ///
  /// In fr, this message translates to:
  /// **'Plages horaires invalides ou qui se chevauchent.'**
  String get errorsInvalidAvailability;

  /// No description provided for @errorsCategoryNotInProfile.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d’abord ce métier à votre profil.'**
  String get errorsCategoryNotInProfile;

  /// No description provided for @errorsUnknownCity.
  ///
  /// In fr, this message translates to:
  /// **'Cette ville n’est pas encore disponible.'**
  String get errorsUnknownCity;

  /// No description provided for @errorsUnknownDistrict.
  ///
  /// In fr, this message translates to:
  /// **'Un des quartiers n’existe pas dans cette ville.'**
  String get errorsUnknownDistrict;

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Maalem'**
  String get appName;

  /// No description provided for @appRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get appRetry;

  /// No description provided for @appRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get appRequired;

  /// No description provided for @appTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Trop court'**
  String get appTooShort;

  /// No description provided for @appSignInToBook.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour voir et suivre vos réservations.'**
  String get appSignInToBook;

  /// No description provided for @appSignInToMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour échanger avec les professionnels.'**
  String get appSignInToMessage;

  /// No description provided for @appSignInToAccount.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour gérer votre compte.'**
  String get appSignInToAccount;

  /// No description provided for @appTabExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get appTabExplore;

  /// No description provided for @appTabPro.
  ///
  /// In fr, this message translates to:
  /// **'Espace pro'**
  String get appTabPro;

  /// No description provided for @appTabAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get appTabAccount;

  /// No description provided for @appUnsavedChanges.
  ///
  /// In fr, this message translates to:
  /// **'Quitter sans enregistrer ?'**
  String get appUnsavedChanges;

  /// No description provided for @appDiscard.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get appDiscard;

  /// No description provided for @errorsNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre Maalem. Vérifiez votre connexion.'**
  String get errorsNetwork;

  /// No description provided for @authRoleCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Je cherche un pro'**
  String get authRoleCustomer;

  /// No description provided for @authRoleCustomerText.
  ///
  /// In fr, this message translates to:
  /// **'Réserver et payer en ligne'**
  String get authRoleCustomerText;

  /// No description provided for @authRoleProvider.
  ///
  /// In fr, this message translates to:
  /// **'Je suis un pro'**
  String get authRoleProvider;

  /// No description provided for @authRoleProviderText.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir des demandes'**
  String get authRoleProviderText;

  /// No description provided for @authCity.
  ///
  /// In fr, this message translates to:
  /// **'Votre ville'**
  String get authCity;

  /// No description provided for @proStep1.
  ///
  /// In fr, this message translates to:
  /// **'Votre métier'**
  String get proStep1;

  /// No description provided for @proStep1Text.
  ///
  /// In fr, this message translates to:
  /// **'Une minute pour commencer.'**
  String get proStep1Text;

  /// No description provided for @proStep2.
  ///
  /// In fr, this message translates to:
  /// **'Services et horaires'**
  String get proStep2;

  /// No description provided for @proStep2Text.
  ///
  /// In fr, this message translates to:
  /// **'Vos prix, vos jours, vos photos.'**
  String get proStep2Text;

  /// No description provided for @proStep3.
  ///
  /// In fr, this message translates to:
  /// **'Mise en ligne'**
  String get proStep3;

  /// No description provided for @proStep3Text.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie, puis les demandes arrivent.'**
  String get proStep3Text;

  /// No description provided for @proHeadlineExample.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : plombier à Casablanca depuis 10 ans'**
  String get proHeadlineExample;

  /// No description provided for @proCorrectProfile.
  ///
  /// In fr, this message translates to:
  /// **'Corriger mon profil'**
  String get proCorrectProfile;

  /// No description provided for @proSendAgain.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer pour validation'**
  String get proSendAgain;

  /// No description provided for @proStepsDone.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {all}'**
  String proStepsDone(int done, int all);

  /// No description provided for @proNoRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune nouvelle demande. Elles arrivent ici et par notification.'**
  String get proNoRequests;

  /// No description provided for @errorsAccountSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est suspendu. Écrivez au support pour en savoir plus.'**
  String get errorsAccountSuspended;

  /// No description provided for @appTabHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get appTabHome;

  /// No description provided for @appWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Qu’est-ce qui vous amène ?'**
  String get appWelcome;

  /// No description provided for @appHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà un compte'**
  String get appHaveAccount;

  /// No description provided for @appChangeLater.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez changer plus tard, dans votre compte.'**
  String get appChangeLater;

  /// No description provided for @appSeeAsCustomerText.
  ///
  /// In fr, this message translates to:
  /// **'Voir l’app comme un client.'**
  String get appSeeAsCustomerText;

  /// No description provided for @appBackToProText.
  ///
  /// In fr, this message translates to:
  /// **'Demandes, horaires et revenus.'**
  String get appBackToProText;

  /// No description provided for @appShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get appShowPassword;

  /// No description provided for @appHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get appHidePassword;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
