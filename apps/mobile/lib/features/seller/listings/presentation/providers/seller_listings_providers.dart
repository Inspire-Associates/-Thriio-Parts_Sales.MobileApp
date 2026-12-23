import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/config/app_config.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../common/auth/data/repositories/http_auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../data/listing_catalogue_repository.dart';
import '../../data/seller_listings_repository.dart';
import '../../domain/listing_catalogue.dart';
import '../../domain/seller_listing.dart';

/// The API when the app talks to it, otherwise sample listings in memory.
final sellerListingsRepositoryProvider = Provider<SellerListingsRepository>((
  ref,
) {
  final auth = ref.watch(authRepositoryProvider);
  if (auth is HttpAuthRepository) return HttpSellerListingsRepository(auth);
  return FakeSellerListingsRepository();
});

final listingCatalogueRepositoryProvider = Provider<ListingCatalogueRepository>(
  (ref) {
    if (!AppConfig.hasApi) return const FakeListingCatalogueRepository();
    return HttpListingCatalogueRepository(
      createApiClient(AppConfig.apiBaseUrl),
    );
  },
);

/// The seller's listings, newest first. Another account starts afresh.
final sellerListingsProvider = FutureProvider.autoDispose<List<SellerListing>>((
  ref,
) {
  ref.watch(currentUserProvider.select((user) => user?.email));
  return ref.watch(sellerListingsRepositoryProvider).list();
}, retry: (_, _) => null);

/// One listing, for its editor.
final sellerListingProvider = FutureProvider.autoDispose
    .family<SellerListing, String>((ref, id) {
      ref.watch(currentUserProvider.select((user) => user?.email));
      return ref.watch(sellerListingsRepositoryProvider).get(id);
    }, retry: (_, _) => null);

/// Kept while the app runs: the catalogue rarely changes.
final listingCategoriesProvider = FutureProvider<List<CatalogueCategory>>(
  (ref) => ref.watch(listingCatalogueRepositoryProvider).categories(),
  retry: (_, _) => null,
);

final listingMakesProvider = FutureProvider<List<VehicleMakeOption>>(
  (ref) => ref.watch(listingCatalogueRepositoryProvider).makes(),
  retry: (_, _) => null,
);

final listingModelsProvider = FutureProvider.autoDispose
    .family<List<VehicleModelOption>, String>(
      (ref, makeId) =>
          ref.watch(listingCatalogueRepositoryProvider).models(makeId),
      retry: (_, _) => null,
    );

/// A photo picked on the phone, ready to upload.
class PickedListingPhoto {
  const PickedListingPhoto({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

/// Where the photos of a part come from.
enum ListingPhotoSource { camera, gallery, file }

/// Largest photo the API takes.
const int maxListingPhotoBytes = 8 * 1024 * 1024;

/// Photo types the API takes, picked as files.
const List<String> listingPhotoExtensions = ['jpg', 'jpeg', 'png', 'webp'];

/// The camera, the gallery or the files; a seam so tests can hand over
/// photos.
abstract class ListingPhotoPicker {
  /// Up to [limit] photos; empty when the seller backs out. Throws a
  /// [ListingFailure] (invalidImage) when every file picked is too large.
  Future<List<PickedListingPhoto>> pick({
    required ListingPhotoSource source,
    required int limit,
  });
}

class DeviceListingPhotoPicker implements ListingPhotoPicker {
  const DeviceListingPhotoPicker();

  @override
  Future<List<PickedListingPhoto>> pick({
    required ListingPhotoSource source,
    required int limit,
  }) async {
    if (source == ListingPhotoSource.file) return _files(limit);
    final camera = source == ListingPhotoSource.camera;
    final picker = ImagePicker();
    // Shrunk on the phone first: less to upload, and iPhone HEIC photos
    // come back as JPEG.
    final List<XFile> files;
    if (camera) {
      final file = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      files = [?file];
    } else if (limit == 1) {
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      files = [?file];
    } else {
      files = await picker.pickMultiImage(
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        limit: limit,
      );
    }
    return [
      for (final file in files.take(limit))
        PickedListingPhoto(
          bytes: await file.readAsBytes(),
          filename: file.name,
        ),
    ];
  }

  /// Photos saved as files (on the phone, a drive, a computer). They are
  /// sent as they are, so ones over the API's limit are left out.
  Future<List<PickedListingPhoto>> _files(int limit) async {
    final files = limit == 1
        ? [
            ?await FilePicker.pickFile(
              type: FileType.custom,
              allowedExtensions: listingPhotoExtensions,
            ),
          ]
        : await FilePicker.pickFiles(
            type: FileType.custom,
            allowedExtensions: listingPhotoExtensions,
          );
    final picked = <PickedListingPhoto>[];
    for (final file in files) {
      if (picked.length == limit) break;
      final size = file.lengthSync() ?? await file.length();
      if (size != null && size > maxListingPhotoBytes) continue;
      picked.add(
        PickedListingPhoto(
          bytes: await file.readAsBytes(),
          filename: file.name,
        ),
      );
    }
    if (picked.isEmpty && files.isNotEmpty) {
      throw const ListingFailure(ListingFailureReason.invalidImage);
    }
    return picked;
  }
}

final listingPhotoPickerProvider = Provider<ListingPhotoPicker>(
  (ref) => const DeviceListingPhotoPicker(),
);
