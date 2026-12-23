import '../../../buyer/orders/domain/order.dart';
import '../../registration/domain/seller_application.dart';

/// The chart's span. The API's names are in [apiName].
enum DashboardPeriod {
  /// One bar a day.
  sevenDays('7d'),

  /// One bar a week.
  fourWeeks('4w');

  const DashboardPeriod(this.apiName);

  final String apiName;
}

/// The seller's home screen, from `GET /sellers/me/dashboard`. Money is in
/// cents; days are French calendar days.
class SellerDashboard {
  const SellerDashboard({
    required this.businessName,
    required this.status,
    this.rating,
    required this.todaySalesCents,
    required this.yesterdaySalesCents,
    required this.totalOrders,
    required this.ordersToShip,
    required this.listings,
    required this.sales,
    required this.week,
    required this.recentOrders,
    this.topCategory,
    this.isSample = false,
  });

  factory SellerDashboard.fromJson(Map<String, dynamic> json) {
    final seller = _map(json['seller']);
    final today = _map(json['today']);
    final orders = _map(json['orders']);
    final rating = seller['rating'];
    return SellerDashboard(
      businessName: (seller['businessName'] as String?) ?? '',
      status: SellerStatus.fromApi(seller['status'] as String?),
      rating: rating is Map ? SellerRatingSummary.fromJson(_map(rating)) : null,
      todaySalesCents: _int(today['salesCents']),
      yesterdaySalesCents: _int(today['yesterdaySalesCents']),
      totalOrders: _int(orders['total']),
      ordersToShip: _int(orders['toShip']),
      listings: ListingCounts.fromJson(_map(json['listings'])),
      sales: SalesSummary.fromJson(_map(json['sales'])),
      week: WeekSummary.fromJson(_map(json['week'])),
      recentOrders: [
        for (final item in json['recentOrders'] as List? ?? const [])
          if (item is Map) DashboardOrder.fromJson(_map(item)),
      ],
      topCategory: json['topCategory'] is Map
          ? TopCategory.fromJson(_map(json['topCategory']))
          : null,
    );
  }

  final String businessName;
  final SellerStatus status;

  /// Null until a buyer has rated the seller.
  final SellerRatingSummary? rating;

  final int todaySalesCents;
  final int yesterdaySalesCents;

  /// Paid orders, ever.
  final int totalOrders;

  /// Paid and waiting to be shipped.
  final int ordersToShip;

  final ListingCounts listings;
  final SalesSummary sales;

  /// The last 7 days against the 7 before, whatever the chart shows.
  final WeekSummary week;

  /// The latest three, newest first.
  final List<DashboardOrder> recentOrders;

  /// The category that sold most in the last 7 days; null without sales.
  final TopCategory? topCategory;

  /// Made-up figures, shown without a connection to the API.
  final bool isSample;

  /// Today against yesterday, in percent; null when yesterday had no sales.
  double? get todayChange =>
      percentChange(todaySalesCents, yesterdaySalesCents);
}

/// [now] against [before], in percent; null when there is nothing to
/// compare with.
double? percentChange(int now, int before) =>
    before == 0 ? null : (now - before) / before * 100;

class SellerRatingSummary {
  const SellerRatingSummary({required this.average, required this.count});

  factory SellerRatingSummary.fromJson(Map<String, dynamic> json) =>
      SellerRatingSummary(
        average: (json['average'] as num?)?.toDouble() ?? 0,
        count: _int(json['count']),
      );

  final double average;
  final int count;
}

/// The seller's listings by status. Each listing is one part, so there is
/// no stock count: a listing is on sale, held by an order, or sold.
class ListingCounts {
  const ListingCounts({
    required this.published,
    required this.reserved,
    required this.sold,
    required this.drafts,
  });

  factory ListingCounts.fromJson(Map<String, dynamic> json) => ListingCounts(
    published: _int(json['published']),
    reserved: _int(json['reserved']),
    sold: _int(json['sold']),
    drafts: _int(json['drafts']),
  );

  /// On sale.
  final int published;

  /// Held by an order that is not paid yet.
  final int reserved;
  final int sold;
  final int drafts;
}

class SalesSummary {
  const SalesSummary({
    required this.period,
    required this.totalCents,
    required this.previousTotalCents,
    required this.buckets,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) => SalesSummary(
    period: json['period'] == '4w'
        ? DashboardPeriod.fourWeeks
        : DashboardPeriod.sevenDays,
    totalCents: _int(json['totalCents']),
    previousTotalCents: _int(json['previousTotalCents']),
    buckets: [
      for (final item in json['buckets'] as List? ?? const [])
        if (item is Map) SalesBucket.fromJson(_map(item)),
    ],
  );

  final DashboardPeriod period;
  final int totalCents;

  /// The same span just before, for the comparison.
  final int previousTotalCents;

  /// Oldest first: 7 days or 4 weeks.
  final List<SalesBucket> buckets;

  double? get change => percentChange(totalCents, previousTotalCents);
}

class WeekSummary {
  const WeekSummary({
    required this.totalCents,
    required this.previousTotalCents,
  });

  factory WeekSummary.fromJson(Map<String, dynamic> json) => WeekSummary(
    totalCents: _int(json['totalCents']),
    previousTotalCents: _int(json['previousTotalCents']),
  );

  final int totalCents;
  final int previousTotalCents;

  double? get change => percentChange(totalCents, previousTotalCents);
}

/// One bar of the chart: a day, or a week from [start] to [end].
class SalesBucket {
  const SalesBucket({
    required this.start,
    required this.end,
    required this.amountCents,
  });

  factory SalesBucket.fromJson(Map<String, dynamic> json) => SalesBucket(
    start: _day(json['start']),
    end: _day(json['end'] ?? json['start']),
    amountCents: _int(json['amountCents']),
  );

  final DateTime start;
  final DateTime end;
  final int amountCents;
}

/// A recent order, as the dashboard lists it.
class DashboardOrder {
  const DashboardOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalCents,
    required this.buyerName,
    this.itemName,
    this.vehicle,
    this.itemCount = 1,
    this.imageUrl,
    this.imageAsset,
  });

  factory DashboardOrder.fromJson(Map<String, dynamic> json) {
    final item = _map(json['firstItem']);
    return DashboardOrder(
      id: json['id'] as String,
      orderNumber: (json['orderNumber'] as String?) ?? '',
      status: OrderStatus.fromApi(json['status'] as String?),
      totalCents: _int(json['totalCents']),
      buyerName: (json['buyerName'] as String?) ?? '',
      itemName: item['name'] as String?,
      vehicle: item['vehicle'] as String?,
      itemCount: _int(json['itemCount']),
      imageUrl: json['coverPhotoUrl'] as String?,
    );
  }

  final String id;

  /// "TH-000123".
  final String orderNumber;
  final OrderStatus status;
  final int totalCents;

  /// "K. Perera", or a workshop's name.
  final String buyerName;

  /// The first part of the order; null for an order without parts.
  final String? itemName;
  final String? vehicle;
  final int itemCount;

  /// The first part's photo from the API.
  final String? imageUrl;

  /// A picture shipped with the app, for the sample data.
  final String? imageAsset;
}

class TopCategory {
  const TopCategory({
    required this.slug,
    required this.nameEn,
    required this.nameFr,
    required this.imageSlug,
    required this.sold,
  });

  factory TopCategory.fromJson(Map<String, dynamic> json) => TopCategory(
    slug: (json['slug'] as String?) ?? '',
    nameEn: (json['nameEn'] as String?) ?? '',
    nameFr: (json['nameFr'] as String?) ?? '',
    imageSlug: (json['imageSlug'] as String?) ?? '',
    sold: _int(json['sold']),
  );

  final String slug;
  final String nameEn;
  final String nameFr;

  /// The app's category picture, `assets/images/categories/<imageSlug>.png`:
  /// a part type uses its top-level category's.
  final String imageSlug;

  /// Parts sold in the last 7 days.
  final int sold;

  String name(String languageCode) => languageCode == 'fr' ? nameFr : nameEn;
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

int _int(Object? value) => (value as num?)?.toInt() ?? 0;

/// "2026-12-23" as that calendar day.
DateTime _day(Object? value) {
  final parts = (value as String? ?? '').split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return DateTime(1970);
  return DateTime(parts[0]!, parts[1]!, parts[2]!);
}
