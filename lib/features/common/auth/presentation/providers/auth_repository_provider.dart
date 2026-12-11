import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/fake_auth_repository.dart';
import '../../domain/repositories/auth_repository.dart';

/// Swap [FakeAuthRepository] for the real API client when the backend is
/// ready. Tests override this provider.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FakeAuthRepository(),
);
