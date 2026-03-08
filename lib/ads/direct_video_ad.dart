import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'ad_models.dart';

Future<void> showDirectVideoAd(BuildContext context, DirectAd ad) async {
  if (!ad.enabled) return;
  if (ad.type != AdType.video) return;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => _VideoAdDialog(ad: ad),
  );
}

class _VideoAdDialog extends StatefulWidget {
  final DirectAd ad;
  const _VideoAdDialog({required this.ad});

  @override
  State<_VideoAdDialog> createState() => _VideoAdDialogState();
}

class _VideoAdDialogState extends State<_VideoAdDialog> {
  late VideoPlayerController _controller;
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.ad.minSeconds;

    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.ad.mediaUrl))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.play();
      });

    if (_secondsLeft > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _secondsLeft = (_secondsLeft - 1).clamp(0, 9999));
        if (_secondsLeft == 0) t.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      backgroundColor: Colors.black,
      child: AspectRatio(
        aspectRatio: _controller.value.isInitialized
            ? _controller.value.aspectRatio
            : 16 / 9,
        child: Stack(
          children: [
            Positioned.fill(
              child: _controller.value.isInitialized
                  ? VideoPlayer(_controller)
                  : const Center(child: CircularProgressIndicator()),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    final uri = Uri.tryParse(ad.clickUrl);
                    if (uri != null) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.18),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed:
                    _secondsLeft == 0 ? () => Navigator.pop(context) : null,
                child: Text(
                    _secondsLeft == 0 ? 'Փակել' : 'Փակել ($_secondsLeft)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
