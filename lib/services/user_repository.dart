import "package:cloud_firestore/cloud_firestore.dart";

import "../models/knot_user.dart";

/// Firestore access for the `users` collection.
class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection("users");

  Stream<KnotUser?> watchUser(String uid) {
    return _col.doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return null;
      }
      return KnotUser.fromDoc(uid, snap.data()!);
    });
  }

  Future<KnotUser?> getUser(String uid) async {
    final snap = await _col.doc(uid).get();
    if (!snap.exists || snap.data() == null) {
      return null;
    }
    return KnotUser.fromDoc(uid, snap.data()!);
  }

  /// Create or merge profile after first OTP login.
  Future<void> saveUser(KnotUser user, {required bool isNew}) async {
    if (isNew) {
      await _col.doc(user.uid).set(user.toCreateMap(), SetOptions(merge: true));
    } else {
      await _col.doc(user.uid).set(user.toUpdateMap(), SetOptions(merge: true));
    }
  }

  Future<void> updateBalancesAndRupees({
    required String uid,
    double? lpgTokens,
    double? solarCredits,
    double? batteryCredits,
    double? rupeeBalance,
  }) async {
    final map = <String, dynamic>{};
    if (lpgTokens != null) {
      map["lpgTokens"] = lpgTokens;
    }
    if (solarCredits != null) {
      map["solarCredits"] = solarCredits;
    }
    if (batteryCredits != null) {
      map["batteryCredits"] = batteryCredits;
    }
    if (rupeeBalance != null) {
      map["rupeeBalance"] = rupeeBalance;
    }
    if (map.isEmpty) {
      return;
    }
    await _col.doc(uid).update(map);
  }
}
