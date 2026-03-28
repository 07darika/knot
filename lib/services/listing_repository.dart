import "package:cloud_firestore/cloud_firestore.dart";

import "../models/energy_listing.dart";

class ListingRepository {
  ListingRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection("listings");

  /// Active listings only. Sorted client-side to avoid composite Firestore index.
  Stream<List<EnergyListing>> watchActiveListings() {
    return _col.where("status", isEqualTo: "active").snapshots().map((snap) {
      final list = snap.docs
          .map((d) => EnergyListing.fromDoc(d.id, d.data()))
          .toList()
        ..sort((a, b) {
          final ta = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final tb = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return tb.compareTo(ta);
        });
      return list;
    });
  }

  Future<String> createListing(EnergyListing listing) async {
    final doc = _col.doc();
    final row = EnergyListing(
      id: doc.id,
      sellerId: listing.sellerId,
      sellerBusinessName: listing.sellerBusinessName,
      tokenType: listing.tokenType,
      quantity: listing.quantity,
      pricePerUnit: listing.pricePerUnit,
      latitude: listing.latitude,
      longitude: listing.longitude,
      locationLabel: listing.locationLabel,
      status: listing.status,
      createdAt: listing.createdAt,
    );
    await doc.set(row.toCreateMap());
    return doc.id;
  }

  Future<void> markSold(String listingId) async {
    await _col.doc(listingId).update({"status": "sold"});
  }
}
