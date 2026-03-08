import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../../ads/ad_service.dart';
import '../../ads/direct_banner.dart';
import '../../app.dart';
import '../../premium/premium_service_stub.dart'
    if (dart.library.io) '../../premium/premium_service.dart';
import '../../premium/subscribe_button.dart';
import 'category_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  static const String _bgAsset = 'assets/menu.JPG';

  @override
  Widget build(BuildContext context) {
    final premium = PremiumService.instance;
    final adService = AdService.instance;
    return BgScaffold(
      backgroundImagePath: _bgAsset,
      child: ValueListenableBuilder<bool>(
        valueListenable: premium.isPremiumNotifier,
        builder: (_, isPremium, __) {
          return Column(
            children: [
              if (!isPremium && adService.banner != null)
                DirectBanner(ad: adService.banner!),
              if (!isPremium && adService.banner == null)
                const _AdPlaceholder(),
              Expanded(
                child: Center(
                  child: RedButton(
                    text: 'Սկսել խաղը',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CategoryPage()),
                      );
                    },
                  ),
                ),
              ),
              const SubscribeButton(),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

/// Placeholder when API has no banner. Hidden when [PremiumService.isPremium].
class _AdPlaceholder extends StatelessWidget {
  const _AdPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.black26,
      child: const Center(
        child: Text(
          'Գովազդ',
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
      ),
    );
  }
}
