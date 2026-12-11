// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Thriio';

  @override
  String get welcome => 'Welcome to Thriio';

  @override
  String get login => 'Log In';

  @override
  String get createAccount => 'Create Account';

  @override
  String get browseAsGuest => 'Browse as Guest';

  @override
  String get workshopBuyer => 'Workshop Buyer';

  @override
  String get sellerCompany => 'Seller Company';
}
