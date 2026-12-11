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
  String get codeTitle => 'Consultez vos e-mails';

  @override
  String codeSubtitle(String email) {
    return 'Saisissez le code à 6 chiffres envoyé à $email';
  }

  @override
  String get codeFieldLabel => 'Code à 6 chiffres';

  @override
  String get codeVerify => 'Vérifier et se connecter';

  @override
  String get codeResend => 'Renvoyer le code';

  @override
  String codeResendIn(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get codeResent => 'Un nouveau code vous a été envoyé.';

  @override
  String get codeChangeEmail => 'Modifier l\'e-mail';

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
}
