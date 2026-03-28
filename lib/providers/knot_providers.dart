import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "login_flow_notifier.dart";
import "../services/auth_service.dart";
import "../services/escrow_service.dart";
import "../services/listing_repository.dart";
import "../services/location_service.dart";
import "../services/transaction_repository.dart";
import "../services/user_repository.dart";

/// Central place to register services for `context.read<T>()`.
class KnotProviders {
  static Widget wrap(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginFlowNotifier()),
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => UserRepository()),
        Provider(create: (_) => ListingRepository()),
        Provider(create: (_) => TransactionRepository()),
        Provider(create: (_) => EscrowService()),
        Provider(create: (_) => LocationService()),
      ],
      child: child,
    );
  }
}
