import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../app.dart';
import 'menu_page.dart';
import 'setup_page.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key, required this.teamWon});

  final bool teamWon;

  static const String _bgAsset = 'assets/menu_blur.JPG';

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    final title = teamWon ? 'Հաղթանակ' : 'Պարտություն';
    final titleColor = teamWon
        ? const Color(0xFF26F240)
        : const Color(0xFFF22626);
    final String details = teamWon
        ? 'Բառը՝ ${ctrl.state.word}\nԻմպոստոր(ներ)՝ ${(ctrl.state.impostorIds).map((i) => ctrl.playerDisplayName(i)).join(', ')}'
        : 'Բառը՝ ${ctrl.state.word}';

    return BgScaffold(
      backgroundImagePath: _bgAsset,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                details,
                style: const TextStyle(color: Colors.white, fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              RedButton(
                text: 'Նոր խաղ',
                onPressed: () {
                  ctrl.newGame();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SetupPage()),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 10),
              GhostButton(
                text: 'Գլխավոր մենյու',
                onPressed: () {
                  ctrl.newGame();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MenuPage()),
                    (r) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
