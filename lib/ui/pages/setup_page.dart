import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../app.dart';
import 'names_page.dart';

const List<int> _playerOptions = [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15];
const List<int> _timerOptions = [1, 2, 3, 4, 5, 7, 10];

class SetupPage extends StatefulWidget {
  const SetupPage({super.key});

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  static const String _bgAsset = 'assets/menu_blur.JPG';

  late int _players;
  late int _impostors;
  late int _timerMinutes;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final ctrl = GameControllerScope.of(context);
      _players = ctrl.config.players;
      _impostors = ctrl.config.impostors;
      _timerMinutes = ctrl.config.roundMinutes;
    }
  }

  int get _maxImpostors => _players ~/ 2;

  List<int> get _impostorOptions =>
      List.generate(_maxImpostors > 0 ? _maxImpostors : 1, (i) => i + 1);

  @override
  Widget build(BuildContext context) {
    final ctrl = GameControllerScope.of(context);
    return BgScaffold(
      backgroundImagePath: _bgAsset,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Կարգավորումներ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _rowLabelDropdown(
                label: 'Մասնակիցներ',
                value: _players,
                items: _playerOptions,
                onChanged: (v) {
                  setState(() {
                    _players = v;
                    if (_impostors > _maxImpostors) _impostors = _maxImpostors;
                  });
                  ctrl.setPlayers(_players);
                },
              ),
              const SizedBox(height: 12),
              _rowLabelDropdown(
                label: 'Իմպոստոր(ներ)',
                value: _impostors,
                items: _impostorOptions,
                onChanged: (v) {
                  setState(() => _impostors = v);
                  ctrl.setImpostors(_impostors);
                },
              ),
              const SizedBox(height: 12),
              _rowLabelDropdown(
                label: 'Թայմեր րոպե',
                value: _timerMinutes,
                items: _timerOptions,
                onChanged: (v) {
                  setState(() => _timerMinutes = v);
                  ctrl.setTimerMinutes(v);
                },
              ),
              const SizedBox(height: 24),
              RedButton(
                text: 'Շարունակել',
                onPressed: () {
                  ctrl.setPlayers(_players);
                  ctrl.setImpostors(_impostors);
                  ctrl.setTimerMinutes(_timerMinutes);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NamesPage()),
                  );
                },
              ),
              const SizedBox(height: 10),
              GhostButton(
                text: 'Հետ',
                onPressed: () {
                  final nav = navigatorKey.currentState;
                  if (nav != null && nav.canPop()) nav.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowLabelDropdown({
    required String label,
    required int value,
    required List<int> items,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: value,
            dropdownColor: Colors.grey[800],
            style: const TextStyle(color: Colors.white, fontSize: 18),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
            onChanged: (v) => v != null ? onChanged(v) : null,
          ),
        ),
      ],
    );
  }
}
