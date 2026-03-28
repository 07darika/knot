import "../models/token_type.dart";

/// Very small heuristic parser so voice demos feel magical without ML.
///
/// Example phrases:
/// - "sell 5 lpg tokens at 900 rupees"
/// - "solar 12 units price 450"
class VoiceListingParser {
  static TokenType? parseType(String text) {
    final t = text.toLowerCase();
    if (t.contains("lpg") || t.contains("cylinder")) {
      return TokenType.lpg;
    }
    if (t.contains("solar")) {
      return TokenType.solar;
    }
    if (t.contains("battery")) {
      return TokenType.battery;
    }
    return null;
  }

  static double? parseFirstNumber(String text) {
    final match = RegExp(r"(\d+(\.\d+)?)").firstMatch(text);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(1)!);
  }

  /// Tries to extract quantity then price from spoken text.
  static ({double? qty, double? price}) parseQtyAndPrice(String text) {
    final nums = RegExp(r"(\d+(\.\d+)?)")
        .allMatches(text)
        .map((m) => double.tryParse(m.group(1)!))
        .whereType<double>()
        .toList();
    if (nums.isEmpty) {
      return (qty: null, price: null);
    }
    if (nums.length == 1) {
      return (qty: nums.first, price: null);
    }
    return (qty: nums[0], price: nums[1]);
  }
}
