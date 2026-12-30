// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Thriio';

  @override
  String get welcome => 'Bienvenue sur Thriio';

  @override
  String get login => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get browseAsGuest => 'Parcourir en tant qu\'invité';

  @override
  String get workshopBuyer => 'Acheteur professionnel';

  @override
  String get sellerCompany => 'Entreprise vendeuse';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navRequests => 'Demandes';

  @override
  String get navOrders => 'Commandes';

  @override
  String get navAccount => 'Compte';

  @override
  String get profile => 'Profil';

  @override
  String get menu => 'Menu';

  @override
  String get notifications => 'Notifications';

  @override
  String get cart => 'Panier';

  @override
  String cartWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Panier, $count articles',
      one: 'Panier, 1 article',
    );
    return '$_temp0';
  }

  @override
  String get homeBannerTaglineLine1 => 'Les bonnes pièces.';

  @override
  String get homeBannerTaglineLine2 => 'Des connexions';

  @override
  String get homeBannerTaglineLine3 => 'plus intelligentes.';

  @override
  String get homeBannerVerifiedSellers => 'Vendeurs vérifiés';

  @override
  String get homeBannerFastDelivery => 'Livraison rapide';

  @override
  String get homeBannerQualityParts => 'Pièces de qualité';

  @override
  String get homeBannerFitTitle => 'Des pièces adaptées à votre véhicule';

  @override
  String get homeBannerFitSubtitle =>
      'Sélectionnez votre véhicule et ne voyez que les pièces compatibles.';

  @override
  String get homeBannerSellTitle => 'Vendez vos pièces avec l\'IA';

  @override
  String get homeBannerSellSubtitle =>
      'Prenez une photo. Nous identifions la pièce et suggérons un prix.';

  @override
  String homeBannerSlideLabel(int current, int total) {
    return 'Diapositive $current sur $total';
  }

  @override
  String get homeSearchHint => 'Pièce ou référence OEM';

  @override
  String get homeSearchByPhoto => 'Rechercher par photo';

  @override
  String get homeSelectVehicleTitle => 'Sélectionnez votre véhicule';

  @override
  String get homeSelectVehicleSubtitle =>
      'Marque, modèle, année et motorisation';

  @override
  String get homeShopByCategory => 'Acheter par catégorie';

  @override
  String get homeViewAll => 'Voir tout';

  @override
  String get categoryEngineParts => 'Pièces moteur';

  @override
  String get categoryElectrical => 'Électricité';

  @override
  String get categorySuspension => 'Suspension';

  @override
  String get categoryBodyParts => 'Carrosserie';

  @override
  String get categoryLighting => 'Éclairage';

  @override
  String get categoryFilters => 'Filtres';

  @override
  String get categoryBeltsDrive => 'Courroies';

  @override
  String get categoryMore => 'Plus de catégories';

  @override
  String get homeFeaturedParts => 'Pièces en vedette';

  @override
  String get partVerifiedSeller => 'Vendeur vérifié';

  @override
  String get partConditionNew => 'Neuf';

  @override
  String get partConditionUsed => 'Occasion';

  @override
  String get partConditionRefurbished => 'Reconditionné';

  @override
  String get partDetailsTitle => 'Détails de la pièce';

  @override
  String get partFits => 'Compatible avec';

  @override
  String partYearsFrom(String year) {
    return 'Depuis $year';
  }

  @override
  String partYearsRange(String from, String to) {
    return 'De $from à $to';
  }

  @override
  String get partFitmentNote =>
      'La compatibilité est indiquée par le vendeur. Vérifiez la référence OEM de votre ancienne pièce avant de commander.';

  @override
  String get partOemNumber => 'Référence OEM';

  @override
  String get partCopyOem => 'Copier la référence OEM';

  @override
  String get partOemCopied => 'Référence OEM copiée';

  @override
  String get partDescription => 'Description';

  @override
  String get partCategory => 'Catégorie';

  @override
  String get partSeller => 'Vendeur';

  @override
  String get partSellerVerifiedBody => 'Entreprise vérifiée par Thriio';

  @override
  String get partInCart => 'Dans le panier';

  @override
  String get partNotFoundTitle => 'Cette pièce n’est plus disponible';

  @override
  String get partNotFoundBody =>
      'Elle a peut-être été vendue. Cherchez-en une autre.';

  @override
  String get partLoadError =>
      'Impossible de charger cette pièce. Vérifiez votre connexion et réessayez.';

  @override
  String partPhoto(int index, int total) {
    return 'Photo $index sur $total';
  }

  @override
  String get searchSuggestionFill => 'Mettre dans la barre de recherche';

  @override
  String get partAddToCart => 'Ajouter au panier';

  @override
  String partAddedToCart(String name) {
    return '$name ajouté au panier';
  }

  @override
  String get partAddToFavourites => 'Ajouter aux favoris';

  @override
  String get partRemoveFromFavourites => 'Retirer des favoris';

  @override
  String get homeRequestPartTitle => 'Demander une pièce';

  @override
  String get homeRequestPartSubtitle =>
      'Vous ne trouvez pas ? Envoyez une demande à plusieurs vendeurs.';

  @override
  String get homeCreateRequest => 'Créer une demande';

  @override
  String get drawerLoginTitle => 'Se connecter ou créer un compte';

  @override
  String get drawerLoginSubtitle =>
      'Achetez et vendez des pièces, suivez vos commandes.';

  @override
  String get drawerLanguage => 'Langue';

  @override
  String get drawerForBusinesses => 'Pour les professionnels';

  @override
  String get drawerRegisterWorkshop => 'Inscrire votre atelier';

  @override
  String get drawerRegisterWorkshopSubtitle =>
      'Achetez des pièces pour votre atelier';

  @override
  String get drawerBecomeSeller => 'Vendre des pièces auto';

  @override
  String get drawerBecomeSellerSubtitle => 'Ouvrez un compte vendeur vérifié';

  @override
  String get accountTypeTitle => 'Créer un compte';

  @override
  String get accountTypeSubtitle =>
      'Choisissez le compte adapté à votre activité';

  @override
  String get back => 'Retour';

  @override
  String get loginWelcomeBack => 'Bon retour';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'Saisissez votre adresse e-mail';

  @override
  String get orContinueWith => 'Ou continuer avec';

  @override
  String get emailRequired => 'Saisissez votre adresse e-mail';

  @override
  String get emailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get loginSubtitle =>
      'Connectez-vous avec votre e-mail, puis votre mot de passe ou un code.';

  @override
  String get loginContinue => 'Continuer';

  @override
  String get loginEmailHelp =>
      'Si vous avez créé un mot de passe, nous vous le demanderons ; sinon nous vous enverrons un code à 4 chiffres.';

  @override
  String get codeTitle => 'Vérifiez votre e-mail';

  @override
  String get codeFieldLabel => 'Code à 4 chiffres';

  @override
  String get codeVerify => 'Vérifier l\'e-mail';

  @override
  String get codeResend => 'Renvoyer le code';

  @override
  String get codeResent => 'Un nouveau code vous a été envoyé.';

  @override
  String get codeChangeEmail => 'Modifier l\'adresse e-mail';

  @override
  String get codeRequired => 'Saisissez le code à 4 chiffres';

  @override
  String get codeInvalid =>
      'Ce code est incorrect. Vérifiez l\'e-mail et réessayez.';

  @override
  String get codeExpired => 'Ce code a expiré. Appuyez sur Renvoyer le code.';

  @override
  String get codeTooManyAttempts =>
      'Trop de tentatives. Patientez quelques minutes.';

  @override
  String get authNetworkError =>
      'Pas de connexion. Vérifiez Internet et réessayez.';

  @override
  String get loginSuccess => 'Vous êtes connecté.';

  @override
  String socialComingSoon(String provider) {
    return 'La connexion avec $provider arrive bientôt.';
  }

  @override
  String get codeSentTo =>
      'Nous avons envoyé un code de vérification à 4 chiffres à';

  @override
  String get codeDidntReceive => 'Vous n\'avez pas reçu le code ?';

  @override
  String get registerWorkshopTitle => 'Inscrivez votre atelier';

  @override
  String get registerWorkshopSubtitle =>
      'Achetez des pièces pour votre atelier et retrouvez toutes vos factures.';

  @override
  String get registerQuickSignUp => 'Inscription rapide avec';

  @override
  String get registerOrFillDetails => 'Ou saisissez vos informations';

  @override
  String get registerSectionWorkshop => 'Informations de l\'atelier';

  @override
  String get registerSectionContact => 'Personne à contacter';

  @override
  String get registerSectionBilling => 'Adresse de facturation';

  @override
  String get registerSectionDelivery => 'Adresse de livraison';

  @override
  String get workshopNameLabel => 'Nom de l\'atelier';

  @override
  String get workshopNameHint => 'ex. Garage Dupont';

  @override
  String get siretLabel => 'Numéro SIRET';

  @override
  String get siretHint => '14 chiffres';

  @override
  String get siretInvalid => 'Saisissez les 14 chiffres du SIRET';

  @override
  String get companyNumberLabel => 'Numéro d\'immatriculation';

  @override
  String get companyNumberHint => 'Tel qu\'indiqué sur votre immatriculation';

  @override
  String get vatLabel => 'Numéro de TVA';

  @override
  String get vatHint => 'ex. FR44732829320';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get fullNameHint => 'Saisissez votre nom complet';

  @override
  String get emailAddressLabel => 'Adresse e-mail';

  @override
  String get phoneLabel => 'Numéro de téléphone';

  @override
  String get phoneHint => 'ex. +33 6 12 34 56 78';

  @override
  String get phoneInvalid => 'Saisissez un numéro valide';

  @override
  String get countryLabel => 'Pays / Région';

  @override
  String get addressLine1Label => 'Adresse';

  @override
  String get addressLine1Hint =>
      'Commencez à saisir la rue, ex. Rue de la Paix';

  @override
  String get addressLine2Label => 'Complément d\'adresse (facultatif)';

  @override
  String get addressLine2Hint => 'Bâtiment, étage, local';

  @override
  String get postalCodeLabel => 'Code postal';

  @override
  String get postalCodeHint => 'ex. 75001';

  @override
  String get postalCodeInvalid => 'Saisissez un code postal valide';

  @override
  String get cityLabel => 'Ville';

  @override
  String get cityHint => 'ex. Paris';

  @override
  String get deliverySameAsBilling => 'Identique à l\'adresse de facturation';

  @override
  String get fieldRequired => 'Ce champ est obligatoire';

  @override
  String get termsAgreement =>
      'J\'accepte les Conditions d\'utilisation et la Politique de confidentialité';

  @override
  String get termsRequired => 'Veuillez accepter les conditions pour continuer';

  @override
  String get registerCreateAccount => 'Créer le compte';

  @override
  String get registerEmailHelp =>
      'Nous vous enverrons un code pour vérifier cette adresse.';

  @override
  String get registerFixErrors => 'Veuillez vérifier les champs signalés.';

  @override
  String get emailAlreadyUsed =>
      'Cet e-mail est déjà inscrit. Connectez-vous, ou utilisez une autre adresse.';

  @override
  String get registerSuccess => 'Compte atelier créé. Bienvenue sur Thriio !';

  @override
  String socialFilled(String provider) {
    return 'Informations ajoutées depuis $provider. Complétez le reste.';
  }

  @override
  String get registerHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get countryFrance => 'France';

  @override
  String get countryBelgium => 'Belgique';

  @override
  String get countryLuxembourg => 'Luxembourg';

  @override
  String get countrySwitzerland => 'Suisse';

  @override
  String get countryMonaco => 'Monaco';

  @override
  String registerStepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get registerNext => 'Suivant';

  @override
  String get registerPrevious => 'Retour';

  @override
  String get registerStepAccount => 'Compte';

  @override
  String get registerStepWorkshop => 'Atelier';

  @override
  String get registerStepAddress => 'Adresses';

  @override
  String get registerStepAccountTitle => 'Votre compte';

  @override
  String get registerStepWorkshopTitle => 'Informations de l\'atelier';

  @override
  String get registerStepWorkshopSubtitle => 'Parlez-nous de votre activité.';

  @override
  String get registerStepAddressTitle => 'Adresses';

  @override
  String get registerStepAddressSubtitle =>
      'Où envoyer les factures et les pièces ?';

  @override
  String get registerStepVerify => 'Vérification';

  @override
  String get registerEmailVerified =>
      'E-mail vérifié. Parlez-nous maintenant de votre atelier.';

  @override
  String get registerAccountExistsTitle => 'Vous avez déjà un compte';

  @override
  String get registerAccountExistsBody =>
      'Cet e-mail est lié à un compte Thriio existant. Connectez-vous, ou utilisez une autre adresse pour inscrire votre atelier.';

  @override
  String get registerUseAnotherEmail => 'Utiliser un autre e-mail';

  @override
  String get postalCodeNotFound =>
      'Ce code postal n\'existe pas dans le pays choisi';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logoutCancel => 'Annuler';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmBody =>
      'Vous devrez vous reconnecter pour utiliser votre compte.';

  @override
  String get logoutSuccess => 'Vous êtes déconnecté.';

  @override
  String get companyNumberAlreadyUsed =>
      'Un atelier avec ce SIRET / numéro d\'entreprise est déjà enregistré. Vérifiez le numéro ou connectez-vous au compte existant.';

  @override
  String get registrationNumberAlreadyUsed =>
      'Un vendeur avec ce SIRET / numéro d\'immatriculation a déjà fait une demande. Vérifiez le numéro ou connectez-vous au compte vendeur existant.';

  @override
  String get accountWelcomeTitle => 'Bienvenue sur Thriio';

  @override
  String get accountWelcomeSubtitle =>
      'Connectez-vous pour gérer vos commandes, enregistrer vos véhicules et profiter d’une expérience personnalisée.';

  @override
  String get accountSignInRegister => 'Connexion / Inscription';

  @override
  String get accountNewToThriio => 'Nouveau sur Thriio ? Créez un compte';

  @override
  String get accountMyOrders => 'Mes commandes';

  @override
  String get accountWorkshopOrders => 'Commandes de l’atelier';

  @override
  String get accountToPay => 'À payer';

  @override
  String get accountToShip => 'À expédier';

  @override
  String get accountShipped => 'Expédiées';

  @override
  String get accountToReview => 'À évaluer';

  @override
  String get accountReturns => 'Retours';

  @override
  String get accountMyActivity => 'Mon activité';

  @override
  String get accountPurchasing => 'Achats';

  @override
  String get accountPartRequests => 'Demandes de pièces';

  @override
  String get accountSavedParts => 'Pièces favorites';

  @override
  String get accountMyVehicles => 'Mes véhicules';

  @override
  String get accountSavedVehicles => 'Véhicules enregistrés';

  @override
  String get accountInvoices => 'Factures';

  @override
  String get accountQuickReorder => 'Commander à nouveau';

  @override
  String get accountForBusinesses => 'Pour les professionnels';

  @override
  String get accountSupport => 'Aide et informations';

  @override
  String get accountSettingsSupport => 'Réglages et assistance';

  @override
  String get accountHelp => 'Aide et assistance';

  @override
  String get accountTerms => 'Conditions d’utilisation';

  @override
  String get accountPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get accountAbout => 'À propos de Thriio';

  @override
  String get accountMyAccount => 'Mon compte';

  @override
  String get accountPersonalInfo => 'Informations personnelles';

  @override
  String get accountSavedAddresses => 'Adresses enregistrées';

  @override
  String get accountBusinessManagement => 'Gestion de l’entreprise';

  @override
  String get accountWorkshopInfo => 'Informations sur l’atelier';

  @override
  String get accountRepresentative => 'Coordonnées du représentant';

  @override
  String get accountRegistrationVat => 'Immatriculation et TVA';

  @override
  String get accountBillingDelivery =>
      'Adresses de facturation et de livraison';

  @override
  String get accountNotificationPrefs => 'Préférences de notification';

  @override
  String get accountPrivacySecurity => 'Confidentialité et sécurité';

  @override
  String get accountEditProfile => 'Modifier le profil';

  @override
  String get accountTypePersonal => 'Compte particulier';

  @override
  String get accountTypeWorkshop => 'Acheteur atelier';

  @override
  String get accountTypeSeller => 'Compte vendeur';

  @override
  String get accountSignIn => 'Se connecter';

  @override
  String get accountSignInPrompt =>
      'Connectez-vous pour profiter pleinement de Thriio';

  @override
  String get accountAllOrders => 'Toutes';

  @override
  String get accountNotProvided => 'Non renseigné';

  @override
  String get accountTryAgain => 'Réessayer';

  @override
  String get authSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get accountProfileSaved => 'Votre profil a été mis à jour.';

  @override
  String get accountProfileSentForApproval =>
      'Envoyé à l’équipe Thriio pour validation. Nous vous préviendrons ici et par e-mail.';

  @override
  String get accountProfilePending =>
      'Une modification de votre nom ou de votre téléphone attend une validation. Vos informations restent inchangées jusque-là.';

  @override
  String get profileNameApproved => 'Votre nom a été mis à jour';

  @override
  String get profilePhoneApproved =>
      'Votre numéro de téléphone a été mis à jour';

  @override
  String get profileBothApproved =>
      'Votre nom et votre numéro de téléphone ont été mis à jour';

  @override
  String get profileNameRefused => 'Votre nom n’a pas été modifié';

  @override
  String get profilePhoneRefused =>
      'Votre numéro de téléphone n’a pas été modifié';

  @override
  String get profileBothRefused =>
      'Votre nom et votre numéro de téléphone n’ont pas été modifiés';

  @override
  String get profileChangeApprovedBody =>
      'L’équipe Thriio a validé votre modification.';

  @override
  String get profileChangeRefusedBody =>
      'L’équipe Thriio a refusé votre modification. Vos informations restent inchangées.';

  @override
  String profileNewName(String name) {
    return 'Nouveau nom : $name';
  }

  @override
  String profileNewPhone(String phone) {
    return 'Nouveau numéro : $phone';
  }

  @override
  String profileChangeReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get profileChangeOk => 'OK';

  @override
  String get accountNameRequired => 'Saisissez votre nom complet';

  @override
  String get accountEmailLocked =>
      'C’est l’adresse avec laquelle vous vous connectez, elle ne peut pas être modifiée ici.';

  @override
  String get accountSaveChanges => 'Enregistrer';

  @override
  String get accountPhone => 'Numéro de téléphone';

  @override
  String get accountWorkshopName => 'Nom de l’atelier';

  @override
  String get accountCompanyNumber => 'SIRET / numéro d’entreprise';

  @override
  String get accountVatNumber => 'Numéro de TVA';

  @override
  String get accountAddress => 'Adresse';

  @override
  String get accountBillingAddress => 'Adresse de facturation';

  @override
  String get accountDeliveryAddress => 'Adresse de livraison';

  @override
  String get accountEmptyOrders =>
      'Vous n’avez pas encore passé de commande. Elles apparaîtront ici.';

  @override
  String get accountEmptyToPay => 'Aucune commande en attente de paiement.';

  @override
  String get accountEmptyToShip => 'Aucune commande en attente d’expédition.';

  @override
  String get accountEmptyShipped => 'Aucune commande en cours de livraison.';

  @override
  String get accountEmptyToReview => 'Aucune commande à évaluer.';

  @override
  String get accountEmptyReturns => 'Vous n’avez aucun retour.';

  @override
  String get accountEmptyInvoices =>
      'Aucune facture pour le moment. Elles apparaîtront ici après votre première commande.';

  @override
  String get accountEmptyQuickReorder =>
      'Les pièces déjà achetées apparaîtront ici pour les recommander en un geste.';

  @override
  String get accountEmptyVehicles =>
      'Aucun véhicule enregistré. Vos véhicules enregistrés vous aideront à trouver plus vite les pièces compatibles.';

  @override
  String get accountEmptySavedParts =>
      'Aucune pièce favorite. Les pièces que vous enregistrez apparaîtront ici.';

  @override
  String get accountEmptyRequests =>
      'Vous n’avez encore fait aucune demande de pièce.';

  @override
  String get accountEmptyAddresses => 'Aucune adresse enregistrée.';

  @override
  String get accountLegalPending =>
      'Ce document est en cours de rédaction et sera publié ici avant le lancement de Thriio.';

  @override
  String get accountNotifyOrders => 'Suivi des commandes';

  @override
  String get accountNotifyOrdersBody =>
      'Paiement, expédition et livraison de vos commandes';

  @override
  String get accountNotifyRequests => 'Demandes de pièces';

  @override
  String get accountNotifyRequestsBody => 'Réponses à vos demandes de pièces';

  @override
  String get accountNotifyOffers => 'Offres et actualités';

  @override
  String get accountNotifyOffersBody => 'Promotions et nouveautés de Thriio';

  @override
  String get accountSignInSecurity => 'Connexion et sécurité';

  @override
  String get accountSignInMethod => 'Comment vous vous connectez';

  @override
  String get accountSignInMethodBody =>
      'Avec votre mot de passe si vous en avez créé un, un code à usage unique envoyé par e-mail, ou Google.';

  @override
  String get accountYourData => 'Vos données';

  @override
  String get accountWhatWeStore => 'Ce que Thriio conserve';

  @override
  String get accountWhatWeStoreBody =>
      'Votre nom, votre e-mail et votre numéro de téléphone. Pour les ateliers, également le nom de l’entreprise, les numéros d’entreprise et de TVA, et les adresses.';

  @override
  String get accountYourRights => 'Vos droits';

  @override
  String get accountYourRightsBody =>
      'Conformément au RGPD, vous pouvez demander à consulter, corriger, exporter ou supprimer vos données personnelles.';

  @override
  String get accountAboutBody =>
      'Thriio est une place de marché de pièces automobiles. Elle aide les ateliers et les conducteurs à trouver la bonne pièce et les met en relation avec des vendeurs.';

  @override
  String get helpLoginQ => 'Comment me connecter ?';

  @override
  String get helpLoginA =>
      'Saisissez votre e-mail et touchez Continuer. Si vous avez créé un mot de passe, saisissez-le ; sinon nous vous enverrons un code à 4 chiffres. Vous pouvez aussi utiliser Google. Créez ou réinitialisez un mot de passe dans Gérer le profil.';

  @override
  String get helpCodeQ => 'Je n’ai pas reçu mon code';

  @override
  String get helpCodeA =>
      'Vérifiez vos courriers indésirables et l’adresse e-mail saisie. Vous pouvez demander un nouveau code après 2 minutes. Un code est valable 5 minutes.';

  @override
  String get helpProfileQ => 'Comment modifier mon nom ou mon numéro ?';

  @override
  String get helpProfileA =>
      'Ouvrez l’onglet Compte et touchez Gérer le profil, puis Coordonnées du représentant. Sur un compte particulier, touchez Modifier le profil.';

  @override
  String get helpLanguageQ => 'Comment changer de langue ?';

  @override
  String get helpLanguageA =>
      'Touchez le bouton EN ou FR en haut de l’onglet Accueil ou Compte.';

  @override
  String get helpSiretQ => 'Pourquoi mon SIRET est-il déjà enregistré ?';

  @override
  String get helpSiretA =>
      'Chaque établissement ne peut avoir qu’un seul compte Thriio. Vérifiez le numéro, ou connectez-vous avec l’e-mail utilisé lors de son inscription.';

  @override
  String get accountManageProfile => 'Gérer le profil';

  @override
  String get accountBusinessDetails => 'Informations professionnelles';

  @override
  String get accountAddresses => 'Adresses';

  @override
  String get accountEmailVerified => 'E-mail vérifié';

  @override
  String get accountChangesSaved => 'Vos modifications ont été enregistrées.';

  @override
  String get accountCountryLocked =>
      'Le pays est défini lors de l’inscription de l’atelier.';

  @override
  String get accountNoWorkshop => 'Ce compte n’a aucune information d’atelier.';

  @override
  String get authAccountNotFound =>
      'Cette adresse e-mail n\'est pas enregistrée. Vérifiez l\'adresse ou créez un compte depuis l\'onglet Compte.';

  @override
  String get legalDraftNotice =>
      'Version provisoire. Ce texte est en attente de relecture juridique et sera modifié avant le lancement de Thriio.';

  @override
  String get photoProfile => 'Photo de profil';

  @override
  String get photoWorkshopLogo => 'Logo du garage';

  @override
  String get photoTake => 'Prendre une photo';

  @override
  String get photoChoose => 'Choisir dans la galerie';

  @override
  String get photoUploadFile => 'Importer un fichier';

  @override
  String get photoRemove => 'Supprimer la photo';

  @override
  String get photoSaved => 'Photo enregistrée';

  @override
  String get photoRemoved => 'Photo supprimée';

  @override
  String get photoInvalid =>
      'Choisissez une photo JPG, PNG, WebP ou HEIC de moins de 8 Mo.';

  @override
  String get photoNeedsServer =>
      'Les photos nécessitent le serveur Thriio. Lancez l’app avec dev.json.';

  @override
  String get photoNoAccess =>
      'Autorisez l’accès à l’appareil photo ou à vos photos dans les réglages, puis réessayez.';

  @override
  String get cartSellerNotAllowed =>
      'Un compte vendeur ne peut pas acheter de pièces. Utilisez un compte particulier ou garage.';

  @override
  String get sellerRegTitle => 'Inscription du garage';

  @override
  String get sellerRegSubtitle =>
      'Inscrivez votre garage / entreprise et commencez à vendre sur Thriio.';

  @override
  String get sellerStepDetails => 'Entreprise';

  @override
  String get sellerStepVerification => 'Vérification';

  @override
  String get sellerBusinessInfoTitle => 'Informations sur l\'entreprise';

  @override
  String get sellerBusinessInfoSubtitle =>
      'Parlez-nous de votre garage / entreprise.';

  @override
  String get sellerBusinessName => 'Nom de l\'entreprise';

  @override
  String get sellerBusinessNameHint => 'ex. Lyon Auto Garage';

  @override
  String get sellerBusinessType => 'Type d\'entreprise';

  @override
  String get sellerTypePartsStore => 'Magasin de pièces auto';

  @override
  String get sellerTypeGarage => 'Garage et pièces';

  @override
  String get sellerTypeDismantler => 'Casse automobile';

  @override
  String get sellerTypeOther => 'Autre';

  @override
  String get sellerContactPerson => 'Personne à contacter';

  @override
  String get sellerBusinessEmail => 'E-mail professionnel';

  @override
  String get sellerBusinessPhone => 'Téléphone professionnel';

  @override
  String get sellerAddressTitle => 'Adresse de l\'entreprise';

  @override
  String get sellerAddressSubtitle =>
      'Où se trouve votre garage / entreprise ?';

  @override
  String get sellerCountry => 'Pays';

  @override
  String get sellerStreet => 'Adresse';

  @override
  String get sellerCity => 'Ville';

  @override
  String get sellerPostalCode => 'Code postal';

  @override
  String get sellerSecureTitle => 'Vos informations sont protégées';

  @override
  String get sellerSecureBody =>
      'Nous protégeons vos données et ne les utilisons que pour la vérification et la création du compte.';

  @override
  String get sellerSaveContinue => 'Enregistrer et continuer';

  @override
  String get sellerFinishLater => 'Enregistrer et terminer plus tard';

  @override
  String get sellerSavedForLater =>
      'Enregistré. Terminez la vérification quand vous voulez depuis l\'onglet Compte.';

  @override
  String get sellerAccountExistsBody =>
      'Cet e-mail a déjà un compte Thriio. Connectez-vous avec, ou utilisez un autre e-mail pour votre entreprise.';

  @override
  String get sellerVerifyTitle => 'Vérification de l\'entreprise';

  @override
  String get sellerVerifySubtitle =>
      'Vérifiez votre entreprise pour vendre en toute sécurité sur Thriio.';

  @override
  String get sellerDetailsCompleted => 'Informations complètes';

  @override
  String get sellerEditDetails => 'Modifier';

  @override
  String get sellerTaxTitle => 'Immatriculation et fiscalité';

  @override
  String get sellerRegistrationNumber => 'Numéro d\'immatriculation';

  @override
  String get sellerRegistrationHintFr => 'SIRET (14 chiffres)';

  @override
  String get sellerRegistrationHint => 'ex. BR/JA/2022/01567';

  @override
  String get sellerRegistrationInvalidFr =>
      'Saisissez le numéro SIRET à 14 chiffres.';

  @override
  String get sellerTaxStatus => 'Statut TVA';

  @override
  String get sellerVatRegistered => 'Assujetti à la TVA';

  @override
  String get sellerNotVatRegistered => 'Non assujetti à la TVA';

  @override
  String get sellerVatNumber => 'Numéro de TVA';

  @override
  String get sellerVatNumberHint => 'ex. FR44732829320';

  @override
  String get sellerDocsTitle => 'Documents de vérification';

  @override
  String get sellerDocsSubtitle =>
      'Téléversez les documents requis pour vérifier votre entreprise. (PDF, JPG, PNG)';

  @override
  String get sellerDocBusinessReg => 'Extrait Kbis / immatriculation';

  @override
  String get sellerDocBusinessRegHint =>
      'Justificatif d\'immatriculation de l\'entreprise';

  @override
  String get sellerDocTax => 'Attestation TVA / fiscale';

  @override
  String get sellerDocTaxHint => 'Attestation de TVA ou document fiscal';

  @override
  String get sellerDocId => 'Pièce d\'identité du représentant';

  @override
  String get sellerDocIdHint =>
      'Pièce d\'identité du gérant ou de la personne habilitée';

  @override
  String get sellerUpload => 'Téléverser';

  @override
  String get sellerUploaded => 'Téléversé';

  @override
  String get sellerViewDocument => 'Voir le document';

  @override
  String get sellerDeleteDocument => 'Supprimer le document';

  @override
  String get sellerDeleteConfirm =>
      'Supprimer ce document ? Vous pourrez en téléverser un autre ensuite.';

  @override
  String get sellerDelete => 'Supprimer';

  @override
  String get sellerCancel => 'Annuler';

  @override
  String get sellerConfirmText =>
      'Je confirme que les informations fournies sont exactes et complètes, et j\'accepte les';

  @override
  String get sellerTermsLink => 'Conditions générales vendeur Thriio';

  @override
  String get sellerConfirmRequired => 'Veuillez confirmer pour continuer.';

  @override
  String get sellerSubmit => 'Envoyer pour vérification';

  @override
  String get sellerSubmitted =>
      'Demande envoyée. Nous vous prévenons dès qu\'elle est examinée.';

  @override
  String get sellerDocsFooter =>
      'Vos documents sont conservés de façon privée et servent uniquement à la vérification.';

  @override
  String get sellerFileInvalid => 'Choisissez un fichier PDF, JPG ou PNG.';

  @override
  String get sellerFileTooLarge => 'Ce fichier dépasse 10 Mo.';

  @override
  String get sellerDocumentsMissing =>
      'Téléversez les trois documents avant d\'envoyer.';

  @override
  String get sellerDocumentsRejected =>
      'Téléversez à nouveau chaque document refusé avant d\'envoyer.';

  @override
  String get sellerApplicationLocked =>
      'Votre demande est en cours d\'examen et ne peut pas être modifiée.';

  @override
  String get sellerViewNeedsServer =>
      'Les documents ne s\'ouvrent que lorsque l\'application est connectée au serveur Thriio.';

  @override
  String get sellerStatusTitle => 'Statut de vérification';

  @override
  String get sellerStatusSubtitle =>
      'Suivez la vérification de votre entreprise et les éléments requis.';

  @override
  String sellerApplicationId(String id) {
    return 'N° de demande : $id';
  }

  @override
  String get sellerChipDraft => 'Non envoyée';

  @override
  String get sellerChipUnderReview => 'En cours d\'examen';

  @override
  String get sellerChipVerified => 'Vérifiée';

  @override
  String get sellerChipRejected => 'Action requise';

  @override
  String get sellerTimelineSubmitted => 'Envoyée';

  @override
  String get sellerTimelineReview => 'En examen';

  @override
  String get sellerTimelineVerified => 'Vérifiée';

  @override
  String get sellerTimelineInProgress => 'En cours';

  @override
  String get sellerBannerReviewTitle => 'Votre demande est en cours d\'examen';

  @override
  String get sellerBannerReviewBody =>
      'Notre équipe examine les informations et documents envoyés. Nous vous préviendrons dès que la vérification sera terminée.';

  @override
  String get sellerBannerVerifiedTitle => 'Votre entreprise est vérifiée';

  @override
  String get sellerBannerVerifiedBody =>
      'Félicitations ! Vous pouvez maintenant vendre sur Thriio.';

  @override
  String get sellerBannerRejectedTitle => 'Votre demande doit être modifiée';

  @override
  String get sellerBannerRejectedBody =>
      'Certaines informations ou certains documents n\'ont pas pu être vérifiés. Mettez-les à jour et renvoyez la demande.';

  @override
  String get sellerBannerDraftTitle =>
      'Votre demande n\'est pas encore envoyée';

  @override
  String get sellerBannerDraftBody =>
      'Ajoutez vos informations d\'immatriculation et vos documents, puis envoyez-les pour vérification.';

  @override
  String get sellerUpdateApplication => 'Mettre à jour la demande';

  @override
  String get sellerSubmittedDocs => 'Documents envoyés';

  @override
  String get sellerDocPending => 'En attente';

  @override
  String get sellerDocApproved => 'Validé';

  @override
  String get sellerDocRejected => 'Refusé';

  @override
  String get sellerBackHome => 'Retour à l\'accueil';

  @override
  String get sellerNeedHelp => 'Besoin d\'aide ?';

  @override
  String get sellerContactSupport => 'Contacter le support Thriio';

  @override
  String get sellerAccountVerification => 'Vérification vendeur';

  @override
  String get sellerLoadError => 'Impossible de charger votre demande vendeur.';

  @override
  String get sellerRetry => 'Réessayer';

  @override
  String get cartTitle => 'Panier';

  @override
  String get cartSubtotal => 'Sous-total';

  @override
  String get cartPaymentLater =>
      'Le paiement ne se fait pas encore dans l\'application : le vendeur vous contactera pour l\'organiser.';

  @override
  String get cartCheckout => 'Commander';

  @override
  String get cartEmpty => 'Votre panier est vide';

  @override
  String get cartBrowse => 'Voir les pièces';

  @override
  String get cartDecrease => 'Diminuer la quantité';

  @override
  String get cartIncrease => 'Augmenter la quantité';

  @override
  String get cartRemove => 'Retirer du panier';

  @override
  String get cartRemoveConfirm => 'Voulez-vous vraiment retirer cet article ?';

  @override
  String get cartRemoveAction => 'Retirer';

  @override
  String cartQuantity(int count) {
    return 'Quantité $count';
  }

  @override
  String get checkoutTitle => 'Commande';

  @override
  String get checkoutEmailTitle => 'Votre e-mail';

  @override
  String get checkoutEmailSubtitle =>
      'Nous vous envoyons un code à 4 chiffres. La prochaine fois, le même e-mail vous reconnecte avec vos adresses et commandes.';

  @override
  String get checkoutContinue => 'Continuer';

  @override
  String get checkoutWorkshopTitle => 'Vous achetez pour un garage ?';

  @override
  String get checkoutWorkshopBody =>
      'Les garages s\'inscrivent d\'abord, puis se connectent avec leur compte garage.';

  @override
  String get checkoutWelcomeBack => 'Bon retour ! Vous êtes connecté.';

  @override
  String get checkoutAddressTitle => 'Livraison';

  @override
  String checkoutAddressSubtitleNew(String email) {
    return 'Où livrer ? Cela crée votre compte pour $email.';
  }

  @override
  String get checkoutAddressSubtitle =>
      'Vos adresses sont enregistrées pour vos prochaines commandes.';

  @override
  String get checkoutRecipient => 'Nom complet';

  @override
  String get checkoutDeliveryAddress => 'Adresse de livraison';

  @override
  String get checkoutBillingSame => 'Adresse de facturation identique';

  @override
  String get checkoutBillingAddress => 'Adresse de facturation';

  @override
  String get checkoutSaveAddress => 'Continuer vers le récapitulatif';

  @override
  String get checkoutAccountCreated => 'Compte créé. Vous êtes connecté.';

  @override
  String checkoutSignedInAs(String name, String email) {
    return 'Commande au nom de $name ($email)';
  }

  @override
  String get checkoutItems => 'Articles';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutChange => 'Modifier';

  @override
  String get checkoutWorkshopAddressHint =>
      'Les adresses du garage se modifient dans Compte > Informations du garage.';

  @override
  String get checkoutPlaceOrder => 'Passer la commande';

  @override
  String checkoutOrderPlaced(String number) {
    return 'Commande $number passée. Retrouvez-la dans Mes commandes.';
  }

  @override
  String get checkoutPartUnavailable =>
      'Une pièce de votre panier n\'est plus disponible.';

  @override
  String get checkoutAddressRequired =>
      'Ajoutez d\'abord une adresse de livraison.';

  @override
  String get ordersGuest => 'Connectez-vous pour voir vos commandes.';

  @override
  String get orderStatusPlaced => 'Passée';

  @override
  String get orderStatusConfirmed => 'Confirmée';

  @override
  String get orderStatusShipped => 'Expédiée';

  @override
  String get orderStatusDelivered => 'Livrée';

  @override
  String get orderStatusCancelled => 'Annulée';

  @override
  String orderDeliverTo(String address) {
    return 'Livraison : $address';
  }

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get sellerOptional => '(facultatif)';

  @override
  String get loginPasswordTitle => 'Saisissez votre mot de passe';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordHint => 'Saisissez votre mot de passe';

  @override
  String get passwordRequired => 'Saisissez votre mot de passe';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get loginWithPassword => 'Se connecter';

  @override
  String get loginUseCodeInstead => 'Recevoir un code par e-mail';

  @override
  String get forgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get invalidCredentials =>
      'Mot de passe incorrect. Réessayez, ou utilisez Mot de passe oublié.';

  @override
  String get wrongCurrentPassword => 'Votre mot de passe actuel est incorrect.';

  @override
  String get forgotTitle => 'Mot de passe oublié ?';

  @override
  String get forgotSubtitle =>
      'Pas d\'inquiétude ! Saisissez votre adresse e-mail et nous vous enverrons un code pour réinitialiser votre mot de passe.';

  @override
  String get forgotEmailHint => 'Saisissez l\'e-mail de votre compte';

  @override
  String get forgotSend => 'Envoyer le code';

  @override
  String get forgotInfo =>
      'Nous enverrons un code à 4 chiffres à votre e-mail. Vérifiez votre boîte de réception (et les spams).';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get resetCodeTitle => 'Saisissez le code reçu';

  @override
  String get createPasswordTitle => 'Créer un nouveau mot de passe';

  @override
  String get createPasswordSubtitle =>
      'Choisissez un nouveau mot de passe sécurisé pour votre compte.';

  @override
  String get changePasswordTitle => 'Modifier le mot de passe';

  @override
  String get currentPasswordLabel => 'Mot de passe actuel';

  @override
  String get currentPasswordHint => 'Saisissez votre mot de passe actuel';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get newPasswordHint => 'Saisissez le nouveau mot de passe';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get confirmPasswordHint => 'Saisissez-le à nouveau';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get passwordTooWeak => 'Respectez toutes les règles ci-dessous';

  @override
  String get passwordStrength => 'Sécurité du mot de passe :';

  @override
  String get passwordStrengthWeak => 'Faible';

  @override
  String get passwordStrengthFair => 'Moyen';

  @override
  String get passwordStrengthGood => 'Bon';

  @override
  String get passwordStrengthStrong => 'Fort';

  @override
  String get passwordRuleLength => '8 caractères ou plus';

  @override
  String get passwordRuleUpper => 'Lettre majuscule (A–Z)';

  @override
  String get passwordRuleLower => 'Lettre minuscule (a–z)';

  @override
  String get passwordRuleNumber => 'Chiffre (0–9)';

  @override
  String get passwordRuleSpecial => 'Caractère spécial (!@#\$%^)';

  @override
  String get updatePassword => 'Mettre à jour';

  @override
  String get passwordCreated =>
      'Mot de passe créé. Vous pouvez maintenant l\'utiliser pour vous connecter.';

  @override
  String get passwordUpdated => 'Mot de passe mis à jour';

  @override
  String get passwordResetDone =>
      'Mot de passe réinitialisé. Vous êtes connecté.';

  @override
  String get manageCreatePassword => 'Créer un mot de passe';

  @override
  String get manageCreatePasswordSubtitle =>
      'Connectez-vous avec votre e-mail et un mot de passe';

  @override
  String get manageChangePassword => 'Modifier le mot de passe';

  @override
  String get manageChangePasswordSubtitle =>
      'Nécessite votre mot de passe actuel';

  @override
  String get manageForgotPassword => 'Mot de passe oublié';

  @override
  String get manageForgotPasswordSubtitle =>
      'Réinitialisez-le avec un code envoyé par e-mail';

  @override
  String get streetNumberLabel => 'Numéro';

  @override
  String get streetNumberHint => 'ex. 12';

  @override
  String get streetNumberInvalid => 'Saisissez un numéro, ex. 12 ou 12 bis';

  @override
  String get postalCodeCityMismatch =>
      'Ce code postal ne correspond pas à la ville';

  @override
  String get vatRequired => 'Saisissez le numéro de TVA';

  @override
  String get vatInvalid =>
      'Saisissez un numéro de TVA valide, ex. FR44732829320';

  @override
  String phoneInvalidCountry(String country, String code, String example) {
    return 'Saisissez un numéro valide ($country, $code), ex. $example';
  }

  @override
  String get phoneCountryCode => 'Indicatif pays';

  @override
  String get phoneRequired => 'Saisissez un numéro de téléphone';

  @override
  String get passwordTooManyAttempts =>
      'Trop de mots de passe incorrects. Attendez 15 minutes ou réinitialisez votre mot de passe.';

  @override
  String get accountPasswordSection => 'Mot de passe et connexion';

  @override
  String get accountRegistrationLocked =>
      'Le SIRET / numéro d\'entreprise et le numéro de TVA sont vérifiés à l\'inscription et ne peuvent pas être modifiés. S\'ils sont erronés, contactez le support.';

  @override
  String get resetVerifyTitle => 'Vérifiez vos e-mails';

  @override
  String get resetVerifySubtitle =>
      'Saisissez le code à 4 chiffres que nous vous avons envoyé. Vous choisirez ensuite votre nouveau mot de passe.';

  @override
  String get resetVerifyButton => 'Vérifier le code';

  @override
  String get authorizedIdLabel => 'Pièce d\'identité du représentant';

  @override
  String get authorizedIdHint =>
      'Carte d\'identité ou passeport du gérant ou d\'une personne habilitée. PDF, JPG ou PNG, 10 Mo max.';

  @override
  String get authorizedIdUpload => 'Importer';

  @override
  String get authorizedIdReplace => 'Remplacer';

  @override
  String get authorizedIdMissing =>
      'Importez la pièce d\'identité du gérant ou d\'une personne habilitée.';

  @override
  String get authorizedIdRequired =>
      'La pièce d\'identité du représentant est obligatoire. Importez-la et réessayez.';

  @override
  String get authorizedIdUploaded => 'Pièce importée';

  @override
  String get authorizedIdSaved => 'Votre pièce d\'identité a été mise à jour.';

  @override
  String get authorizedIdAddLater =>
      'Aucune pièce d\'identité enregistrée. Importez-la pour que nous puissions vérifier votre atelier.';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesSubtitle => 'Parcourir les catégories de pièces auto';

  @override
  String get categoriesSearchHint => 'Catégorie, pièce ou marque...';

  @override
  String categoriesNoMatch(String query) {
    return 'Aucune catégorie ne correspond à « $query ». Cherchez parmi toutes les pièces.';
  }

  @override
  String get categoriesSearchAll => 'Chercher toutes les pièces';

  @override
  String categoryItemCount(String count) {
    return '$count+ articles';
  }

  @override
  String get categoryCooling => 'Refroidissement';

  @override
  String get categoryTransmission => 'Transmission';

  @override
  String get categoryExhaust => 'Échappement';

  @override
  String get categoryInterior => 'Habitacle';

  @override
  String get categoryAccessories => 'Accessoires';

  @override
  String get categoryOilsFluids => 'Huiles et fluides';

  @override
  String get categoryAcHeating => 'Climatisation';

  @override
  String get categoryAll => 'Toutes les catégories';

  @override
  String get categoryAllSubtitle => 'Tout afficher';

  @override
  String get cartView => 'Voir le panier';

  @override
  String get cartGuestNote =>
      'Votre panier est conservé sur ce téléphone. Au paiement, vous vous connectez avec votre e-mail et il reste dans votre panier.';

  @override
  String partSaved(String name) {
    return '$name ajouté aux favoris';
  }

  @override
  String partUnsaved(String name) {
    return '$name retiré des favoris';
  }

  @override
  String get savedPartsView => 'Voir';

  @override
  String get savedPartsNote =>
      'Enregistrées sur ce téléphone. Elles restent quand vous vous connectez.';

  @override
  String get savedPartsInCart => 'Dans le panier';

  @override
  String get passwordMissingTag => 'Ajoutez votre mot de passe';

  @override
  String get passwordRecommendedTag => 'Recommandé';

  @override
  String get passwordAddAction => 'Ajouter';

  @override
  String get logoutNoPasswordBody =>
      'Vous n\'avez pas encore de mot de passe. Pour vous reconnecter, nous vous enverrons un code à 4 chiffres par e-mail. Ajoutez un mot de passe maintenant pour vous connecter plus vite la prochaine fois.';

  @override
  String get vehicleTitle => 'Choix du véhicule';

  @override
  String get vehicleSubtitle =>
      'Sélectionnez votre véhicule pour trouver les pièces compatibles';

  @override
  String get vehicleMake => 'Marque';

  @override
  String get vehicleModel => 'Modèle';

  @override
  String get vehicleYear => 'Année';

  @override
  String get vehicleEngine => 'Moteur';

  @override
  String get vehicleVariant => 'Version';

  @override
  String get vehicleSelect => 'Sélectionner';

  @override
  String get vehicleChooseAbove => 'Choisissez d\'abord le champ au-dessus';

  @override
  String get vehicleSelected => 'Véhicule sélectionné';

  @override
  String get vehicleFindParts => 'Trouver les pièces compatibles';

  @override
  String get vehicleSavedTitle => 'Vos véhicules enregistrés';

  @override
  String get vehicleManage => 'Gérer les véhicules';

  @override
  String get vehicleSavedEmpty =>
      'Les véhicules choisis sont enregistrés ici pour la prochaine fois.';

  @override
  String get vehicleMain => 'Véhicule principal';

  @override
  String get vehicleRemove => 'Retirer le véhicule';

  @override
  String get vehicleAdd => 'Ajouter un véhicule';

  @override
  String get vehicleChange => 'Modifier';

  @override
  String get vehicleTapToUse => 'Touchez un véhicule pour voir ses pièces.';

  @override
  String get vehicleFuelPetrol => 'Essence';

  @override
  String get vehicleFuelDiesel => 'Diesel';

  @override
  String get vehicleFuelHybrid => 'Hybride';

  @override
  String get passwordPromptShort =>
      'Ajoutez un mot de passe pour vous connecter plus vite';

  @override
  String get appTagline =>
      'Les bonnes pièces. Des connexions plus intelligentes.';

  @override
  String get welcomeTaglineLine1 => 'Les bonnes pièces.';

  @override
  String get welcomeTaglineLine2 => 'Des connexions plus intelligentes.';

  @override
  String get welcomeDescription =>
      'Trouvez des pièces automobiles de qualité, vendez en toute confiance et échangez avec des experts de confiance.';

  @override
  String get welcomeCreateAccount => 'Créer un compte';

  @override
  String get welcomeHeroImageLabel => 'Pièces automobiles et un véhicule bleu';

  @override
  String get onboardingIdentifyTitle => 'Identifiez les pièces grâce à l’IA';

  @override
  String get onboardingIdentifyDescription =>
      'Prenez une photo : notre IA identifie la pièce, vérifie la compatibilité et estime son prix.';

  @override
  String get onboardingIdentifyImageLabel =>
      'L’IA analyse et identifie un alternateur';

  @override
  String get onboardingFindTitle => 'Trouvez les bonnes pièces';

  @override
  String get onboardingFindDescription =>
      'Parcourez un large choix de pièces de qualité proposées par des vendeurs et des garages vérifiés.';

  @override
  String get onboardingSellTitle => 'Vendez en toute confiance';

  @override
  String get onboardingSellDescription =>
      'Publiez vos pièces détachées, gérez votre stock et touchez plus d’acheteurs facilement.';

  @override
  String get onboardingSellImageLabel =>
      'Un vendeur de pièces devant un garage';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get onboardingVerifiedSeller => 'Vendeur vérifié';

  @override
  String get onboardingSampleProduct => 'Alternateur complet';

  @override
  String get onboardingAddToCart => 'Ajouter au panier';

  @override
  String get placeholderRequestsTitle => 'Mes demandes de pièces';

  @override
  String get placeholderRegisterTitle => 'Créer un compte';

  @override
  String get placeholderBody =>
      'Cet écran sera développé lors d’une prochaine étape.';

  @override
  String get backToHome => 'Retour à l’accueil';

  @override
  String get routeNotFound => 'Page introuvable';

  @override
  String get routeGoHome => 'Aller à l’accueil';

  @override
  String get languageSelectTooltip => 'Choisir la langue';

  @override
  String get appLoading => 'Chargement…';

  @override
  String vehicleEditing(String name) {
    return 'Modification : $name';
  }

  @override
  String get vehicleCancelEdit => 'Annuler la modification';

  @override
  String get vehicleSaveChanges => 'Enregistrer les modifications';

  @override
  String get vehicleUpdated => 'Véhicule mis à jour';

  @override
  String get vehicleEdit => 'Modifier le véhicule';

  @override
  String get vehicleTapToEdit => 'Touchez pour modifier ce véhicule';

  @override
  String get myVehiclesTitle => 'Mes véhicules';

  @override
  String get myVehiclesSubtitle =>
      'Vos véhicules enregistrés pour une recherche de pièces rapide et précise';

  @override
  String get myVehiclesAdd => 'Ajouter un véhicule';

  @override
  String get myVehiclesDefault => 'Par défaut';

  @override
  String get myVehiclesSearch => 'Pièces compatibles';

  @override
  String get myVehiclesSetDefault => 'Définir par défaut';

  @override
  String get myVehiclesOptions => 'Options du véhicule';

  @override
  String get myVehiclesRemoveConfirm => 'Supprimer ce véhicule enregistré ?';

  @override
  String get myVehiclesEmpty =>
      'Aucun véhicule enregistré. Ajoutez un véhicule pour commencer.';

  @override
  String get myVehiclesWhyTitle => 'Pourquoi ajouter votre véhicule ?';

  @override
  String get myVehiclesWhyBody =>
      'Des pièces compatibles et précises, des recherches plus rapides et de meilleures recommandations.';

  @override
  String get searchTitle => 'Rechercher des pièces';

  @override
  String get searchSubtitle =>
      'Tapez une pièce, votre véhicule ou une référence OEM : une seule recherche comprend tout';

  @override
  String get searchOemHelp =>
      'La référence OEM identifie la pièce exacte. Elle figure sur la pièce d’origine, ou un concessionnaire la retrouve grâce à votre VIN (case E de la carte grise).';

  @override
  String get searchClearText => 'Effacer la recherche';

  @override
  String get searchHint => 'Pièce, véhicule ou référence OEM';

  @override
  String get searchRecentOem => 'Référence OEM';

  @override
  String get searchRecentWords => 'Recherche';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces',
      one: '1 pièce',
      zero: 'Aucune pièce',
    );
    return '$_temp0';
  }

  @override
  String searchUnderstoodVehicle(String vehicle) {
    return 'Pour $vehicle';
  }

  @override
  String searchUnderstoodYear(String year) {
    return 'Année $year';
  }

  @override
  String get searchRelaxed =>
      'Aucune pièce ne correspond à tous les mots. Voici celles qui correspondent à certains.';

  @override
  String get searchNoResultsTitle => 'Aucune pièce trouvée';

  @override
  String get searchNoResultsBody =>
      'Vérifiez l’orthographe, utilisez moins de mots ou cherchez avec la référence OEM.';

  @override
  String searchNoResultsVehicle(String vehicle) {
    return 'Aucune pièce n’est encore en vente pour $vehicle. Essayez sans le véhicule.';
  }

  @override
  String get searchErrorTitle => 'La recherche est indisponible';

  @override
  String get searchErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get searchRetry => 'Réessayer';

  @override
  String get searchEditQuery => 'Modifier la recherche';

  @override
  String get searchResultsTitle => 'Résultats';

  @override
  String get searchExamplesTitle => 'Exemples de recherche';

  @override
  String get searchExamplesHint => 'Essayez ces recherches';

  @override
  String get searchExampleAlternator => 'alternateur pour Toyota Corolla';

  @override
  String get searchExampleOil => 'huile moteur 5W-30';

  @override
  String searchExampleOem(String number) {
    return 'Réf. OEM $number';
  }

  @override
  String get searchExampleBumper => 'pare-chocs avant Corolla 2018';

  @override
  String get searchExampleAirFilter => 'filtre à air pour Honda Vezel';

  @override
  String get searchRecentTitle => 'Recherches récentes';

  @override
  String get searchClearAll => 'Tout effacer';

  @override
  String get searchRecentEmpty =>
      'Aucune recherche récente. Vos recherches apparaîtront ici.';

  @override
  String get searchRemoveRecent => 'Supprimer cette recherche';

  @override
  String searchRecentParts(String kind) {
    return 'Pièces • $kind';
  }

  @override
  String get searchKindAlternator => 'Alternateur';

  @override
  String get searchKindOilFilter => 'Filtre à huile';

  @override
  String get searchKindLighting => 'Éclairage';

  @override
  String get searchKindIgnition => 'Allumage';

  @override
  String get resultsTitle => 'Résultats de recherche';

  @override
  String resultsMatching(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces trouvées pour « $query »',
      one: '1 pièce trouvée pour « $query »',
      zero: 'Aucune pièce pour « $query »',
    );
    return '$_temp0';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$_temp0';
  }

  @override
  String get resultsVehicleMatched => 'Véhicule correspondant';

  @override
  String get resultsVehicleAllParts => 'Toutes les pièces';

  @override
  String get resultsChangeVehicle => 'Modifier';

  @override
  String get resultsNoVehicleTitle => 'Pour quel véhicule ?';

  @override
  String get resultsNoVehicleBody =>
      'Ajoutez-le pour voir les pièces compatibles.';

  @override
  String get resultsAddVehicle => 'Ajouter';

  @override
  String get resultsFilter => 'Filtrer';

  @override
  String resultsFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrer, $count actifs',
      one: 'Filtrer, 1 actif',
    );
    return '$_temp0';
  }

  @override
  String get resultsSortBy => 'Trier par';

  @override
  String get resultsSortNewest => 'Plus récents';

  @override
  String get resultsSortPriceLow => 'Prix croissant';

  @override
  String get resultsSortPriceHigh => 'Prix décroissant';

  @override
  String get resultsFits => 'Compatible';

  @override
  String get resultsCheckFit => 'À vérifier';

  @override
  String resultsOem(String number) {
    return 'Réf. OEM $number';
  }

  @override
  String get resultsVerifiedSeller => 'Vendeur vérifié';

  @override
  String get resultsPrevious => 'Précédent';

  @override
  String get resultsNext => 'Suivant';

  @override
  String resultsPage(int page) {
    return 'Page $page';
  }

  @override
  String get resultsNoneFiltered => 'Aucune pièce ne correspond à ces filtres.';

  @override
  String get resultsClearFilters => 'Effacer les filtres';

  @override
  String get resultsShowAllParts => 'Voir toutes les pièces';

  @override
  String get filterTitle => 'Filtrer les résultats';

  @override
  String get filterSubtitle =>
      'Affinez les résultats pour trouver la bonne pièce';

  @override
  String get filterPrice => 'Fourchette de prix';

  @override
  String get filterMinimum => 'Minimum';

  @override
  String get filterMaximum => 'Maximum';

  @override
  String get filterCondition => 'État';

  @override
  String get filterCompatibility => 'Compatibilité';

  @override
  String get filterSelected => 'Sélectionné';

  @override
  String filterOnlyFitting(int count) {
    return 'Uniquement les pièces compatibles ($count)';
  }

  @override
  String filterAllParts(int count) {
    return 'Afficher toutes les pièces ($count)';
  }

  @override
  String get filterNoVehicle =>
      'Ajoutez un véhicule pour ne voir que les pièces compatibles.';

  @override
  String get filterOther => 'Autres filtres';

  @override
  String get filterPartType => 'Type de pièce';

  @override
  String get filterAllTypes => 'Tous les types';

  @override
  String get filterClearAll => 'Tout effacer';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Appliquer ($count)',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get resultsInStock => 'En stock';

  @override
  String resultsDeliveryRange(int min, int max) {
    return '$min à $max jours';
  }

  @override
  String resultsDeliveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get filterBrand => 'Marque';

  @override
  String get filterAllBrands => 'Toutes les marques';

  @override
  String get partBrand => 'Marque';

  @override
  String get partDelivery => 'Livraison';

  @override
  String get partDeliveryNote =>
      'Jours ouvrés après la commande, selon le vendeur.';

  @override
  String get resultsSortRelevance => 'Pertinence';

  @override
  String sellerRatingLabel(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return 'Noté $rating sur 5, $_temp0';
  }

  @override
  String reviewStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get reviewRateSeller => 'Noter le vendeur';

  @override
  String reviewTitle(String seller) {
    return 'Comment s\'est passée votre commande chez $seller ?';
  }

  @override
  String get reviewCommentHint =>
      'Quelques mots pour les autres acheteurs (facultatif)';

  @override
  String get reviewSend => 'Envoyer';

  @override
  String get reviewFailed => 'Votre note n\'a pas été envoyée. Réessayez.';

  @override
  String get reviewYours => 'Votre note';

  @override
  String orderSoldBy(String seller) {
    return 'Vendu par $seller';
  }

  @override
  String get sellerNavDashboard => 'Tableau de bord';

  @override
  String get sellerNavListings => 'Annonces';

  @override
  String get sellerNavAddPart => 'Ajouter';

  @override
  String get sellerListingsSubtitle =>
      'Gérez vos pièces : statut, modification ou retrait de la vente.';

  @override
  String get sellerListingsFilterAll => 'Toutes';

  @override
  String get sellerListingsEmpty => 'Aucune annonce pour l’instant';

  @override
  String get sellerListingsEmptyBody =>
      'Ajoutez votre première pièce : un titre, quelques photos, le prix et les véhicules compatibles.';

  @override
  String get sellerListingsLoadFailed => 'Impossible de charger vos annonces.';

  @override
  String get sellerListingsNoPrice => 'Pas encore de prix';

  @override
  String get sellerListingsReady => 'Prête à publier';

  @override
  String sellerListingsToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments à compléter',
      one: '1 élément à compléter',
    );
    return '$_temp0';
  }

  @override
  String get aiStepPhotos => 'Photos';

  @override
  String get aiStepAnalysis => 'Analyse';

  @override
  String get aiStepReview => 'Vérifier';

  @override
  String get aiStepPackaging => 'Emballage';

  @override
  String get aiStepPublish => 'Publier';

  @override
  String aiStepLabel(int number, int total, String name) {
    return 'Étape $number sur $total : $name';
  }

  @override
  String get aiAnalysisCancel => 'Annuler l’analyse';

  @override
  String aiAnalysisPhotos(int count) {
    return 'Vos photos ($count)';
  }

  @override
  String aiFilledTitle(int filled, int total) {
    return '$filled informations sur $total remplies par l’IA';
  }

  @override
  String get aiFilledBody => 'Touchez un champ ci-dessous pour le modifier.';

  @override
  String get aiResetTitle => 'Revenir aux informations de l’IA ?';

  @override
  String get aiResetBody =>
      'Vos modifications du nom, de la marque, de la référence OEM, de la catégorie, de l’état et de la description seront remplacées. Le prix, la quantité, l’emplacement, les photos et les véhicules sont conservés.';

  @override
  String get aiResetConfirm => 'Rétablir';

  @override
  String get aiAnalysisTitle => 'Analyse IA en cours';

  @override
  String get aiAnalysisBody =>
      'Notre IA analyse les informations et les photos de votre pièce en arrière-plan.';

  @override
  String get aiAnalysisAnalyzing => 'Analyse...';

  @override
  String get aiAnalysisStepImages => 'Traitement des photos';

  @override
  String get aiAnalysisStepIdentify => 'Identification de la pièce';

  @override
  String aiAnalysisStepIdentified(String part) {
    return 'Identification de la pièce ($part)';
  }

  @override
  String get aiAnalysisStepQuality => 'Contrôle de la qualité des photos';

  @override
  String get aiAnalysisStepDetails => 'Vérification des informations';

  @override
  String get aiAnalysisStepCatalogue => 'Recherche dans le catalogue';

  @override
  String get aiAnalysisDone => 'Terminé';

  @override
  String get aiAnalysisRunning => 'En cours';

  @override
  String get aiAnalysisWaiting => 'En attente';

  @override
  String get aiAnalysisWaitTitle => 'Veuillez patienter';

  @override
  String get aiAnalysisWaitBody =>
      'Cela prend généralement quelques secondes. Nous vous préviendrons une fois l’analyse terminée.';

  @override
  String get aiAnalysisSamplePart => 'Phare';

  @override
  String get aiResultsTitle => 'Vérifier la pièce';

  @override
  String get aiResultsBody =>
      'Vérifiez ce que notre IA a trouvé et les véhicules compatibles.';

  @override
  String get aiResultsIdentified => 'Pièce identifiée';

  @override
  String get aiResultsConfidence => 'Fiabilité :';

  @override
  String aiResultsPhoto(int number) {
    return 'Photo $number';
  }

  @override
  String get aiResultsDetails => 'Informations détectées';

  @override
  String get aiResultsOem => 'Référence OEM';

  @override
  String get aiResultsEditTitle => 'Vous pouvez modifier';

  @override
  String get aiResultsEditBody =>
      'Vérifiez les informations détectées et corrigez-les si besoin avant de publier la pièce.';

  @override
  String get aiResultsUse => 'Utiliser ces infos';

  @override
  String get aiResultsPrice => 'Prix';

  @override
  String get aiResultsStorage => 'Emplacement de stockage';

  @override
  String get aiSampleCategory => 'Phares';

  @override
  String get aiSampleDescription =>
      'Bloc optique gauche pour Toyota, d’occasion et en bon état. Référence OEM 81170-02E60.';

  @override
  String get aiEditGenerated => 'Généré par l’IA (modifiable)';

  @override
  String get aiEditReset => 'Rétablir l’IA';

  @override
  String get aiEditDiscard =>
      'Vos modifications de ces informations seront perdues.';

  @override
  String get aiSampleTitle => 'Phare (côté gauche)';

  @override
  String get aiSamplePartName => 'Phare (gauche)';

  @override
  String get compatibilityTitle => 'Véhicules compatibles';

  @override
  String get compatibilityBody =>
      'Véhicules compatibles suggérés par l’IA d’après la référence OEM et les données de montage.';

  @override
  String get compatibilityOem => 'OEM :';

  @override
  String compatibilityVehicles(int count) {
    return 'Véhicules compatibles ($count)';
  }

  @override
  String get compatibilityHighMatch => 'Très fiable (IA)';

  @override
  String get compatibilityCompatible => 'Compatible';

  @override
  String get compatibilityNoteTitle => 'Remarque';

  @override
  String get compatibilityNote =>
      'La compatibilité repose sur la référence OEM et les données de montage. Vérifiez les informations du véhicule du client avant de vendre.';

  @override
  String get compatibilityEdit => 'Modifier';

  @override
  String get compatibilityContinue => 'Valider les véhicules';

  @override
  String get compatibilityEditTitle => 'Modifier les véhicules';

  @override
  String get compatibilityEditBody =>
      'Touchez un véhicule pour le sélectionner, retirez ceux qui ne conviennent pas ou ajoutez-en d’autres.';

  @override
  String get compatibilityAdded => 'Ajouté par vous';

  @override
  String get compatibilityEmpty =>
      'Aucun véhicule. Ajoutez ceux qui sont compatibles avec cette pièce.';

  @override
  String get compatibilitySampleTitle => 'Bloc optique (côté gauche)';

  @override
  String addPartVehiclesUnmatched(String vehicles) {
    return 'Nous n’avons pas pu ajouter automatiquement : $vehicles. Ajoutez les véhicules vous-même.';
  }

  @override
  String get packagingTitle => 'Infos d’emballage';

  @override
  String get packagingBody =>
      'Indiquez les dimensions, le poids et la manutention pour une livraison sûre.';

  @override
  String get packagingDimensions => 'Dimensions du colis';

  @override
  String get packagingDimensionsBody =>
      'Dimensions extérieures (après emballage).';

  @override
  String get packagingDimensionsInfo =>
      'Mesurez l’extérieur du carton fermé, à ses points les plus longs, larges et hauts.';

  @override
  String get packagingCm => 'cm';

  @override
  String get packagingInch => 'pouces';

  @override
  String get packagingKg => 'kg';

  @override
  String get packagingLength => 'Longueur';

  @override
  String get packagingWidth => 'Largeur';

  @override
  String get packagingHeight => 'Hauteur';

  @override
  String get packagingWeightTitle => 'Poids du colis';

  @override
  String get packagingWeightBody => 'Poids total, pièce et emballage compris.';

  @override
  String get packagingWeight => 'Poids';

  @override
  String get packagingInvalid => 'Entrez un nombre supérieur à 0';

  @override
  String get packagingTooLarge => 'Trop grand';

  @override
  String get packagingRequired => 'Obligatoire pour mettre la pièce en vente';

  @override
  String get packagingHandling => 'Manutention et emballage';

  @override
  String get packagingHandlingBody =>
      'Choisissez les options d’emballage et de manutention.';

  @override
  String get packagingStandard => 'Emballage standard';

  @override
  String get packagingStandardBody => 'Carton + papier bulle';

  @override
  String get packagingFragile => 'Article fragile';

  @override
  String get packagingFragileBody => 'Protection renforcée';

  @override
  String get packagingWater => 'Protection contre l’eau';

  @override
  String get packagingWaterBody => 'Résiste à l’humidité';

  @override
  String get packagingNotes => 'Consignes de manutention';

  @override
  String get packagingOptional => '(facultatif)';

  @override
  String get packagingNotesHint =>
      'Ex. : emballé avec du papier bulle dans un carton solide. À manipuler avec soin.';

  @override
  String get packagingSaveLater => 'Enregistrer pour plus tard';

  @override
  String get packagingContinue => 'Continuer vers le prix';

  @override
  String get packagingSaved => 'Enregistrée en brouillon dans vos annonces';

  @override
  String get priceTitle => 'Fixez votre prix';

  @override
  String get priceBody => 'Gardez le prix conseillé ou tapez le vôtre.';

  @override
  String priceCondition(String condition) {
    return 'État : $condition';
  }

  @override
  String get priceMarket => 'Analyse des prix du marché';

  @override
  String get priceLowest => 'Prix le plus bas';

  @override
  String get priceAverage => 'Prix moyen';

  @override
  String get priceHighest => 'Prix le plus haut';

  @override
  String get priceSuggested => 'Prix conseillé';

  @override
  String get priceSuggestedInfo =>
      'Ce n’est qu’un conseil : vous fixez toujours le prix final.';

  @override
  String get priceBest => 'Meilleur prix';

  @override
  String priceEstimate(int count) {
    return 'Estimation d’après $count annonces similaires et la demande actuelle.';
  }

  @override
  String priceEstimateCondition(int count, String condition) {
    return 'Estimation d’après $count annonces similaires, l’état de la pièce ($condition) et la demande actuelle.';
  }

  @override
  String get priceRange => 'Fourchette de prix';

  @override
  String get priceLow => 'Bas';

  @override
  String get priceHigh => 'Haut';

  @override
  String get priceRecommended => 'Conseillé';

  @override
  String get priceYours => 'Votre prix';

  @override
  String get priceDragHint => 'Faites glisser le repère pour changer le prix.';

  @override
  String get priceTipTitle => 'Conseil';

  @override
  String priceTip(String price) {
    return 'À $price, vous avez plus de chances de vendre vite, à un bon prix.';
  }

  @override
  String get priceUseSuggested => 'Utiliser ce prix';

  @override
  String get priceOwn => 'Votre prix (€)';

  @override
  String reviewVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compatible avec $count véhicules',
      one: 'Compatible avec 1 véhicule',
      zero: 'Aucun véhicule',
    );
    return '$_temp0';
  }

  @override
  String get reviewVehiclesCheck => 'Vérifiez ces véhicules';

  @override
  String priceContinue(String price) {
    return 'Continuer avec $price';
  }

  @override
  String get previewTitle => 'Aperçu de l’annonce';

  @override
  String get previewBody => 'Vérifiez votre annonce avant de la publier.';

  @override
  String get previewOpen => 'Voir l’aperçu';

  @override
  String get previewEdit => 'Modifier';

  @override
  String get previewDetails => 'Détails de l’annonce';

  @override
  String get previewPartNumber => 'Référence';

  @override
  String get previewQuantity => 'Quantité';

  @override
  String get previewVehicles => 'Véhicules compatibles';

  @override
  String previewShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get previewPackaging => 'Emballage et envoi';

  @override
  String get previewNoPackaging => 'Non renseigné (facultatif)';

  @override
  String get previewExpand => 'Agrandir la photo';

  @override
  String previewPhoto(int number, int count) {
    return 'Photo $number sur $count';
  }

  @override
  String get publishAddMissing => 'Compléter l’annonce';

  @override
  String get publishVehicles => 'Véhicules';

  @override
  String get publishPhotos => 'Photos';

  @override
  String publishMissing(String fields) {
    return 'À compléter : $fields.';
  }

  @override
  String publishUnmatched(String vehicles) {
    return 'Pas encore dans notre catalogue, donc non inclus : $vehicles.';
  }

  @override
  String get addPartAiTab => 'Mode IA';

  @override
  String get addPartManualTab => 'Manuel';

  @override
  String get addPartDiscardBody =>
      'Les photos et les informations ajoutées seront perdues.';

  @override
  String get addPartManualTitle => 'Saisie manuelle';

  @override
  String get addPartManualBody =>
      'Créez une annonce en saisissant vous-même les informations de la pièce, sans IA.';

  @override
  String get addPartSaveDraft => 'Brouillon';

  @override
  String get addPartDraftInvalid =>
      'Ajoutez un nom de pièce et corrigez les champs signalés pour enregistrer le brouillon.';

  @override
  String get addPartTitle => 'Ajouter une pièce';

  @override
  String get addPartBody =>
      'Mettez en vente une nouvelle pièce dans votre boutique et touchez plus d’acheteurs sur Thriio.';

  @override
  String get addPartInfoSection => 'Informations sur la pièce';

  @override
  String get addPartNameLabel => 'Nom de la pièce';

  @override
  String get addPartChoose => 'Choisir';

  @override
  String get addPartPricingSection => 'Prix';

  @override
  String get addPartDetailsSection => 'Détails du produit';

  @override
  String get addPartImagesSection => 'Photos du produit';

  @override
  String addPartImagesHint(int max) {
    return 'Ajoutez des photos nettes de la pièce ($max max). La première sert de couverture.';
  }

  @override
  String get addPartSubmit => 'Publier';

  @override
  String addPartSavedAsDraft(String reason) {
    return 'Enregistrée en brouillon. $reason';
  }

  @override
  String get listingStatusDraft => 'Brouillon';

  @override
  String get listingStatusPublished => 'En ligne';

  @override
  String get listingStatusReserved => 'Réservée';

  @override
  String get listingStatusSold => 'Vendue';

  @override
  String get listingStatusArchived => 'Archivée';

  @override
  String get listingConditionNew => 'Neuf';

  @override
  String get listingConditionUsed => 'Occasion';

  @override
  String get listingConditionRefurbished => 'Reconditionné';

  @override
  String get listingViewTitle => 'Annonce';

  @override
  String get listingTitleLabel => 'Titre';

  @override
  String get listingTitleHint => 'ex. Alternateur Valeo – Peugeot 208';

  @override
  String listingTooShort(int min) {
    return 'Au moins $min caractères';
  }

  @override
  String get listingPhotoCover => 'Couverture';

  @override
  String get listingPhotoAdd => 'Ajouter des photos';

  @override
  String get listingPhotoEdit => 'Modifier les photos';

  @override
  String get listingPhotoCamera => 'Prendre une photo';

  @override
  String get listingPhotoGallery => 'Choisir dans la galerie';

  @override
  String get listingPhotoFile => 'Importer un fichier';

  @override
  String get listingQuantityLabel => 'Quantité en stock';

  @override
  String listingQuantityInvalid(int max) {
    return 'De 1 à $max';
  }

  @override
  String listingStockCount(int count) {
    return '$count en stock';
  }

  @override
  String get listingPhotoRemove => 'Retirer la photo';

  @override
  String get listingCategoryLabel => 'Catégorie';

  @override
  String get listingCategoryPick => 'Choisir une catégorie';

  @override
  String get listingCategoryChosen => 'Catégorie choisie';

  @override
  String get listingCategorySearch => 'Rechercher une catégorie';

  @override
  String get listingConditionLabel => 'État';

  @override
  String get listingBrandLabel => 'Marque';

  @override
  String get listingBrandHint => 'ex. Valeo, Bosch';

  @override
  String get listingOemLabel => 'Référence OEM';

  @override
  String get listingOemHint => 'ex. 27060-0D120';

  @override
  String get listingDescriptionLabel => 'Description';

  @override
  String get listingDescriptionHint =>
      'État, kilométrage, ce qui est inclus, défauts éventuels…';

  @override
  String get listingStorageHint => 'ex. 1er étage - étagère gauche B2';

  @override
  String listingStorageTooLong(int max) {
    return '$max caractères au maximum.';
  }

  @override
  String get listingFitmentSection => 'Véhicules compatibles';

  @override
  String get listingFitmentHint =>
      'Ajoutez chaque modèle compatible : les acheteurs cherchent par véhicule.';

  @override
  String get listingFitmentAdd => 'Ajouter des véhicules';

  @override
  String listingFitmentRemove(String vehicle) {
    return 'Retirer $vehicle';
  }

  @override
  String get listingPriceSection => 'Prix et livraison';

  @override
  String get listingPriceLabel => 'Prix (€)';

  @override
  String get listingPriceInvalid => 'Indiquez un prix, ex. 49,90';

  @override
  String get listingPriceTooHigh => '100 000 € au maximum';

  @override
  String get listingDeliveryLabel => 'Délai de livraison (jours ouvrés)';

  @override
  String get listingDeliveryFrom => 'De';

  @override
  String get listingDeliveryTo => 'À';

  @override
  String listingDeliveryInvalid(int max) {
    return 'De 1 à $max jours, le premier sans dépasser le second';
  }

  @override
  String get listingRequiredPhoto => 'Ajoutez au moins une photo';

  @override
  String get listingRequiredCategory => 'Choisissez une catégorie';

  @override
  String get listingRequiredCondition => 'Choisissez l’état';

  @override
  String get listingRequiredBrand => 'Indiquez la marque';

  @override
  String get listingRequiredOem => 'Indiquez la référence OEM';

  @override
  String get listingRequiredFitment => 'Ajoutez au moins un véhicule';

  @override
  String get listingSaveDraft => 'Enregistrer le brouillon';

  @override
  String get listingPublish => 'Publier';

  @override
  String get listingSaved => 'Brouillon enregistré';

  @override
  String get listingPublished => 'Votre pièce est en vente';

  @override
  String get publishedTitle => 'Annonce publiée !';

  @override
  String get publishedBody =>
      'Votre pièce est maintenant en vente sur la marketplace Thriio.';

  @override
  String get publishedLiveBadge => 'En ligne';

  @override
  String get publishedLive =>
      'Votre annonce est en ligne et visible par les acheteurs.';

  @override
  String get publishedView => 'Voir l’annonce';

  @override
  String get publishedAddAnother => 'Ajouter une autre pièce';

  @override
  String get publishedMyListings => 'Voir mes annonces';

  @override
  String get updatedTitle => 'Annonce mise à jour !';

  @override
  String get updatedBody =>
      'Vos modifications sont enregistrées sur la marketplace Thriio.';

  @override
  String get updatedViewHint => 'Vérifiez vos modifications ou corrigez-les';

  @override
  String get previewSavedBody => 'Votre annonce, avec toutes ses informations.';

  @override
  String get editPartTitle => 'Modifier la pièce';

  @override
  String get editPartBodyAi =>
      'Vérifiez et corrigez les informations trouvées par l’IA.';

  @override
  String get editPartBody =>
      'Vérifiez et corrigez les informations de votre pièce.';

  @override
  String get editPartDetails => 'Informations de la pièce';

  @override
  String get editPartBrand => 'Fabricant / marque';

  @override
  String get editPartCategory => 'Catégorie';

  @override
  String get editPartUndo => 'Annuler';

  @override
  String get editPartSave => 'Enregistrer';

  @override
  String get editPartSaved =>
      'Modifications enregistrées. Votre pièce est en vente.';

  @override
  String editPartOffSale(String reason) {
    return 'Votre pièce n’est plus en vente pour l’instant : elle est gardée en brouillon. $reason';
  }

  @override
  String get listingUnpublish => 'Retirer de la vente';

  @override
  String get listingUnpublished => 'Retirée de la vente et gardée en brouillon';

  @override
  String get listingArchive => 'Archiver';

  @override
  String get listingArchiveConfirmTitle => 'Archiver cette annonce ?';

  @override
  String get listingArchiveConfirmBody =>
      'Elle sera retirée de la vente définitivement. Impossible d’annuler.';

  @override
  String get listingArchived => 'Annonce archivée';

  @override
  String get listingBannerReserved =>
      'Un acheteur est en train de payer cette pièce : elle ne peut pas être modifiée pour l’instant.';

  @override
  String get listingBannerSold => 'Vendue. Elle reste ici pour votre suivi.';

  @override
  String get listingBannerArchived =>
      'Archivée : retirée de la vente définitivement.';

  @override
  String get listingDiscardTitle => 'Quitter sans enregistrer ?';

  @override
  String get listingDiscardBody =>
      'Vos modifications de ce brouillon seront perdues.';

  @override
  String get listingDiscard => 'Quitter';

  @override
  String get listingKeepEditing => 'Continuer';

  @override
  String get listingNotVerifiedTitle => 'Vérification d’abord';

  @override
  String get listingErrorNotEditable => 'Seul un brouillon peut être modifié.';

  @override
  String get listingErrorIncomplete =>
      'Complétez les champs signalés pour publier.';

  @override
  String get listingErrorNotVerified =>
      'Vous pourrez publier une fois votre compte vendeur vérifié. Votre brouillon est enregistré.';

  @override
  String listingErrorTooManyPhotos(int max) {
    return '$max photos au maximum.';
  }

  @override
  String get listingErrorInvalidImage =>
      'Utilisez une photo JPG, PNG, WebP ou HEIC de moins de 8 Mo.';

  @override
  String get listingErrorWrongStatus =>
      'Cette annonce a changé entre-temps. Tirez vers le bas pour actualiser.';

  @override
  String get listingErrorCatalogue =>
      'Une catégorie ou un véhicule n’est plus disponible. Choisissez-en un autre.';

  @override
  String get listingCatalogueFailed => 'Impossible de charger la liste.';

  @override
  String get listingVehiclesTitle => 'Véhicules compatibles';

  @override
  String get listingVehiclesSearchMakes => 'Rechercher une marque';

  @override
  String listingVehiclesDone(int count) {
    return 'Valider ($count)';
  }

  @override
  String listingVehiclesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles choisis',
      one: '1 modèle choisi',
    );
    return '$_temp0';
  }

  @override
  String get listingVehiclesSearchModels => 'Modèle, génération ou année';

  @override
  String get listingVehiclesNoMatch =>
      'Aucun modèle ne correspond à votre recherche.';

  @override
  String get listingVehiclesNone =>
      'Aucun modèle pour cette marque pour l’instant.';

  @override
  String get sellerListingsTitle => 'Mon stock';

  @override
  String get inventorySearch => 'Nom, référence OEM ou marque…';

  @override
  String get inventoryClearSearch => 'Effacer la recherche';

  @override
  String get inventoryFilter => 'Trier et filtrer';

  @override
  String inventoryCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String inventoryOem(String number) {
    return 'OEM : $number';
  }

  @override
  String inventoryStock(int count) {
    return 'Stock : $count';
  }

  @override
  String inventorySoldOn(String date) {
    return 'Vendue le $date';
  }

  @override
  String get inventoryRemoveFilter => 'Retirer ce filtre';

  @override
  String get inventoryActions => 'Plus d’actions';

  @override
  String get inventoryAdd => 'Ajouter une annonce';

  @override
  String get inventoryNoMatch => 'Aucune pièce trouvée';

  @override
  String get inventoryShowAll => 'Voir toutes les pièces';

  @override
  String get inventorySort => 'Trier par';

  @override
  String get inventorySortNewest => 'Plus récentes';

  @override
  String get inventorySortPriceLow => 'Prix croissant';

  @override
  String get inventorySortPriceHigh => 'Prix décroissant';

  @override
  String get inventorySortStock => 'Stock le plus bas';

  @override
  String get inventoryAnyCondition => 'Tous';

  @override
  String get inventoryApply => 'Voir les pièces';

  @override
  String get sellerOrdersTitle => 'Commandes reçues';

  @override
  String get sellerNewListingTitle => 'Nouvelle annonce';

  @override
  String get sellerPayoutsTitle => 'Versements';

  @override
  String get sellerDashTitleLead => 'Tableau de bord';

  @override
  String get sellerDashTitleAccent => 'vendeur';

  @override
  String get sellerDashSubtitle => 'Gérez vos ventes, annonces et commandes.';

  @override
  String get sellerDashVerified => 'Vendeur vérifié';

  @override
  String get sellerDashVerificationPending => 'Vérification en cours';

  @override
  String get sellerDashVerificationRejected => 'Vérification refusée';

  @override
  String get sellerDashVerificationDraft => 'Vérification à terminer';

  @override
  String get sellerDashNotVerifiedBody =>
      'Vos pièces seront en vente dès que Thriio aura vérifié votre entreprise.';

  @override
  String get sellerDashSeeVerification => 'Voir la vérification';

  @override
  String get sellerDashTodaySales => 'Ventes du jour';

  @override
  String get sellerDashTotalOrders => 'Commandes';

  @override
  String get sellerDashOnSale => 'Annonces en ligne';

  @override
  String get sellerDashToShip => 'À expédier';

  @override
  String get sellerDashSalesSummary => 'Résumé des ventes';

  @override
  String get sellerDashTotalRevenue => 'Chiffre d\'affaires';

  @override
  String get sellerDashLast7Days => '7 derniers jours';

  @override
  String get sellerDashLast4Weeks => '4 dernières semaines';

  @override
  String get sellerDashVsYesterday => 'vs hier';

  @override
  String get sellerDashVsPrevious7Days => 'vs les 7 jours précédents';

  @override
  String get sellerDashVsPrevious4Weeks => 'vs les 4 semaines précédentes';

  @override
  String sellerDashChartLabel(String period, String total) {
    return 'Graphique des ventes, $period : $total';
  }

  @override
  String get sellerDashListingsOverview => 'Aperçu des annonces';

  @override
  String get sellerDashViewListings => 'Voir les annonces';

  @override
  String get sellerDashListingsOnSale => 'En ligne';

  @override
  String get sellerDashListingsReserved => 'Réservées';

  @override
  String get sellerDashListingsSold => 'Vendues';

  @override
  String get sellerDashListingsDrafts => 'Brouillons';

  @override
  String get sellerDashRecentOrders => 'Commandes récentes';

  @override
  String get sellerDashViewAllOrders => 'Toutes les commandes';

  @override
  String get sellerDashNoOrders =>
      'Aucune commande pour l\'instant. Elles apparaîtront ici.';

  @override
  String get sellerDashAwaitingPayment => 'En attente de paiement';

  @override
  String sellerDashMoreParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres pièces',
      one: '+1 autre pièce',
    );
    return '$_temp0';
  }

  @override
  String get sellerDashQuickActions => 'Actions rapides';

  @override
  String get sellerDashAddPart => 'Ajouter une pièce';

  @override
  String get sellerDashManageListings => 'Gérer les annonces';

  @override
  String get sellerDashTopCategory => 'Catégorie phare de la semaine';

  @override
  String sellerDashSoldThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces vendues en 7 jours',
      one: '1 pièce vendue en 7 jours',
    );
    return '$_temp0';
  }

  @override
  String get sellerDashNoTopCategory => 'Pas encore de vente cette semaine.';

  @override
  String get sellerDashThisWeek => 'Performance de la semaine';

  @override
  String get sellerDashVsLastWeek => 'vs les 7 jours précédents';

  @override
  String get sellerDashNoComparison =>
      'Pas encore assez de ventes pour comparer.';

  @override
  String get sellerDashSampleData =>
      'Chiffres d\'exemple : vous n\'êtes pas connecté à l\'API Thriio.';

  @override
  String get sellerDashLoadFailed =>
      'Votre tableau de bord n\'a pas pu être chargé.';
}
