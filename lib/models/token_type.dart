/// Types of tradable energy entitlements in Knot.
enum TokenType {
  lpg("LPG Tokens", "lpg"),
  solar("Solar Credits", "solar"),
  battery("Battery Credits", "battery");

  const TokenType(this.label, this.firestoreValue);

  final String label;
  final String firestoreValue;

  static TokenType fromFirestore(String? value) {
    switch (value) {
      case "lpg":
        return TokenType.lpg;
      case "solar":
        return TokenType.solar;
      case "battery":
        return TokenType.battery;
      default:
        return TokenType.lpg;
    }
  }
}
