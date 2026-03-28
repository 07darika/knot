import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../models/knot_user.dart";
import "../../services/user_repository.dart";
import "../home/home_screen.dart";
import "../marketplace/marketplace_screen.dart";
import "../profile/profile_screen.dart";
import "../wallet/wallet_screen.dart";

/// Bottom navigation shell: Home, Marketplace, Wallet, Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.uid});

  final String uid;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<KnotUser?>(
      stream: context.read<UserRepository>().watchUser(widget.uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snap.data;
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text("Loading profile…")),
          );
        }
        final pages = [
          HomeScreen(user: user),
          MarketplaceScreen(user: user),
          WalletScreen(
            user: user,
            onOpenMarketplace: () => setState(() => _index = 1),
          ),
          ProfileScreen(user: user),
        ];
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: "Home",
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: "Marketplace",
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: "Wallet",
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        );
      },
    );
  }
}
