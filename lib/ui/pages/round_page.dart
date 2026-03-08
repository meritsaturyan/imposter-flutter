import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../ads/ad_service.dart';
import '../../ads/direct_video_ad.dart';
import '../../app.dart';
import '../../premium/premium_service_stub.dart'
    if (dart.library.io) '../../premium/premium_service.dart';
import 'vote_page.dart';
import 'result_page.dart';

class RoundPage extends StatefulWidget {
  const RoundPage({super.key});

  @override
  State<RoundPage> createState() => _RoundPageState();
}

class _RoundPageState extends State<RoundPage> {
  static const String _bgAsset = 'assets/menu_blur.JPG';
  bool _callbackSet = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_callbackSet) {
      _callbackSet = true;
      final ctrl = GameControllerScope.of(context);
      ctrl.onRoundTimeRanOut = _onTimeRanOut;
    }
  }

  @override
  void dispose() {
    final ctrl = GameControllerScope.of(context);
    ctrl.onRoundTimeRanOut = null;
    super.dispose();
  }

  Future<void> _onTimeRanOut() async {
    if (!mounted) return;
    final ctrl = GameControllerScope.of(context);
    ctrl.onRoundTimeRanOut = null;
    if (!PremiumService.instance.isPremium &&
        AdService.instance.roundEndVideo != null) {
      await showDirectVideoAd(context, AdService.instance.roundEndVideo!);
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ResultPage(teamWon: false)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        return BgScaffold(
          backgroundImagePath: _bgAsset,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ռաունդ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Խոսեք հերթով՝ 1-2 բառով հուշում/ասոցիացիա',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Սկսում է՝ ${ctrl.startPlayerName}',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ctrl.timerDisplay,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  RedButton(
                    text: 'Քվեարկություն',
                    onPressed: () {
                      ctrl.stopRoundTimer();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const VotePage()),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  GhostButton(
                    text: 'Վերջացնել ռաունդը',
                    onPressed: () {
                      ctrl.stopRoundTimer();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const VotePage()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
