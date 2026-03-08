import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../app.dart';
import '../../controller/game_controller.dart';
import 'reveal_page.dart';

class NamesPage extends StatefulWidget {
  const NamesPage({super.key});

  @override
  State<NamesPage> createState() => _NamesPageState();
}

class _NamesPageState extends State<NamesPage> {
  static const String _bgAsset = 'assets/menu_blur.JPG';
  late List<TextEditingController> _controllers;
  late int _playerCount;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final ctrl = GameControllerScope.of(context);
      _playerCount = ctrl.config.players.clamp(3, 15);
      _controllers = List.generate(
        15,
        (i) => TextEditingController(
          text: i < ctrl.playerNames.length ? ctrl.playerNames[i] : '',
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    return BgScaffold(
      backgroundImagePath: _bgAsset,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Գրիր խաղացողների անունները',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _playerCount,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _controllers[i],
                    decoration: InputDecoration(
                      hintText: 'Խաղացող ${i + 1} անուն',
                      hintStyle: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 18,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.92),
                    ),
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                RedButton(
                  text: 'Սկսել',
                  onPressed: () => _onStart(ctrl),
                ),
                const SizedBox(height: 10),
                GhostButton(
                  text: 'Վերադառնալ',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onStart(GameController ctrl) {
    final names = _controllers
        .take(_playerCount)
        .map((c) => c.text.trim())
        .toList();
    if (names.length != _playerCount) {
      _showToast(context, 'Փորձիր կրկին');
      return;
    }
    if (names.any((n) => n.isEmpty)) {
      _showToast(context, 'Բոլոր անունները պարտադիր են');
      return;
    }
    ctrl.playerNames = names;
    ctrl.startPlayerName = (names..shuffle()).first;
    ctrl.startGameAfterNames();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RevealPage()),
      (route) => false,
    );
  }

  void _showToast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: Colors.red[800]),
    );
  }
}
