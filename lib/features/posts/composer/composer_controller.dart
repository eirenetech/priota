import 'package:material_ui/material_ui.dart';

/// A mention in the composer: shown as "@label", sent as [token] (`@[7]`,
/// `@[7|Anna]` for a trimmed one, `@[alle]` for everyone).
class MentionToken {
  const MentionToken(this.label, this.token);

  final String label;
  final String token;

  Map<String, String> toJson() => {'label': label, 'token': token};

  static MentionToken? fromJson(Object? v) {
    if (v is! Map) return null;
    final l = v['label'], t = v['token'];
    return l is String && t is String ? MentionToken(l, t) : null;
  }
}

/// The text of a composer, with the mentions it holds. The field shows
/// "@Anna Andersen"; [rawMarkdown] sends what Theta stores: `@[7]` (see
/// Theta's `serializeEditorToRaw`).
class ComposerController extends TextEditingController {
  ComposerController({super.text});

  final List<MentionToken> _mentions = [];

  List<MentionToken> get mentions => List.unmodifiable(_mentions);

  /// Replaces [start, end) (the "@que" being typed) with a mention and a
  /// space, and puts the caret after it.
  void insertMention(String label, String token, int start, int end) {
    _mentions.removeWhere((m) => m.label == label);
    _mentions.add(MentionToken(label, token));
    replaceRange(start, end, '@$label ');
  }

  /// Inserts [snippet] at the caret (or the end), with a space after it
  /// unless one follows already.
  void insertAtCaret(String snippet, {bool space = true}) {
    final sel = selection;
    final at = sel.isValid ? sel.start : text.length;
    final endAt = sel.isValid ? sel.end : text.length;
    final after = endAt < text.length ? text[endAt] : '';
    final add = space && after != ' ' && after != '\n' ? '$snippet ' : snippet;
    replaceRange(at, endAt, add);
  }

  void replaceRange(int start, int end, String insert) {
    final t = text;
    final s = start.clamp(0, t.length);
    final e = end.clamp(s, t.length);
    value = TextEditingValue(
      text: t.replaceRange(s, e, insert),
      selection: TextSelection.collapsed(offset: s + insert.length),
    );
  }

  /// Wraps the selection in [before]/[after] (bold, italic, underline).
  void wrapSelection(String before, String after) {
    final sel = selection;
    if (!sel.isValid) {
      replaceRange(text.length, text.length, '$before$after');
      value = value.copyWith(
        selection: TextSelection.collapsed(offset: text.length - after.length),
      );
      return;
    }
    final inner = sel.textInside(text);
    value = TextEditingValue(
      text: text.replaceRange(sel.start, sel.end, '$before$inner$after'),
      selection: inner.isEmpty
          ? TextSelection.collapsed(offset: sel.start + before.length)
          : TextSelection(
              baseOffset: sel.start + before.length,
              extentOffset: sel.start + before.length + inner.length,
            ),
    );
  }

  /// Starts the caret's line with [prefix] ("## ", "- ", "1. ").
  void prefixLine(String prefix) {
    final sel = selection;
    final at = sel.isValid ? sel.start : text.length;
    final lineStart = text.lastIndexOf('\n', at == 0 ? 0 : at - 1) + 1;
    final start = at == 0 ? 0 : lineStart;
    value = TextEditingValue(
      text: text.replaceRange(start, start, prefix),
      selection: TextSelection.collapsed(offset: at + prefix.length),
    );
  }

  /// The markdown Theta stores: mentions as tokens.
  String get rawMarkdown {
    var out = text;
    final sorted = [..._mentions]
      ..sort((a, b) => b.label.length.compareTo(a.label.length));
    for (var i = 0; i < sorted.length; i++) {
      final m = sorted[i];
      out = out.replaceAllMapped(
        RegExp('(?<!\\S)@${RegExp.escape(m.label)}(?![\\wÀ-ž])'),
        (_) => '\u0000$i\u0000',
      );
    }
    return out.replaceAllMapped(
      RegExp('\u0000(\\d+)\u0000'),
      (x) => sorted[int.parse(x.group(1)!)].token,
    );
  }

  /// Loads stored markdown into the field: `@[7]` and `@[7|Anna]` become
  /// "@Name" ([names] maps ids to names, from the rendered body).
  void setRaw(String raw, {Map<String, String> names = const {}}) {
    _mentions.clear();
    final shown = raw.replaceAllMapped(
      RegExp(r'@\[(\d+|alle)(?:\|([^\]]+))?\]'),
      (m) {
        final id = m.group(1)!;
        final label = m.group(2) ?? names[id] ?? (id == 'alle' ? 'alle' : id);
        if (!_mentions.any((x) => x.label == label)) {
          _mentions.add(MentionToken(label, m.group(0)!));
        }
        return '@$label';
      },
    );
    value = TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: shown.length),
    );
  }

  /// Restores a draft: its text and the mentions it held.
  void restore(String shown, List<MentionToken> mentions) {
    _mentions
      ..clear()
      ..addAll(mentions);
    value = TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: shown.length),
    );
  }

  @override
  void clear() {
    _mentions.clear();
    super.clear();
  }

  /// Mentions drawn in the primary colour while typing.
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (_mentions.isEmpty || (withComposing && value.composing.isValid)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final color = Theme.of(context).colorScheme.primary;
    final pattern = RegExp(
      _mentions.map((m) => RegExp.escape('@${m.label}')).join('|'),
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return TextSpan(style: style, children: spans);
  }
}

/// What is being typed before the caret: "@que" (a mention) or ":smi" (an
/// emoji shortcode), at the start or after whitespace (Theta's
/// `extractMentionQuery`).
class Trigger {
  const Trigger(this.char, this.query, this.start, this.end);

  final String char;
  final String query;
  final int start;
  final int end;
}

Trigger? triggerAt(TextEditingValue v) {
  final sel = v.selection;
  if (!sel.isValid || !sel.isCollapsed) return null;
  final caret = sel.start;
  final text = v.text;
  for (var i = caret - 1; i >= 0 && caret - i <= 33; i--) {
    final c = text[i];
    if (c == '@' || c == ':') {
      if (i > 0 && !RegExp(r'\s').hasMatch(text[i - 1])) return null;
      final q = text.substring(i + 1, caret);
      if (c == ':' && !RegExp(r'^[a-z0-9_-]*$').hasMatch(q)) return null;
      if (c == '@' && q.isEmpty) return null;
      return Trigger(c, q, i, caret);
    }
    if (RegExp(r'\s').hasMatch(c)) return null;
  }
  return null;
}
