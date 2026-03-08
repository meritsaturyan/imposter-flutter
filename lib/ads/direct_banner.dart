import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ad_models.dart';

class DirectBanner extends StatelessWidget {
  final DirectAd ad;
  final double height;

  const DirectBanner({
    super.key,
    required this.ad,
    this.height = 72,
  });

  @override
  Widget build(BuildContext context) {
    if (!ad.enabled) return const SizedBox.shrink();
    if (ad.type != AdType.banner) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () async {
        final uri = Uri.tryParse(ad.clickUrl);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        height: height,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withOpacity(0.08),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          ad.mediaUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              'Գովազդ',
              style: TextStyle(color: Colors.white.withOpacity(0.85)),
            ),
          ),
        ),
      ),
    );
  }
}
