import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapp/l10n/translations.dart';

/// Reads one translation file and flattens it to `section.key` → text (or plural forms).
Map<String, Object> _load(String language) {
  final json = jsonDecode(File('assets/i18n/$language.json').readAsStringSync()) as Map<String, dynamic>;
  final result = <String, Object>{};
  void walk(String prefix, Map<String, dynamic> map) {
    for (final entry in map.entries) {
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
      final value = entry.value;
      if (value is Map<String, dynamic> && !Translations.isPluralForms(value)) {
        walk(key, value);
      } else {
        result[key] = value as Object;
      }
    }
  }

  walk('', json);
  return result;
}

Set<String> _placeholders(Object value) {
  final text = value is Map ? value.values.join(' ') : '$value';
  return RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();
}

void main() {
  final et = _load('et');

  test('English and Russian have exactly the same keys as Estonian', () {
    for (final language in ['en', 'ru']) {
      final other = _load(language);
      expect(other.keys.toSet().difference(et.keys.toSet()), isEmpty, reason: 'extra keys in $language');
      expect(et.keys.toSet().difference(other.keys.toSet()), isEmpty, reason: 'missing keys in $language');
    }
  });

  test('every language uses the same placeholders', () {
    for (final language in ['en', 'ru']) {
      final other = _load(language);
      for (final key in et.keys) {
        expect(_placeholders(other[key]!), _placeholders(et[key]!), reason: '$language: $key');
      }
    }
  });

  test('Russian plurals have the forms one, few and many', () {
    final ru = _load('ru');
    for (final entry in ru.entries.where((e) => e.value is Map)) {
      expect((entry.value as Map).keys, containsAll(['one', 'few', 'many']), reason: entry.key);
    }
  });

  test('every key used in lib/ exists', () {
    final used = <String>{};
    final pattern = RegExp(r"""(?:\.t|\.plural|showDone)\(\s*(?:context,\s*)?'([a-zA-Z0-9_.]+)'""");
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      // Comments may show example keys, so only code lines count.
      final code = file.readAsLinesSync().where((line) => !line.trimLeft().startsWith('//')).join('\n');
      used.addAll(pattern.allMatches(code).map((m) => m.group(1)!));
    }
    final missing = used.where((key) => !et.containsKey(key)).toList();
    expect(missing, isEmpty);
  });

  test('placeholders and plural forms are filled in', () {
    final ru = Translations('ru', {
      'dogs': {'one': '{count} собака', 'few': '{count} собаки', 'many': '{count} собак', 'other': '{count} собаки'},
      'hello': 'Привет, {name}!',
    });
    expect(ru.text('hello', {'name': 'Мари'}), 'Привет, Мари!');
    expect(ru.plural('dogs', 1), '1 собака');
    expect(ru.plural('dogs', 3), '3 собаки');
    expect(ru.plural('dogs', 5), '5 собак');
    expect(ru.plural('dogs', 11), '11 собак');
    expect(ru.plural('dogs', 21), '21 собака');
    expect(ru.plural('dogs', 24), '24 собаки');

    final et = Translations('et', {
      'dogs': {'one': '{count} koer', 'other': '{count} koera'},
    });
    expect(et.plural('dogs', 1), '1 koer');
    expect(et.plural('dogs', 6), '6 koera');
    expect(et.text('missing.key'), 'missing.key');
  });
}
