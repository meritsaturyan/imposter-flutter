import 'package:flutter/material.dart';
import '../widgets/bg_scaffold.dart';
import '../widgets/red_button.dart';
import '../widgets/ghost_button.dart';
import '../../app.dart';
import 'setup_page.dart';

const List<String> _categories = [
  'Հայ հայտնիներ',
  'Համաշխարհային հայտնիներ',
  'Կենդանիներ',
  'Առարկաներ',
  'Վայրեր',
  'Հայկական ֆիլմեր/հաղորդումներ',
  'Բոլորը',
];

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  static const String _bgAsset = 'assets/menu_blur.JPG';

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
                'Ընտրիր կատեգորիան',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'Բառերը հայերեն են։',
                style: TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ..._categories.map((cat) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RedButton(
                      text: cat,
                      onPressed: () {
                        ctrl.setCategory(cat);
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SetupPage()),
                        );
                      },
                    ),
                  )),
              const SizedBox(height: 16),
              GhostButton(
                text: 'Հետ',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
