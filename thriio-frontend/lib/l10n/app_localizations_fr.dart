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
    return 'Panier, $count articles';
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
  String get categoryElectrical => 'Électrique';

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
      'Connectez-vous avec votre e-mail. Sans mot de passe.';

  @override
  String get loginContinue => 'Continuer';

  @override
  String get loginEmailHelp => 'Nous vous enverrons un code à 6 chiffres.';

  @override
  String get codeTitle => 'Vérifiez votre e-mail';

  @override
  String get codeFieldLabel => 'Code à 6 chiffres';

  @override
  String get codeVerify => 'Vérifier l\'e-mail';

  @override
  String get codeResend => 'Renvoyer le code';

  @override
  String get codeResent => 'Un nouveau code vous a été envoyé.';

  @override
  String get codeChangeEmail => 'Modifier l\'adresse e-mail';

  @override
  String get codeRequired => 'Saisissez le code à 6 chiffres';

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
      'Nous avons envoyé un code de vérification à 6 chiffres à';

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
  String get vatLabel => 'Numéro de TVA (facultatif)';

  @override
  String get vatHint => 'ex. FR12345678901';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get fullNameHint => 'Saisissez votre nom complet';

  @override
  String get emailAddressLabel => 'Adresse e-mail';

  @override
  String get phoneLabel => 'Numéro de téléphone (facultatif)';

  @override
  String get phoneHint => 'ex. +33 6 12 34 56 78';

  @override
  String get phoneInvalid => 'Saisissez un numéro valide';

  @override
  String get countryLabel => 'Pays / Région';

  @override
  String get addressLine1Label => 'Adresse';

  @override
  String get addressLine1Hint => 'Numéro et rue';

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
      'Cet e-mail est déjà utilisé par un compte Thriio. Utilisez une autre adresse.';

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
      'Avec un code à usage unique envoyé par e-mail, ou avec Google. Thriio n’a aucun mot de passe à voler ou à oublier.';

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
      'Saisissez votre e-mail et nous vous enverrons un code à 6 chiffres. Vous pouvez aussi utiliser Google. Il n’y a pas de mot de passe.';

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
}
