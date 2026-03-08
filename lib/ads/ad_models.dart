enum AdType { banner, video }

class DirectAd {
  final AdType type;
  final String mediaUrl;
  final String clickUrl;
  final int minSeconds;
  final bool enabled;

  const DirectAd({
    required this.type,
    required this.mediaUrl,
    required this.clickUrl,
    this.minSeconds = 0,
    this.enabled = true,
  });
}
