import 'package:flutter_test/flutter_test.dart';
import 'package:thriio/features/seller/listings/domain/seller_listing.dart';

void main() {
  test('storage location is sent only when the seller gives one', () {
    expect(
      const ListingChanges(storageLocation: '1st floor - left shelf B2')
          .toJson(),
      {'storageLocation': '1st floor - left shelf B2'},
    );
    // Not touched: the key is left out, so the saved place stays.
    expect(const ListingChanges(brand: 'Valeo').toJson(), {'brand': 'Valeo'});
    // Empty: sent, and the API clears it.
    expect(const ListingChanges(storageLocation: '').toJson(), {
      'storageLocation': '',
    });
  });

  test('reads the storage location from the API', () {
    final listing = SellerListing.fromJson({
      'id': 'l-1',
      'title': 'Headlight',
      'status': 'DRAFT',
      'storageLocation': '1st floor - left shelf B2',
    });
    expect(listing.storageLocation, '1st floor - left shelf B2');
  });
}
