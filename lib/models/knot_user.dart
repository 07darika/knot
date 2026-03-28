import "package:cloud_firestore/cloud_firestore.dart";

/// Business user stored in `users/{uid}`.
class KnotUser {
  KnotUser({
    required this.uid,
    required this.phone,
    required this.businessName,
    required this.businessType,
    this.locationLabel,
    this.latitude,
    this.longitude,
    this.lpgTokens = 0,
    this.solarCredits = 0,
    this.batteryCredits = 0,
    this.rupeeBalance = 0,
    this.createdAt,
  });

  final String uid;
  final String phone;
  final String businessName;
  final String businessType;
  final String? locationLabel;
  final double? latitude;
  final double? longitude;

  /// Token balances shown on the dashboard / wallet.
  final double lpgTokens;
  final double solarCredits;
  final double batteryCredits;

  /// Simulated INR wallet used with mock UPI purchases.
  final double rupeeBalance;
  final DateTime? createdAt;

  bool get profileComplete =>
      businessName.trim().isNotEmpty && businessType.trim().isNotEmpty;

  KnotUser copyWith({
    String? businessName,
    String? businessType,
    String? locationLabel,
    double? latitude,
    double? longitude,
    double? lpgTokens,
    double? solarCredits,
    double? batteryCredits,
    double? rupeeBalance,
  }) {
    return KnotUser(
      uid: uid,
      phone: phone,
      businessName: businessName ?? this.businessName,
      businessType: businessType ?? this.businessType,
      locationLabel: locationLabel ?? this.locationLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lpgTokens: lpgTokens ?? this.lpgTokens,
      solarCredits: solarCredits ?? this.solarCredits,
      batteryCredits: batteryCredits ?? this.batteryCredits,
      rupeeBalance: rupeeBalance ?? this.rupeeBalance,
      createdAt: createdAt,
    );
  }

  /// Fields safe to merge on every save (does not touch `createdAt`).
  Map<String, dynamic> toUpdateMap() {
    return {
      "phone": phone,
      "businessName": businessName,
      "businessType": businessType,
      "locationLabel": locationLabel,
      "latitude": latitude,
      "longitude": longitude,
      "lpgTokens": lpgTokens,
      "solarCredits": solarCredits,
      "batteryCredits": batteryCredits,
      "rupeeBalance": rupeeBalance,
    };
  }

  /// First-time user document — sets server `createdAt`.
  Map<String, dynamic> toCreateMap() {
    return {
      ...toUpdateMap(),
      "createdAt": FieldValue.serverTimestamp(),
    };
  }

  static KnotUser fromDoc(String uid, Map<String, dynamic> data) {
    final ts = data["createdAt"];
    DateTime? created;
    if (ts is Timestamp) {
      created = ts.toDate();
    }
    return KnotUser(
      uid: uid,
      phone: data["phone"] as String? ?? "",
      businessName: data["businessName"] as String? ?? "",
      businessType: data["businessType"] as String? ?? "",
      locationLabel: data["locationLabel"] as String?,
      latitude: (data["latitude"] as num?)?.toDouble(),
      longitude: (data["longitude"] as num?)?.toDouble(),
      lpgTokens: (data["lpgTokens"] as num?)?.toDouble() ?? 0,
      solarCredits: (data["solarCredits"] as num?)?.toDouble() ?? 0,
      batteryCredits: (data["batteryCredits"] as num?)?.toDouble() ?? 0,
      rupeeBalance: (data["rupeeBalance"] as num?)?.toDouble() ?? 0,
      createdAt: created,
    );
  }
}
