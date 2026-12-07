import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/reactions.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_emoji.dart';
import 'package:priota/l10n/theta/c_mentions.dart';
import 'package:priota/ui/net_image.dart';

/// People in a group, loaded once per group for the session when the whole
/// list fits in one page (`page.hasMore == false`).
final _memberCache = <String, Future<Paged<MentionCandidate>>>{};

/// One row in the suggestion list.
class _Suggestion {
  _Suggestion.person(MentionCandidate p)
    : label = p.name,
      token = '@[${p.id}]',
      avatar = p.avatar,
      emojiUrl = null,
      everyone = false;

  _Suggestion.everyone()
    : label = 'alle',
      token = '@[alle]',
      avatar = null,
      emojiUrl = null,
      everyone = true;

  _Suggestion.emoji(CustomEmoji e)
    : label = e.shortcode,
      token = ':${e.shortcode}:',
      avatar = null,
      emojiUrl = e.url,
      everyone = false;

  final String label;
  final String token;
  final Avatar? avatar;
  final String? emojiUrl;
  final bool everyone;
}

/// The composer's text field (Theta's `RichTextInput`, as a plain markdown
/// field): "@" suggests people in the group and inserts a mention, ":"
/// suggests the group's own emoji, ↑/↓/Enter/Tab/Escape drive the list.
/// Ctrl/Cmd+Enter submits; with [submitOnEnter] on desktop Enter does too
/// (Shift+Enter is a line break). Ctrl/Cmd+B, I, U format the selection.
class ComposerField extends StatefulWidget {
  const ComposerField({
    super.key,
    required this.controller,
    this.focusNode,
    this.groupRef,
    this.canMentionEveryone = false,
    this.onSubmit,
    this.submitOnEnter = false,
    this.hintText,
    this.semanticLabel,
    this.minLines = 1,
    this.maxLines = 8,
    this.enabled = true,
    this.autofocus = false,
    this.onEscape,
  });

  final ComposerController controller;
  final FocusNode? focusNode;

  /// The group's id: mentions and custom emoji are scoped to it. Without it
  /// there are no suggestions (`GET /users` needs a scope).
  final String? groupRef;

  /// `@alle`: moderators, not anonymous, not when editing.
  final bool canMentionEveryone;
  final VoidCallback? onSubmit;
  final bool submitOnEnter;
  final String? hintText;
  final String? semanticLabel;
  final int minLines;
  final int maxLines;
  final bool enabled;
  final bool autofocus;
  final VoidCallback? onEscape;

  @override
  State<ComposerField> createState() => _ComposerFieldState();
}

class _ComposerFieldState extends State<ComposerField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  List<_Suggestion> _suggestions = const [];
  int _selected = 0;
  Trigger? _trigger;
  Timer? _debounce;
  int _searchSeq = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(ComposerField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _debounce?.cancel();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    final t = triggerAt(widget.controller.value);
    if (t == null || widget.groupRef == null) {
      if (_suggestions.isNotEmpty || _trigger != null) {
        setState(() {
          _suggestions = const [];
          _trigger = null;
        });
      }
      return;
    }
    if (_trigger?.query == t.query && _trigger?.char == t.char) return;
    _trigger = t;
    if (t.char == '@') {
      _searchPeople(t.query);
    } else {
      _searchEmoji(t.query);
    }
  }

  Future<void> _searchPeople(String query) async {
    final api = AppScope.api(context);
    final ref = widget.groupRef!;
    final seq = ++_searchSeq;
    Paged<MentionCandidate> all;
    try {
      all = await _memberCache.putIfAbsent(
        ref,
        () => api.mentionCandidates(ref).catchError((Object e) {
          _memberCache.remove(ref);
          throw e;
        }),
      );
    } on ApiException {
      return;
    }
    List<MentionCandidate> people;
    final q = query.toLowerCase();
    if (!all.hasMore) {
      int rank(MentionCandidate p) {
        final n = p.name.toLowerCase();
        if (n.startsWith(q)) return 0;
        if (n.split(RegExp(r'\s+')).any((w) => w.startsWith(q))) return 1;
        return n.contains(q) ? 2 : 3;
      }

      people = all.items.where((p) => rank(p) < 3).toList()
        ..sort((a, b) => rank(a).compareTo(rank(b)));
    } else {
      _debounce?.cancel();
      final done = Completer<void>();
      _debounce = Timer(const Duration(milliseconds: 200), done.complete);
      await done.future;
      if (seq != _searchSeq || !mounted) return;
      try {
        people = (await api.mentionCandidates(ref, query: query)).items;
      } on ApiException {
        return;
      }
    }
    if (seq != _searchSeq || !mounted) return;
    final me = AppScope.read(context).me?.id;
    final rows = [
      for (final p in people.take(8))
        if (p.id != me) _Suggestion.person(p),
    ];
    if (widget.canMentionEveryone && 'alle'.startsWith(q)) {
      if (q == 'alle') {
        rows.insert(0, _Suggestion.everyone());
      } else if (rows.isNotEmpty) {
        rows.add(_Suggestion.everyone());
      }
    }
    setState(() {
      _suggestions = rows;
      _selected = 0;
    });
  }

  Future<void> _searchEmoji(String query) async {
    final seq = ++_searchSeq;
    final list = await cachedGroupEmojis(
      AppScope.api(context),
      widget.groupRef!,
    );
    if (seq != _searchSeq || !mounted) return;
    final rows = [
      for (final e in list.where((e) => e.shortcode.startsWith(query)))
        _Suggestion.emoji(e),
      for (final e in list.where(
        (e) => !e.shortcode.startsWith(query) && e.shortcode.contains(query),
      ))
        _Suggestion.emoji(e),
    ].take(20).toList();
    setState(() {
      _suggestions = rows;
      _selected = 0;
    });
  }

  void _pick(_Suggestion s) {
    final t = _trigger;
    if (t == null) return;
    final c = widget.controller;
    if (s.emojiUrl != null) {
      c.replaceRange(t.start, t.end, '');
      c.insertAtCaret(s.token);
    } else {
      c.insertMention(s.label, s.token, t.start, t.end);
    }
    setState(() {
      _suggestions = const [];
      _trigger = null;
    });
    _focus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final hw = HardwareKeyboard.instance;
    final mod = hw.isControlPressed || hw.isMetaPressed;
    final enter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;

    if (_suggestions.isNotEmpty) {
      if (key == LogicalKeyboardKey.arrowDown) {
        setState(() => _selected = (_selected + 1) % _suggestions.length);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        setState(
          () => _selected =
              (_selected - 1 + _suggestions.length) % _suggestions.length,
        );
        return KeyEventResult.handled;
      }
      if ((enter && !mod) || key == LogicalKeyboardKey.tab) {
        _pick(_suggestions[_selected.clamp(0, _suggestions.length - 1)]);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.escape) {
        setState(() {
          _suggestions = const [];
          _trigger = null;
        });
        return KeyEventResult.handled;
      }
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (enter && mod) {
      widget.onSubmit?.call();
      return KeyEventResult.handled;
    }
    if (enter &&
        widget.submitOnEnter &&
        isDesktop &&
        !hw.isShiftPressed &&
        !hw.isAltPressed) {
      widget.onSubmit?.call();
      return KeyEventResult.handled;
    }
    if (mod && !hw.isShiftPressed) {
      final c = widget.controller;
      if (key == LogicalKeyboardKey.keyB) {
        c.wrapSelection('**', '**');
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyI) {
        c.wrapSelection('*', '*');
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyU) {
        c.wrapSelection('<ins>', '</ins>');
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.escape && widget.onEscape != null) {
      widget.onEscape!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final mentions = CMentionsMessages.of(context);
    final emoji = CEmojiMessages.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: widget.hintText,
              labelText: null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (_suggestions.isNotEmpty)
          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (var i = 0; i < _suggestions.length; i++)
                    ListTile(
                      dense: true,
                      selected: i == _selected,
                      leading: _leading(_suggestions[i]),
                      title: Text(
                        _suggestions[i].emojiUrl != null
                            ? ':${_suggestions[i].label}:'
                            : _suggestions[i].label,
                      ),
                      subtitle: _suggestions[i].everyone
                          ? Text(mentions.notifyEveryone)
                          : _suggestions[i].emojiUrl != null
                          ? Text(emoji.groupChip)
                          : null,
                      onTap: () => _pick(_suggestions[i]),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _leading(_Suggestion s) {
    if (s.emojiUrl != null) {
      return NetImage(s.emojiUrl, width: 24, height: 24, fit: BoxFit.contain);
    }
    if (s.everyone) return const Icon(Icons.campaign_outlined);
    return UserAvatar(avatar: s.avatar, name: s.label, size: 28);
  }
}

/// The "⌘ + Enter" / "Ctrl + Enter" hint under a composer on desktop.
class SubmitHint extends StatelessWidget {
  const SubmitHint({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return const SizedBox.shrink();
    final mac = Theme.of(context).platform == TargetPlatform.macOS;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    // Upstream's `kbd` returns a <kbd> element: a bold span here.
    final Object hint = CComposerMessages.of(
      context,
    ).submitHint((String k) => RichSpan.bold(k), mac ? '⌘' : 'Ctrl');
    return hint is RichMsg
        ? RichMessageText(hint, style: style)
        : Text(hint.toString(), style: style);
  }
}
