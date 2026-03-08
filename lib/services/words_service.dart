import 'dart:convert';
import 'package:flutter/services.dart';

/// Loads words from assets/words_hy.json and provides word-without-adjective logic.
class WordsService {
  static const String _assetPath = 'assets/words_hy.json';
  static const String fallbackCategory = 'Բոլորը';

  /// Armenian adjective prefixes (single word) - strip so we show only name/place.
  static const Set<String> _armenianAdjectives = {
    'կենտրոնական', 'գեղեցիկ', 'հին', 'նոր', 'աֆրիկյան', 'ասիական', 'պատմական',
    'լեռնային', 'զբոսաշրջային', 'ծովափնյա', 'գիշերային', 'արևոտ', 'անձրևոտ',
    'մշակութային', 'ապակյա', 'պլաստիկ', 'փայլուն', 'դասական', 'ժամանակակից', 'թանկ',
    'բանկային', 'միկրոալիքային', 'Հայ', 'աշխարհի', 'հայտնի', 'երաժիշտ', 'երգիչ', 'դերասան',
    'մոդել', 'ֆուտբոլիստ', 'գիտնական', 'բլոգեր', 'ռեժիսոր', 'գործարար', 'քաղաքական',
    'շախմատիստ', 'եղջյուրավոր',
  };
  static const Set<String> _twoWordPrefixes = {'Հայ հայտնի', 'աշխարհի հայտնի'};

  Map<String, List<dynamic>>? _words;
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    try {
      final String jsonString = await rootBundle.loadString(_assetPath);
      final Map<String, dynamic> decoded = json.decode(jsonString) as Map<String, dynamic>;
      _words = decoded.map((k, v) => MapEntry(k, v is List ? v : <dynamic>[]));
    } catch (_) {
      _words = {fallbackCategory: ['բառ']};
    }
    _loaded = true;
  }

  Map<String, List<dynamic>> get words => _words ?? {fallbackCategory: ['բառ']};

  List<String> get categories => words.keys.toList();

  /// Get words for category; if missing, use fallback "Բոլորը".
  List<String> getWordsForCategory(String category) {
    final List<dynamic>? list = words[category] ?? words[fallbackCategory];
    if (list == null) return ['բառ'];
    return list.map((e) => e.toString()).toList();
  }

  /// Strip adjective prefixes (same logic as Kivy).
  static String wordWithoutAdjective(String word) {
    final t = word.trim();
    if (t.isEmpty || !t.contains(' ')) return t;
    List<String> parts = t.split(' ');
    while (parts.length >= 2 && _armenianAdjectives.contains(parts[0])) {
      parts.removeAt(0);
    }
    while (parts.length >= 3 &&
        _twoWordPrefixes.contains('${parts[0]} ${parts[1]}')) {
      parts.removeAt(0);
      parts.removeAt(0);
    }
    while (parts.length >= 2 && _armenianAdjectives.contains(parts[0])) {
      parts.removeAt(0);
    }
    return parts.isEmpty ? t : parts.join(' ').trim();
  }
}
