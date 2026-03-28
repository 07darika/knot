import "package:flutter_test/flutter_test.dart";

import "package:knot/main.dart";
import "package:knot/providers/knot_providers.dart";

void main() {
  testWidgets("Knot shows Firebase setup when not configured", (tester) async {
    await tester.pumpWidget(
      KnotProviders.wrap(
        const KnotApp(firebaseReady: false, firebaseError: "test skip"),
      ),
    );
    expect(find.textContaining("Firebase"), findsWidgets);
  });
}
