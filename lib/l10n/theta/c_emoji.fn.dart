// HAND-WRITTEN Dart ports of the function messages in cEmoji.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_emoji.dart';

/// [key] is an `EmojiCategory` (next-app/lib/emoji/categories.ts): smileys,
/// people, nature, food, travel, activities, objects, symbols, flags.
typedef CEmojiCategoryFn = String Function(String key);

// ---- cEmoji.category ----
String _daCategory(String key) =>
    const {
      'smileys': 'Smileys',
      'people': 'Mennesker',
      'nature': 'Natur',
      'food': 'Mad & drikke',
      'travel': 'Rejser & steder',
      'activities': 'Aktiviteter',
      'objects': 'Objekter',
      'symbols': 'Symboler',
      'flags': 'Flag',
    }[key] ??
    key;
String _enCategory(String key) =>
    const {
      'smileys': 'Smileys',
      'people': 'People',
      'nature': 'Nature',
      'food': 'Food & drink',
      'travel': 'Travel & places',
      'activities': 'Activities',
      'objects': 'Objects',
      'symbols': 'Symbols',
      'flags': 'Flags',
    }[key] ??
    key;
String _klCategory(String key) =>
    const {
      'smileys': 'Kiinnat',
      'people': 'Inuit',
      'nature': 'Pinngortitaq',
      'food': 'Nerisassat imigassallu',
      'travel': 'Angalaneq sumiiffiillu',
      'activities': 'Sammisassat',
      'objects': 'Atortut',
      'symbols': 'Ilisarnaatit',
      'flags': 'Erfalasut',
    }[key] ??
    key;
