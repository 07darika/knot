import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../models/energy_listing.dart";
import "../../models/knot_user.dart";
import "../../services/escrow_service.dart";
import "../../services/market_rules.dart";
import "../payment/mock_upi_screen.dart";

/// Buy flow with smart-contract rule check + escrow + mock UPI.
class ListingDetailScreen extends StatelessWidget {
  const ListingDetailScreen({
    super.key,
    required this.user,
    required this.listing,
  });

  final KnotUser user;
  final EnergyListing listing;

  @override
  Widget build(BuildContext context) {
    final escrow = context.read<EscrowService>();
    final rule = MarketRules.validatePurchase(
      listing.tokenType,
      listing.pricePerUnit,
    );
    return Scaffold(
      appBar: AppBar(title: Text(listing.tokenType.label)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(listing.sellerBusinessName),
            subtitle: const Text("Seller"),
          ),
          ListTile(
            title: Text("${listing.quantity} units"),
            subtitle: const Text("Quantity"),
          ),
          ListTile(
            title: Text("₹${listing.pricePerUnit.toStringAsFixed(0)} / unit"),
            subtitle: const Text("Unit price"),
          ),
          ListTile(
            title: Text("₹${listing.totalRupees.toStringAsFixed(0)}"),
            subtitle: const Text("Total (simulated)"),
          ),
          if (rule != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                rule,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: rule != null || listing.sellerId == user.uid
                ? null
                : () async {
                    late final String txId;
                    try {
                      txId = await escrow.startEscrow(
                        buyer: user,
                        listing: listing,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                      return;
                    }
                    if (!context.mounted) {
                      return;
                    }
                    final paid = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => MockUpiScreen(
                          amountRupees: listing.totalRupees,
                        ),
                      ),
                    );
                    if (!context.mounted) {
                      return;
                    }
                    if (paid != true) {
                      await escrow.cancelEscrow(txId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Payment cancelled — escrow refunded."),
                          ),
                        );
                      }
                      return;
                    }
                    try {
                      await escrow.releaseAfterUpi(
                        transactionId: txId,
                        tokenType: listing.tokenType,
                        quantity: listing.quantity,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Escrow released — tokens & INR settled.",
                            ),
                          ),
                        );
                        Navigator.of(context).pop();
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    }
                  },
            child: const Text("Buy with escrow + mock UPI"),
          ),
        ],
      ),
    );
  }
}
