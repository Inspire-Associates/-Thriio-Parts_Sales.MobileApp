import 'package:image_picker/image_picker.dart' show XFile;

import '../../ai_scan/domain/ai_identification.dart';
import '../../ai_scan/presentation/screens/ai_results_screen.dart'
    show AiResultsRequest;
import '../../ai_scan/domain/part_packaging.dart';
import '../data/listing_catalogue_repository.dart';
import '../data/seller_listings_repository.dart';
import '../domain/listing_catalogue.dart';
import '../domain/seller_listing.dart';
import 'providers/seller_listings_providers.dart';

/// Everything a new listing is created with, from the form or the AI flow.
class NewListing {
  const NewListing({
    required this.title,
    required this.description,
    required this.categoryId,
    required this.priceCents,
    required this.condition,
    required this.brand,
    required this.oemNumber,
    required this.quantity,
    required this.storageLocation,
    required this.fitments,
    required this.photos,
    this.packaging,
  });

  final String title;
  final String description;
  final String? categoryId;
  final int? priceCents;
  final ListingCondition? condition;
  final String brand;
  final String oemNumber;
  final int quantity;
  final String storageLocation;
  final List<ListingFitment> fitments;
  final List<PickedListingPhoto> photos;

  /// Null when the seller wasn't asked: the form by itself.
  final PartPackaging? packaging;

  Set<ListingField> get missing => missingForPublish(
    title: title,
    description: description,
    categoryId: categoryId,
    priceCents: priceCents,
    condition: condition,
    brand: brand,
    oemNumber: oemNumber,
    fitmentCount: fitments.length,
    photoCount: photos.length,
    hasParcel: packaging?.hasParcel ?? false,
  );

  /// As it will be once it is saved, for the preview.
  SellerListing get asListing => SellerListing(
    id: '',
    title: title,
    status: ListingStatus.draft,
    description: description,
    categoryId: categoryId,
    priceCents: priceCents,
    condition: condition,
    brand: brand,
    oemNumber: oemNumber,
    quantity: quantity,
    storageLocation: storageLocation,
    fitments: fitments,
    photos: [
      for (final (index, photo) in photos.indexed)
        ListingPhoto(id: '$index', bytes: photo.bytes),
    ],
    packaging: packaging ?? const PartPackaging(options: {}),
  );
}

/// Creates the draft, sends the photos and, with [publish], puts it on sale.
/// Throws a
/// [ListingFailure] when nothing was created; after that the draft is kept,
/// and `problem` tells why it isn't on sale.
Future<({SellerListing listing, ListingFailure? problem})> submitNewListing(
  SellerListingsRepository repository,
  NewListing part, {
  bool publish = true,
}) async {
  var listing = await repository.create(part.title.trim());
  try {
    listing = await repository.update(
      listing.id,
      ListingChanges(
        description: part.description.trim(),
        categoryId: part.categoryId,
        priceCents: part.priceCents,
        condition: part.condition,
        brand: part.brand.trim(),
        oemNumber: part.oemNumber.trim(),
        quantity: part.quantity,
        storageLocation: part.storageLocation.trim(),
        packaging: part.packaging,
        fitments: part.fitments,
      ),
    );
    for (final photo in part.photos) {
      listing = await repository.addPhoto(
        listing.id,
        photo.bytes,
        filename: photo.filename,
      );
    }
    if (publish) listing = await repository.publish(listing.id);
  } on ListingFailure catch (failure) {
    return (listing: listing, problem: failure);
  }
  return (listing: listing, problem: null);
}

/// `listing` is as the server has it now, also after a `problem`; the first
/// `photosSent` of the new photos are on it.
typedef SavedListing = ({
  SellerListing listing,
  int photosSent,
  ListingFailure? problem,
});

/// Saves what changed on a draft, and with [publish] puts it on sale. The API
/// only changes drafts, so a listing that is on sale leaves the sale for a
/// moment and comes back with the changes, or without them when they are
/// refused.
Future<SavedListing> saveListing(
  SellerListingsRepository repository,
  SellerListing listing, {
  required ListingChanges changes,
  Set<String> removedPhotos = const {},
  List<PickedListingPhoto> newPhotos = const [],
  bool publish = false,
}) async {
  final id = listing.id;
  var current = listing;
  var sent = 0;
  ListingFailure? problem;

  /// The server may have done more than it could tell.
  Future<void> look() async {
    try {
      current = await repository.get(id);
    } on ListingFailure {
      // What is known stays.
    }
  }

  final wasOnSale = listing.status == ListingStatus.published;
  if (wasOnSale) {
    try {
      current = await repository.unpublish(id);
    } on ListingFailure catch (failure) {
      await look();
      if (!current.isDraft) {
        return (listing: current, photosSent: 0, problem: failure);
      }
    }
  }

  Future<void> removePhotos() async {
    for (final photoId in removedPhotos) {
      current = await repository.removePhoto(id, photoId);
    }
  }

  try {
    if (!changes.isEmpty) current = await repository.update(id, changes);
    // The new ones first when there is room: nothing is lost if they fail.
    final room = current.photos.length + newPhotos.length <= maxListingPhotos;
    if (!room) await removePhotos();
    for (final photo in newPhotos) {
      current = await repository.addPhoto(
        id,
        photo.bytes,
        filename: photo.filename,
      );
      sent++;
    }
    if (room) await removePhotos();
  } on ListingFailure catch (failure) {
    problem = failure;
  }

  if (wasOnSale || (publish && problem == null)) {
    try {
      current = await repository.publish(id);
    } on ListingFailure catch (failure) {
      problem ??= failure;
    }
  }
  if (problem != null) await look();
  return (listing: current, photosSent: sent, problem: problem);
}

/// The files as the listing sends them. [names] keeps the filenames of the
/// photos that came from the listing; a file over the API limit is left out.
Future<List<PickedListingPhoto>> readListingPhotos(
  Iterable<XFile> files, [
  Map<XFile, String> names = const {},
]) async {
  final picked = <PickedListingPhoto>[];
  for (final file in files) {
    final bytes = await file.readAsBytes();
    if (bytes.length > maxListingPhotoBytes) continue;
    picked.add(
      PickedListingPhoto(
        bytes: bytes,
        filename: names[file] ?? (file.name.isEmpty ? 'part.jpg' : file.name),
      ),
    );
  }
  return picked;
}

/// The analysis names vehicles; the listing needs the catalogue's own. The
/// ones without a match are in `unmatched`: all of them when the catalogue
/// can't be reached.
Future<({List<ListingFitment> found, List<CompatibleVehicle> unmatched})>
matchVehicles(
  ListingCatalogueRepository catalogue,
  List<CompatibleVehicle> vehicles,
) async {
  final found = <ListingFitment>[];
  final unmatched = <CompatibleVehicle>[];
  if (vehicles.isEmpty) return (found: found, unmatched: unmatched);
  try {
    final makes = await catalogue.makes();
    final models = <String, List<VehicleModelOption>>{};
    for (final vehicle in vehicles) {
      final make = makes
          .where((m) => m.name.toLowerCase() == vehicle.make.toLowerCase())
          .firstOrNull;
      final model = make == null
          ? null
          : closestModel(
              models[make.id] ??= await catalogue.models(make.id),
              name: vehicle.model,
              yearFrom: vehicle.yearFrom,
              yearTo: vehicle.yearTo,
            );
      if (make == null || model == null) {
        unmatched.add(vehicle);
      } else {
        found.add(ListingFitment.of(make, model));
      }
    }
  } on ListingFailure {
    return (found: const <ListingFitment>[], unmatched: vehicles);
  }
  return (found: found, unmatched: unmatched);
}

/// What a part from the AI flow becomes in a listing: its category, vehicles
/// and photos looked up.
class PreparedListing {
  const PreparedListing({
    required this.categoryId,
    required this.fitments,
    required this.unmatched,
    required this.photos,
  });

  final String? categoryId;
  final List<ListingFitment> fitments;

  /// Ticked vehicles the catalogue doesn't have.
  final List<CompatibleVehicle> unmatched;
  final List<PickedListingPhoto> photos;

  NewListing listing(AiResultsRequest request) {
    final details = request.details;
    return NewListing(
      title: details.partName,
      description: details.description,
      categoryId: categoryId,
      priceCents: details.priceCents,
      condition: details.condition,
      brand: details.brand,
      oemNumber: details.oemNumber,
      quantity: details.quantity,
      storageLocation: details.storageLocation,
      fitments: fitments,
      photos: photos,
      packaging: details.packaging,
    );
  }
}

Future<PreparedListing> prepareListing(
  ListingCatalogueRepository catalogue,
  AiResultsRequest request,
) async {
  final details = request.details;
  var categoryId = details.categoryId;
  if (categoryId == null) {
    try {
      categoryId = (await catalogue.categories())
          .where((category) => category.slug == details.categorySlug)
          .firstOrNull
          ?.id;
    } on ListingFailure {
      // Missing, then: the form tries again and lets the seller choose.
    }
  }
  final vehicles = await matchVehicles(catalogue, request.tickedVehicles);
  final files = [for (final photo in request.photos) ?photo.file];
  return PreparedListing(
    categoryId: categoryId,
    fitments: {...request.tickedFitments, ...vehicles.found}.toList(),
    unmatched: vehicles.unmatched,
    photos: await readListingPhotos(files.take(maxListingPhotos)),
  );
}
