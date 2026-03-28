import "../models/token_type.dart";

/// Simulated on-chain style rules before a trade is allowed.
class MarketRules {
  /// Govt / policy style cap for LPG entitlement resales (₹ per unit).
  static const double maxLpgPricePerUnit = 1200;

  /// Returns null if valid, otherwise a user-facing error string.
  static String? validateListing(TokenType type, double pricePerUnit) {
    if (type == TokenType.lpg && pricePerUnit > maxLpgPricePerUnit) {
      return "LPG tokens cannot exceed ₹${maxLpgPricePerUnit.toStringAsFixed(0)} per unit "
          "(simulated smart-contract rule).";
    }
    if (pricePerUnit <= 0) {
      return "Price must be greater than zero.";
    }
    return null;
  }

  /// Same check at purchase time (seller could have changed data — re-validate).
  static String? validatePurchase(TokenType type, double pricePerUnit) {
    return validateListing(type, pricePerUnit);
  }
}
