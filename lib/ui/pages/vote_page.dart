import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../ads/ad_service.dart';
import '../../ads/direct_video_ad.dart';
import '../../app.dart';
import '../../premium/premium_service_stub.dart'
    if (dart.library.io) '../../premium/premium_service.dart';
import '../../controller/game_controller.dart';
import 'round_page.dart';
import 'result_page.dart';

class VotePage extends StatefulWidget {
  const VotePage({super.key});

  @override
  State<VotePage> createState() => _VotePageState();
}

class _VotePageState extends State<VotePage> {
  static const String _bgAsset = 'assets/menu_blur.JPG';
  String? _selectedPlayerDisplayName;

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    final options = List.generate(
      ctrl.config.players,
      (i) => ctrl.playerDisplayName(i + 1),
    );

    return BgScaffold(
      backgroundImagePath: _bgAsset,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Քվեարկություն',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'Ո՞վ է իմպոստոր-ը',
                style: TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPlayerDisplayName,
                    isExpanded: true,
                    hint: const Text('Ընտրել խաղացող'),
                    items: options
                        .map((name) => DropdownMenuItem(
                              value: name,
                              child: Text(name),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedPlayerDisplayName = v),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              RedButton(
                text: 'Ստուգել',
                onPressed: () => _checkVote(ctrl),
              ),
              const SizedBox(height: 10),
              GhostButton(
                text: 'Վերադառնալ ռաունդ',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkVote(GameController ctrl) async {
    final selection = _selectedPlayerDisplayName;
    if (selection == null || selection.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ընտրիր խաղացող')),
      );
      return;
    }
    final playerIndex = ctrl.parsePlayerIndexFromVote(selection);
    if (playerIndex < 1 || playerIndex > ctrl.config.players) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Սխալ ընտրություն')),
      );
      return;
    }
    final caught = ctrl.checkVote(playerIndex);
    if (caught) {
      if (!PremiumService.instance.isPremium &&
          AdService.instance.roundEndVideo != null) {
        await showDirectVideoAd(context, AdService.instance.roundEndVideo!);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ResultPage(teamWon: true)),
        (_) => false,
      );
    } else {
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
  }
}
