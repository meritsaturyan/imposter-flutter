import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../app.dart';
import 'menu_page.dart';
import 'round_page.dart';

class RevealPage extends StatefulWidget {
  const RevealPage({super.key});

  @override
  State<RevealPage> createState() => _RevealPageState();
}

class _RevealPageState extends State<RevealPage> {
  static const String _bgAsset = 'assets/menu_blur.JPG';
  bool _callbackSet = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_callbackSet) {
      _callbackSet = true;
      final ctrl = GameControllerScope.of(context);
      ctrl.onRevealComplete = () {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RoundPage()),
          );
        }
      };
    }
  }

  @override
  void dispose() {
    final ctrl = GameControllerScope.of(context);
    ctrl.onRevealComplete = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final player = ctrl.state.revealIndex;
        final isImpostor = ctrl.state.impostorIds.contains(player);
        final secretText = ctrl.secretVisible
            ? (isImpostor ? 'ԻՄՊՈՍՏՈՐ' : ctrl.state.word)
            : '••••••';
        final buttonText = ctrl.secretVisible ? 'Թաքցնել հաջորդը' : 'Ցույց տալ';

        return BgScaffold(
          backgroundImagePath: _bgAsset,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ctrl.playerDisplayName(player),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Սեղմիր՝ ցույց տալու համար',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    secretText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  RedButton(
                    text: buttonText,
                    onPressed: () => ctrl.toggleSecret(),
                  ),
                  const SizedBox(height: 10),
                  GhostButton(
                    text: 'Վերադառնալ',
                    onPressed: () {
                      ctrl.resetToSetup();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const MenuPage()),
                        (route) => false,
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
