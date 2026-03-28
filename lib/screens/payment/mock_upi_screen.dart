import "package:flutter/material.dart";

/// Simulates Razorpay / UPI success without SDK keys (beginner-friendly).
class MockUpiScreen extends StatefulWidget {
  const MockUpiScreen({super.key, required this.amountRupees});

  final double amountRupees;

  @override
  State<MockUpiScreen> createState() => _MockUpiScreenState();
}

class _MockUpiScreenState extends State<MockUpiScreen>
    with SingleTickerProviderStateMixin {
  bool _paying = false;
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _simulatePay() async {
    setState(() => _paying = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) {
      return;
    }
    await _ctrl.forward();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pay with UPI (demo)")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "This screen mimics a UPI collect / Razorpay test checkout. "
              "No real money moves.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      "Amount due",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      "₹${widget.amountRupees.toStringAsFixed(0)}",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.05).animate(
                CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
              ),
              child: _paying
                  ? const Icon(Icons.check_circle, size: 72, color: Colors.green)
                  : const SizedBox.shrink(),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _paying ? null : _simulatePay,
              child: Text(_paying ? "Processing…" : "Simulate successful UPI"),
            ),
            TextButton(
              onPressed: _paying
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: const Text("Cancel payment"),
            ),
          ],
        ),
      ),
    );
  }
}
