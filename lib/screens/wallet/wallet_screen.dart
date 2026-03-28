import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:provider/provider.dart";

import "../../models/knot_transaction.dart";
import "../../models/knot_user.dart";
import "../../services/transaction_repository.dart";
import "../../widgets/balance_cards.dart";

/// INR + token snapshot and immutable-style ledger (loaded from Firestore).
class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.user,
    this.onOpenMarketplace,
  });

  final KnotUser user;
  final VoidCallback? onOpenMarketplace;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  Future<List<KnotTransaction>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??=
        context.read<TransactionRepository>().loadLedger(widget.user.uid);
  }

  Future<void> _refresh() async {
    setState(() {
      _future =
          context.read<TransactionRepository>().loadLedger(widget.user.uid);
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: "en_IN", symbol: "₹");
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wallet"),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Text(
              "INR balance (simulated)",
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              money.format(widget.user.rupeeBalance),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              "Token balances",
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            BalanceCards(user: widget.user),
            const SizedBox(height: 24),
            Text(
              "Transaction ledger",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<KnotTransaction>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  final scheme = Theme.of(context).colorScheme;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 56,
                          color: scheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "No trades yet",
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Complete a buy or sell on the Marketplace to see "
                          "your immutable ledger here.",
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        if (widget.onOpenMarketplace != null) ...[
                          const SizedBox(height: 16),
                          FilledButton.tonal(
                            onPressed: widget.onOpenMarketplace,
                            child: const Text("Browse marketplace"),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                return Column(
                  children: items.map((t) {
                    final mine = widget.user.uid;
                    final side =
                        t.buyerId == mine ? "You bought" : "You sold";
                    final when = t.timestamp != null
                        ? DateFormat.yMMMd().add_jm().format(t.timestamp!)
                        : "—";
                    return Card(
                      child: ListTile(
                        title: Text("$side · ${t.tokenType.label}"),
                        subtitle: Text(
                          "${t.quantity} units @ ₹${t.pricePerUnit.toStringAsFixed(0)} · "
                          "$when\nStatus: ${t.status}",
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          "₹${t.totalRupees.toStringAsFixed(0)}",
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
