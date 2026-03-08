import 'package:flutter/material.dart';
import 'premium_service_stub.dart'
    if (dart.library.io) 'premium_service.dart';

/// Subscription button: price 1.99$/month, restore purchases.
/// When [PremiumService.isPremium] is true, shows "Premium ✅" and no ad placeholder.
class SubscribeButton extends StatefulWidget {
  const SubscribeButton({super.key});

  @override
  State<SubscribeButton> createState() => _SubscribeButtonState();
}

class _SubscribeButtonState extends State<SubscribeButton> {
  final premium = PremiumService.instance;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    premium.init().then((_) {
      if (mounted) setState(() => loading = false);
    });
    premium.isPremiumNotifier.addListener(_onPremiumChanged);
  }

  @override
  void dispose() {
    premium.isPremiumNotifier.removeListener(_onPremiumChanged);
    super.dispose();
  }

  void _onPremiumChanged() {
    if (mounted) setState(() {});
  }

  /// Price from store or fallback 1.99$/month.
  String get _priceLabel {
    final product = premium.products
        .where((p) => (p as dynamic).id == PremiumService.kNoAdsMonthly)
        .firstOrNull;
    final price = (product as dynamic?)?.price as String?;
    if (price != null && price.isNotEmpty) {
      return price;
    }
    return r'$1.99';
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (premium.isPremium) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: FilledButton(
          onPressed: null,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
          ),
          child: const Text('Պրեմիում ✅ (գովազդ չկա)'),
        ),
      );
    }

    final hasProduct = premium.products.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: hasProduct
                ? () async {
                    await premium.buyNoAdsMonthly();
                    if (mounted) setState(() {});
                  }
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
            ),
            child: Text(
              hasProduct
                  ? 'Բաժանորդագրվել $_priceLabel / ամիս'
                  : 'Բաժանորդագրությունը հասանելի չէ',
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              await premium.restore();
              if (mounted) setState(() {});
            },
            child: const Text(
              'Վերականգնել գնումները',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    for (final e in this) return e;
    return null;
  }
}
