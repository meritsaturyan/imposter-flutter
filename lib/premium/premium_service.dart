import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class PremiumService {
  PremiumService._();
  static final PremiumService instance = PremiumService._();

  /// Product ID in App Store Connect / Google Play Console (e.g. no_ads_monthly, $1.99/month).
  static const String kNoAdsMonthly = 'no_ads_monthly';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool _isPremium = false;
  bool get isPremium => _isPremium;

  final ValueNotifier<bool> isPremiumNotifier = ValueNotifier(false);

  List<dynamic> products = [];
  List<ProductDetails> get _productDetails =>
      products.cast<ProductDetails>();
  bool _inited = false;

  Future<void> init() async {
    if (_inited) return;
    _inited = true;
    final available = await _iap.isAvailable();
    if (!available) return;

    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (_) {});

    final resp = await _iap.queryProductDetails({kNoAdsMonthly});
    if (resp.notFoundIDs.isNotEmpty) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('PremiumService: product $kNoAdsMonthly not found in store');
      }
    }
    products = List<dynamic>.from(resp.productDetails);

    await _iap.restorePurchases();
  }

  void dispose() {
    _sub?.cancel();
    isPremiumNotifier.dispose();
  }

  Future<void> buyNoAdsMonthly() async {
    ProductDetails? product;
    for (final p in _productDetails) {
      if (p.id == kNoAdsMonthly) {
        product = p;
        break;
      }
    }
    if (product == null) return;
    final param = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restore() async {
    await _iap.restorePurchases();
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        if (p.productID == kNoAdsMonthly) {
          _isPremium = true;
          isPremiumNotifier.value = true;
        }
      }
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }
}
