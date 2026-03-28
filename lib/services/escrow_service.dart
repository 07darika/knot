import "package:cloud_firestore/cloud_firestore.dart";

import "../models/energy_listing.dart";
import "../models/knot_user.dart";
import "../models/token_type.dart";
import "market_rules.dart";

/// Simulated escrow: hold buyer INR after they commit, finalize after mock UPI.
///
/// Tokens move seller → buyer only at release; INR moves buyer → seller at release
/// (buyer balance was already reduced in `startEscrow`, so release credits seller).
class EscrowService {
  EscrowService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Step 1 — validate rules + balances, move INR into escrow (buyer balance ↓).
  Future<String> startEscrow({
    required KnotUser buyer,
    required EnergyListing listing,
  }) async {
    final ruleErr = MarketRules.validatePurchase(
      listing.tokenType,
      listing.pricePerUnit,
    );
    if (ruleErr != null) {
      throw Exception(ruleErr);
    }
    if (listing.sellerId == buyer.uid) {
      throw Exception("You cannot buy your own listing.");
    }
    final total = listing.totalRupees;
    if (buyer.rupeeBalance < total) {
      throw Exception(
        "Insufficient INR wallet balance. Add funds (demo: Profile → Top up wallet).",
      );
    }

    final txRef = _db.collection("transactions").doc();
    final txId = txRef.id;

    await _db.runTransaction((runner) async {
      final buyerSnap = await runner.get(
        _db.collection("users").doc(buyer.uid),
      );
      final sellerSnap = await runner.get(
        _db.collection("users").doc(listing.sellerId),
      );
      final listingSnap = await runner.get(
        _db.collection("listings").doc(listing.id),
      );
      if (!buyerSnap.exists || !sellerSnap.exists || !listingSnap.exists) {
        throw Exception("Listing or user missing.");
      }
      final b = KnotUser.fromDoc(buyer.uid, buyerSnap.data()!);
      final s = KnotUser.fromDoc(listing.sellerId, sellerSnap.data()!);
      final l = EnergyListing.fromDoc(listing.id, listingSnap.data()!);
      if (l.status != "active") {
        throw Exception("Listing is no longer active.");
      }
      final cost = l.quantity * l.pricePerUnit;
      if (b.rupeeBalance < cost) {
        throw Exception("Insufficient balance.");
      }
      if (_tokenAmount(s, l.tokenType) < l.quantity) {
        throw Exception("Seller no longer holds enough tokens for this listing.");
      }
      final err = MarketRules.validatePurchase(l.tokenType, l.pricePerUnit);
      if (err != null) {
        throw Exception(err);
      }

      runner.update(buyerSnap.reference, {
        "rupeeBalance": b.rupeeBalance - cost,
      });

      runner.set(txRef, {
        "buyerId": buyer.uid,
        "sellerId": l.sellerId,
        "listingId": l.id,
        "tokenType": l.tokenType.firestoreValue,
        "quantity": l.quantity,
        "pricePerUnit": l.pricePerUnit,
        "totalRupees": cost,
        "status": "escrow",
        "timestamp": FieldValue.serverTimestamp(),
      });
    });

    return txId;
  }

  /// Step 2 — mock UPI succeeded: move tokens, pay seller, close listing.
  Future<void> releaseAfterUpi({
    required String transactionId,
    required TokenType tokenType,
    required double quantity,
  }) async {
    final txSnap =
        await _db.collection("transactions").doc(transactionId).get();
    if (!txSnap.exists) {
      throw Exception("Transaction not found.");
    }
    final data = txSnap.data()!;
    if (data["status"] != "escrow") {
      throw Exception("Transaction is not in escrow.");
    }
    final buyerId = data["buyerId"] as String;
    final sellerId = data["sellerId"] as String;
    final listingId = data["listingId"] as String;
    final total = (data["totalRupees"] as num).toDouble();

    await _db.runTransaction((runner) async {
      final buyerRef = _db.collection("users").doc(buyerId);
      final sellerRef = _db.collection("users").doc(sellerId);
      final listingRef = _db.collection("listings").doc(listingId);
      final txRef = _db.collection("transactions").doc(transactionId);

      final buyerSnap = await runner.get(buyerRef);
      final sellerSnap = await runner.get(sellerRef);
      if (!buyerSnap.exists || !sellerSnap.exists) {
        throw Exception("User missing.");
      }
      final buyer = KnotUser.fromDoc(buyerId, buyerSnap.data()!);
      final seller = KnotUser.fromDoc(sellerId, sellerSnap.data()!);

      if (_tokenAmount(seller, tokenType) < quantity) {
        throw Exception("Seller token balance changed; cannot complete.");
      }

      runner.update(buyerRef, _addToken(buyer, tokenType, quantity));
      runner.update(sellerRef, {
        ..._deductToken(seller, tokenType, quantity),
        "rupeeBalance": seller.rupeeBalance + total,
      });
      runner.update(listingRef, {"status": "sold"});
      runner.update(txRef, {"status": "completed"});
    });
  }

  /// If user backs out before UPI completes, restore INR and cancel ledger row.
  Future<void> cancelEscrow(String transactionId) async {
    final txSnap =
        await _db.collection("transactions").doc(transactionId).get();
    if (!txSnap.exists) {
      return;
    }
    final data = txSnap.data()!;
    if (data["status"] != "escrow") {
      return;
    }
    final buyerId = data["buyerId"] as String;
    final total = (data["totalRupees"] as num).toDouble();

    await _db.runTransaction((runner) async {
      final buyerRef = _db.collection("users").doc(buyerId);
      final txRef = _db.collection("transactions").doc(transactionId);
      final buyerSnap = await runner.get(buyerRef);
      if (!buyerSnap.exists) {
        return;
      }
      final buyer = KnotUser.fromDoc(buyerId, buyerSnap.data()!);
      runner.update(buyerRef, {
        "rupeeBalance": buyer.rupeeBalance + total,
      });
      runner.update(txRef, {"status": "cancelled"});
    });
  }

  double _tokenAmount(KnotUser u, TokenType t) {
    switch (t) {
      case TokenType.lpg:
        return u.lpgTokens;
      case TokenType.solar:
        return u.solarCredits;
      case TokenType.battery:
        return u.batteryCredits;
    }
  }

  Map<String, dynamic> _addToken(KnotUser u, TokenType t, double q) {
    switch (t) {
      case TokenType.lpg:
        return {"lpgTokens": u.lpgTokens + q};
      case TokenType.solar:
        return {"solarCredits": u.solarCredits + q};
      case TokenType.battery:
        return {"batteryCredits": u.batteryCredits + q};
    }
  }

  Map<String, dynamic> _deductToken(KnotUser u, TokenType t, double q) {
    switch (t) {
      case TokenType.lpg:
        return {"lpgTokens": u.lpgTokens - q};
      case TokenType.solar:
        return {"solarCredits": u.solarCredits - q};
      case TokenType.battery:
        return {"batteryCredits": u.batteryCredits - q};
    }
  }
}
