import 'package:flutter/foundation.dart';

/// Stub for web: in_app_purchase does not support web, so no IAP.
class PremiumService {
  PremiumService._();
  static final PremiumService instance = PremiumService._();

  static const String kNoAdsMonthly = 'no_ads_monthly';

  bool _isPremium = false;
  bool get isPremium => _isPremium;

  final ValueNotifier<bool> isPremiumNotifier = ValueNotifier(false);

  List<dynamic> products = [];

  Future<void> init() async {}

  void dispose() {
    isPremiumNotifier.dispose();
  }

  Future<void> buyNoAdsMonthly() async {}

  Future<void> restore() async {}
}
