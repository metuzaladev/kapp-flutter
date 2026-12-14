import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// UI texts in Estonian, English and Russian.
///
/// The texts live in `assets/i18n/<language>.json`, grouped by screen. A screen asks for a
/// text with its key, for example `context.t('home.greeting', {'name': 'Freddy'})`.
///
/// * `{name}` in a text is replaced with the matching argument.
/// * A text that depends on a number is an object with plural forms, for example
///   `{"one": "{count} koer", "other": "{count} koera"}`, and is read with
///   `context.plural('common.dogs', 3)`. Russian also uses the forms `few` and `many`.
/// * A missing key shows the key itself, so it is easy to spot on the screen.
class Translations {
  Translations(this.languageCode, this._texts);

  final String languageCode;
  final Map<String, Object> _texts;

  static const supportedLanguages = ['et', 'en', 'ru'];

  /// All languages, read once when the app starts (see [preload]).
  static final _loaded = <String, Translations>{};

  /// Reads every language before the first frame, so switching the language is instant
  /// and the first screen never shows without its texts. Called in main().
  static Future<void> preload() async {
    for (final code in supportedLanguages) {
      _loaded[code] = await load(code);
    }
  }

  /// Reads `assets/i18n/<language>.json` and flattens it to keys like `home.greeting`.
  static Future<Translations> load(String languageCode) async {
    final raw = await rootBundle.loadString('assets/i18n/$languageCode.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final texts = <String, Object>{};
    void flatten(String prefix, Map<String, dynamic> map) {
      for (final entry in map.entries) {
        final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
        final value = entry.value;
        if (value is Map<String, dynamic> && !isPluralForms(value)) {
          flatten(key, value);
        } else {
          texts[key] = value as Object;
        }
      }
    }

    flatten('', json);
    return Translations(languageCode, texts);
  }

  /// A map is a set of plural forms when it has "other" and nothing but plural form names
  /// (so a group like `{"glass": …, "equipment": …, "other": …}` stays a normal group).
  static bool isPluralForms(Map<String, dynamic> map) =>
      map.containsKey('other') && map.keys.every(_pluralForms.contains);

  static const _pluralForms = {'zero', 'one', 'two', 'few', 'many', 'other'};

  /// The text for [key] with `{placeholders}` filled from [args].
  String text(String key, [Map<String, Object> args = const {}]) {
    final value = _texts[key];
    if (value is! String) return key;
    return _fill(value, args);
  }

  /// Whether there is a text for [key] (used for breeds the user typed in themselves).
  bool has(String key) => _texts.containsKey(key);

  /// The plural form of [key] that matches [count]; `{count}` is filled in automatically.
  String plural(String key, int count, [Map<String, Object> args = const {}]) {
    final value = _texts[key];
    if (value is! Map) return key;
    final forms = value.cast<String, String>();
    final form = forms[_pluralCategory(count)] ?? forms['other']!;
    return _fill(form, {...args, 'count': count});
  }

  String _fill(String template, Map<String, Object> args) {
    var result = template;
    args.forEach((name, value) => result = result.replaceAll('{$name}', '$value'));
    return result;
  }

  /// Which plural form a number needs. Estonian and English only have "one" and "other";
  /// Russian chooses between "one" (1, 21…), "few" (2–4, 22–24…) and "many" (5–20, 25…).
  String _pluralCategory(int n) {
    if (languageCode != 'ru') return n == 1 ? 'one' : 'other';
    final lastDigit = n % 10;
    final lastTwo = n % 100;
    if (lastDigit == 1 && lastTwo != 11) return 'one';
    if (lastDigit >= 2 && lastDigit <= 4 && (lastTwo < 12 || lastTwo > 14)) return 'few';
    return 'many';
  }
}

/// Connects [Translations] to Flutter's localization system (MaterialApp.localizationsDelegates).
class TranslationsDelegate extends LocalizationsDelegate<Translations> {
  const TranslationsDelegate();

  @override
  bool isSupported(Locale locale) => Translations.supportedLanguages.contains(locale.languageCode);

  @override
  Future<Translations> load(Locale locale) {
    final preloaded = Translations._loaded[locale.languageCode];
    // A SynchronousFuture lets Flutter build the screen in the same frame.
    return preloaded != null ? SynchronousFuture(preloaded) : Translations.load(locale.languageCode);
  }

  @override
  bool shouldReload(TranslationsDelegate old) => false;
}

/// Short access from any widget: `context.t('key')` and `context.plural('key', n)`.
extension TranslationsContext on BuildContext {
  Translations get translations => Localizations.of<Translations>(this, Translations)!;

  String t(String key, [Map<String, Object> args = const {}]) => translations.text(key, args);

  String plural(String key, int count, [Map<String, Object> args = const {}]) => translations.plural(key, count, args);

  String get languageCode => translations.languageCode;

  /// "Luna, Rex ja Charlie" — names joined with commas and the word for "and".
  String listOf(List<String> names) {
    if (names.length < 2) return names.join();
    return '${names.sublist(0, names.length - 1).join(', ')} ${t('common.and')} ${names.last}';
  }
}
