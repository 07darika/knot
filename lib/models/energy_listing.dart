import "package:cloud_firestore/cloud_firestore.dart";

import "token_type.dart";

/// A sell listing in `listings/{id}`.
class EnergyListing {
  EnergyListing({
    required this.id,
    required this.sellerId,
    required this.sellerBusinessName,
    required this.tokenType,
    required this.quantity,
    required this.pricePerUnit,
    required this.latitude,
    required this.longitude,
    this.locationLabel,
    this.status = "active",
    this.createdAt,
  });

  final String id;
  final String sellerId;
  final String sellerBusinessName;
  final TokenType tokenType;
  final double quantity;
  final double pricePerUnit;
  final double latitude;
  final double longitude;
  final String? locationLabel;
  final String status;
  final DateTime? createdAt;

  bool get isActive => status == "active";

  double get totalRupees => quantity * pricePerUnit;

  Map<String, dynamic> toCreateMap() {
    return {
      "sellerId": sellerId,
      "sellerBusinessName": sellerBusinessName,
      "tokenType": tokenType.firestoreValue,
      "quantity": quantity,
      "pricePerUnit": pricePerUnit,
      "latitude": latitude,
      "longitude": longitude,
      "locationLabel": locationLabel,
      "status": status,
      "createdAt": FieldValue.serverTimestamp(),
    };
  }

  static EnergyListing fromDoc(String id, Map<String, dynamic> data) {
    final ts = data["createdAt"];
    DateTime? created;
    if (ts is Timestamp) {
      created = ts.toDate();
    }
    return EnergyListing(
      id: id,
      sellerId: data["sellerId"] as String? ?? "",
      sellerBusinessName: data["sellerBusinessName"] as String? ?? "Seller",
      tokenType: TokenType.fromFirestore(data["tokenType"] as String?),
      quantity: (data["quantity"] as num?)?.toDouble() ?? 0,
      pricePerUnit: (data["pricePerUnit"] as num?)?.toDouble() ?? 0,
      latitude: (data["latitude"] as num?)?.toDouble() ?? 0,
      longitude: (data["longitude"] as num?)?.toDouble() ?? 0,
      locationLabel: data["locationLabel"] as String?,
      status: data["status"] as String? ?? "active",
      createdAt: created,
    );
  }
}
