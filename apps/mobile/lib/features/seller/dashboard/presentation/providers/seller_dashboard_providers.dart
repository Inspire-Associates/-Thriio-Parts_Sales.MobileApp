import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../data/seller_dashboard_repository.dart';
import '../../domain/seller_dashboard.dart';

/// The real API when the auth repository is the real one, else the sample.
final sellerDashboardRepositoryProvider = Provider<SellerDashboardRepository>((
  ref,
) {
  final auth = ref.watch(authRepositoryProvider);
  if (auth is HttpAuthRepository) return HttpSellerDashboardRepository(auth);
  return FakeSellerDashboardRepository();
});

/// The chart's span, chosen on the dashboard.
final dashboardPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      DashboardPeriodNotifier.new,
    );

class DashboardPeriodNotifier extends Notifier<DashboardPeriod> {
  @override
  DashboardPeriod build() => DashboardPeriod.sevenDays;

  void select(DashboardPeriod period) => state = period;
}

/// The dashboard for the chosen span, reloaded when the account changes.
final sellerDashboardProvider = FutureProvider.autoDispose<SellerDashboard>((
  ref,
) {
  ref.watch(currentUserProvider.select((user) => user?.email));
  final period = ref.watch(dashboardPeriodProvider);
  return ref.watch(sellerDashboardRepositoryProvider).fetch(period);
}, retry: (retryCount, error) => null);
