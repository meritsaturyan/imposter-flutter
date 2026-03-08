import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ad_models.dart';

/// Base URL for ads API. Replace with your backend, e.g. https://your-domain.com
const String kAdsApiBase = 'https://YOUR_DOMAIN.com';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  DirectAd? banner;
  DirectAd? roundEndVideo;

  Future<void> loadFromApi() async {
    final uri = Uri.parse('$kAdsApiBase/ads/active');
    try {
      final resp = await http.get(uri);
      if (resp.statusCode != 200) return;

      final data = jsonDecode(resp.body) as Map<String, dynamic>;

      banner = _parseAd(data['banner']);
      roundEndVideo = _parseAd(data['roundEndVideo']);
    } catch (_) {
      // Network or parse error: keep banner/roundEndVideo null
    }
  }

  DirectAd? _parseAd(dynamic raw) {
    if (raw == null) return null;
    final m = raw as Map<String, dynamic>;
    final typeStr = (m['type'] ?? '').toString();
    final type =
        typeStr == 'video' ? AdType.video : AdType.banner;
    final minSeconds = m['minSeconds'];
    final minSecondsInt = minSeconds is int
        ? minSeconds
        : int.tryParse('$minSeconds') ?? 0;

    return DirectAd(
      type: type,
      mediaUrl: (m['mediaUrl'] ?? '').toString(),
      clickUrl: (m['clickUrl'] ?? '').toString(),
      enabled: (m['enabled'] ?? true) == true,
      minSeconds: minSecondsInt,
    );
  }
}
