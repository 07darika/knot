import "package:cloud_firestore/cloud_firestore.dart";

import "../models/knot_transaction.dart";

class TransactionRepository {
  TransactionRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection("transactions");

  /// Full ledger for wallet (buy + sell sides merged).
  Future<List<KnotTransaction>> loadLedger(String uid) async {
    final asBuyer = await _col.where("buyerId", isEqualTo: uid).get();
    final asSeller = await _col.where("sellerId", isEqualTo: uid).get();
    final map = <String, KnotTransaction>{};
    for (final d in asBuyer.docs) {
      map[d.id] = KnotTransaction.fromDoc(d.id, d.data());
    }
    for (final d in asSeller.docs) {
      map[d.id] = KnotTransaction.fromDoc(d.id, d.data());
    }
    final list = map.values.toList()
      ..sort((a, b) {
        final ta = a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        final tb = b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        return tb.compareTo(ta);
      });
    return list;
  }

  Future<String> create(KnotTransaction tx) async {
    final doc = _col.doc();
    final row = KnotTransaction(
      id: doc.id,
      buyerId: tx.buyerId,
      sellerId: tx.sellerId,
      listingId: tx.listingId,
      tokenType: tx.tokenType,
      quantity: tx.quantity,
      pricePerUnit: tx.pricePerUnit,
      totalRupees: tx.totalRupees,
      status: tx.status,
      timestamp: tx.timestamp,
    );
    await doc.set(row.toMap());
    return doc.id;
  }

  Future<void> updateStatus(String id, String status) async {
    await _col.doc(id).update({"status": status});
  }
}
