import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/postal_code_directory.dart';

/// Postal codes from `assets/data/postal_codes/*.csv`, loaded once.
final postalCodeDirectoryProvider = FutureProvider<PostalCodeDirectory>(
  (ref) => PostalCodeDirectory.loadFromAssets(rootBundle),
);
