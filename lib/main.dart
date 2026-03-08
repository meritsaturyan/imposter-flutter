import 'package:flutter/material.dart';
import 'ads/ad_service.dart';
import 'app.dart';
import 'controller/game_controller.dart';
import 'premium/premium_service_stub.dart'
    if (dart.library.io) 'premium/premium_service.dart';
import 'services/words_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await wordsService.load();
  gameController = GameController(wordsService: wordsService);
  await PremiumService.instance.init();
  await AdService.instance.loadFromApi().timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
  runApp(const ImposterApp());
}
