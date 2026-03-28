import "package:cloud_firestore/cloud_firestore.dart";

import "token_type.dart";

/// Ledger row in `transactions/{id}` — append / update status only (no deletes).
class KnotTransaction {
  KnotTransaction({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.listingId,
    required this.tokenType,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalRupees,
    required this.status,
    this.timestamp,
  });

  final String id;
  final String buyerId;
  final String sellerId;
  final String listingId;
  final TokenType tokenType;
  final double quantity;
  final double pricePerUnit;
  final double totalRupees;

  /// pending_upi | escrow | completed | cancelled
  final String status;
  final DateTime? timestamp;

  Map<String, dynamic> toMap() {
    return {
      "buyerId": buyerId,
      "sellerId": sellerId,
      "listingId": listingId,
      "tokenType": tokenType.firestoreValue,
      "quantity": quantity,
      "pricePerUnit": pricePerUnit,
      "totalRupees": totalRupees,
      "status": status,
      "timestamp": timestamp ?? FieldValue.serverTimestamp(),
    };
  }

  static KnotTransaction fromDoc(String id, Map<String, dynamic> data) {
    final ts = data["timestamp"];
    DateTime? time;
    if (ts is Timestamp) {
      time = ts.toDate();
    }
    return KnotTransaction(
      id: id,
      buyerId: data["buyerId"] as String? ?? "",
      sellerId: data["sellerId"] as String? ?? "",
      listingId: data["listingId"] as String? ?? "",
      tokenType: TokenType.fromFirestore(data["tokenType"] as String?),
      quantity: (data["quantity"] as num?)?.toDouble() ?? 0,
      pricePerUnit: (data["pricePerUnit"] as num?)?.toDouble() ?? 0,
      totalRupees: (data["totalRupees"] as num?)?.toDouble() ?? 0,
      status: data["status"] as String? ?? "unknown",
      timestamp: time,
    );
  }
}
