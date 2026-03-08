import 'package:flutter/material.dart';
import 'controller/game_controller.dart';
import 'services/words_service.dart';
import 'ui/pages/menu_page.dart';

final WordsService wordsService = WordsService();
late final GameController gameController;

class GameControllerScope extends InheritedWidget {
  const GameControllerScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final GameController controller;

  static GameController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GameControllerScope>();
    assert(scope != null, 'GameControllerScope not found');
    return scope!.controller;
  }

  @override
  bool updateShouldNotify(GameControllerScope old) => controller != old.controller;
}

/// On web/desktop shows the app in a phone-sized frame; on mobile uses full screen.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  static const double _phoneWidth = 375;
  static const double _phoneHeight = 812;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.biggest.width;
        final h = constraints.biggest.height;
        if (w > _phoneWidth + 40 && h > _phoneHeight + 40) {
          return Container(
            color: Colors.black,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  width: _phoneWidth,
                  height: _phoneHeight,
                  child: child,
                ),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class ImposterApp extends StatelessWidget {
  const ImposterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Imposter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return GameControllerScope(
          controller: gameController,
          child: _PhoneFrame(child: child ?? const SizedBox.shrink()),
        );
      },
      home: const MenuPage(),
    );
  }
}
