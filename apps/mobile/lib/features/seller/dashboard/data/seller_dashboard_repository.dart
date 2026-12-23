import '../../../buyer/orders/domain/order.dart';
import '../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../registration/domain/seller_application.dart';
import '../domain/seller_dashboard.dart';

/// The signed-in seller's dashboard.
abstract interface class SellerDashboardRepository {
  /// Throws on network or server errors, and for accounts that don't sell.
  Future<SellerDashboard> fetch(DashboardPeriod period);
}

/// `GET /sellers/me/dashboard` on the Thriio API.
class HttpSellerDashboardRepository implements SellerDashboardRepository {
  HttpSellerDashboardRepository(this._auth);

  final HttpAuthRepository _auth;

  @override
  Future<SellerDashboard> fetch(DashboardPeriod period) async =>
      SellerDashboard.fromJson(
        await _auth.authorized(
          'GET',
          '/sellers/me/dashboard?period=${period.apiName}',
        ),
      );
}

/// Without the API: made-up figures, marked [SellerDashboard.isSample].
class FakeSellerDashboardRepository implements SellerDashboardRepository {
  FakeSellerDashboardRepository({this.today, this.delay = Duration.zero});

  /// The chart's last day; today when null.
  final DateTime? today;
  final Duration delay;

  static const List<int> _days = [
    55000,
    76000,
    93000,
    124900,
    145000,
    184900,
    156800,
  ];
  static const List<int> _weeks = [620000, 700000, 715400, 835600];

  @override
  Future<SellerDashboard> fetch(DashboardPeriod period) async {
    await Future<void>.delayed(delay);
    final now = today ?? DateTime.now();
    final last = DateTime(now.year, now.month, now.day);
    final week = period == DashboardPeriod.fourWeeks;
    final amounts = week ? _weeks : _days;
    final size = week ? 7 : 1;

    return SellerDashboard(
      businessName: 'Garage Martin',
      status: SellerStatus.verified,
      rating: const SellerRatingSummary(average: 4.7, count: 18),
      todaySalesCents: 124900,
      yesterdaySalesCents: 111500,
      totalOrders: 86,
      ordersToShip: 4,
      listings: const ListingCounts(
        published: 41,
        reserved: 3,
        sold: 52,
        drafts: 6,
      ),
      sales: SalesSummary(
        period: period,
        totalCents: amounts.fold(0, (sum, amount) => sum + amount),
        previousTotalCents: week ? 2440000 : 716000,
        buckets: [
          for (var i = 0; i < amounts.length; i++)
            SalesBucket(
              start: DateTime(
                last.year,
                last.month,
                last.day - (amounts.length - i) * size + 1,
              ),
              end: DateTime(
                last.year,
                last.month,
                last.day - (amounts.length - 1 - i) * size,
              ),
              amountCents: amounts[i],
            ),
        ],
      ),
      week: const WeekSummary(totalCents: 835600, previousTotalCents: 716000),
      recentOrders: const [
        DashboardOrder(
          id: 'sample-1',
          orderNumber: 'TH-010492',
          status: OrderStatus.confirmed,
          totalCents: 1800,
          buyerName: 'C. Moreau',
          itemName: 'Filtre à huile',
          vehicle: 'Toyota Corolla',
          imageAsset: 'assets/images/search_parts/oil_filter.png',
        ),
        DashboardOrder(
          id: 'sample-2',
          orderNumber: 'TH-010491',
          status: OrderStatus.shipped,
          totalCents: 21000,
          buyerName: 'Atelier Lefèvre',
          itemName: 'Phare avant',
          vehicle: 'Honda Civic',
          imageAsset: 'assets/images/search_parts/headlight.png',
        ),
        DashboardOrder(
          id: 'sample-3',
          orderNumber: 'TH-010490',
          status: OrderStatus.delivered,
          totalCents: 36500,
          buyerName: 'J. Bernard',
          itemName: 'Alternateur',
          vehicle: 'Nissan X-Trail',
          imageAsset: 'assets/images/search_results/alternator_assembly.png',
        ),
      ],
      topCategory: const TopCategory(
        slug: 'oil_filters',
        nameEn: 'Oil filters',
        nameFr: 'Filtres à huile',
        imageSlug: 'filters',
        sold: 24,
      ),
      isSample: true,
    );
  }
}
