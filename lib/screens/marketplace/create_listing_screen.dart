import "package:flutter/foundation.dart" show kIsWeb;
import "package:flutter/material.dart";
import "package:permission_handler/permission_handler.dart";
import "package:provider/provider.dart";
import "package:speech_to_text/speech_to_text.dart" as stt;

import "../../models/energy_listing.dart";
import "../../models/knot_user.dart";
import "../../models/token_type.dart";
import "../../services/listing_repository.dart";
import "../../services/market_rules.dart";
import "../../utils/voice_listing_parser.dart";

/// Create a geo-tagged listing; optional voice fills the form heuristically.
class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key, required this.user});

  final KnotUser user;

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  TokenType _type = TokenType.lpg;
  bool _busy = false;
  String? _error;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _listening = false;
  String _voiceStatus = "";

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleListen() async {
    if (kIsWeb) {
      return;
    }
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      setState(() => _error = "Microphone permission denied.");
      return;
    }
    final available = await _speech.initialize(
      onStatus: (s) => setState(() => _voiceStatus = s),
      onError: (e) => setState(() => _error = e.errorMsg),
    );
    if (!available) {
      setState(() => _error = "Speech recognition not available on this device.");
      return;
    }
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    setState(() {
      _listening = true;
      _error = null;
    });
    await _speech.listen(
      onResult: (res) {
        if (!res.finalResult) {
          return;
        }
        final text = res.recognizedWords;
        final type = VoiceListingParser.parseType(text) ?? _type;
        final pair = VoiceListingParser.parseQtyAndPrice(text);
        setState(() {
          _type = type;
          if (pair.qty != null) {
            _qtyCtrl.text = pair.qty!.toString();
          }
          if (pair.price != null) {
            _priceCtrl.text = pair.price!.toString();
          }
          _listening = false;
        });
        _speech.stop();
      },
    );
  }

  Future<void> _publish() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final price = double.tryParse(_priceCtrl.text.trim());
    if (qty == null || qty <= 0 || price == null || price <= 0) {
      setState(() {
        _busy = false;
        _error = "Enter valid quantity and price.";
      });
      return;
    }
    final rule = MarketRules.validateListing(_type, price);
    if (rule != null) {
      setState(() {
        _busy = false;
        _error = rule;
      });
      return;
    }
    final lat = widget.user.latitude;
    final lon = widget.user.longitude;
    if (lat == null || lon == null) {
      setState(() {
        _busy = false;
        _error = "Go to Profile and refresh GPS before listing.";
      });
      return;
    }
    final u = widget.user;
    final listing = EnergyListing(
      id: "",
      sellerId: u.uid,
      sellerBusinessName: u.businessName,
      tokenType: _type,
      quantity: qty,
      pricePerUnit: price,
      latitude: lat,
      longitude: lon,
      locationLabel: _labelCtrl.text.trim().isEmpty
          ? u.locationLabel
          : _labelCtrl.text.trim(),
    );
    try {
      await context.read<ListingRepository>().createListing(listing);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("New listing")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!kIsWeb) ...[
            Text(
              "Voice input (optional): tap the mic and say something like "
              "\"sell 10 solar credits at 500 rupees\".",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _toggleListen,
                  icon: Icon(_listening ? Icons.stop : Icons.mic),
                  label: Text(_listening ? "Stop" : "Voice fill"),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _voiceStatus.isEmpty ? "" : "Status: $_voiceStatus",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              "Voice listing is disabled in the browser build; use the fields below.",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
          ],
          DropdownButtonFormField<TokenType>(
            value: _type, // ignore: deprecated_member_use
            items: TokenType.values
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.label),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
            decoration: const InputDecoration(labelText: "Token type"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _qtyCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Quantity (units)",
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Price per unit (INR)",
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _labelCtrl,
            decoration: const InputDecoration(
              labelText: "Location note (optional)",
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _publish,
            child: _busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Publish listing"),
          ),
        ],
      ),
    );
  }
}
