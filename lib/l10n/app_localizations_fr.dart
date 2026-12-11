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
}
