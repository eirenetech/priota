// A sentence with a bold word or a link in it, as one message.
//
// Upstream writes these as functions returning JSX (`.tsx` message modules):
//   readTerms: (link) => <>Read the <a href="/vilkaar-for-brug">terms</a>.</>
// In Priota such a message returns a [RichMsg], and a JSX parameter (a
// ReactNode the caller passes in) becomes a [RichSpan] parameter:
//   RichMsg _enReadTerms() => RichMsg([
//     RichSpan.text('Read the '),
//     RichSpan.link('terms', '/vilkaar-for-brug'),
//     RichSpan.text('.'),
//   ]);
// Show it with `RichMessageText(m.readTerms())`, or `msg.plain` where only
// text fits (a tooltip, a toast).

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/app/links.dart';

class RichSpan {
  const RichSpan._(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.href,
    this.children,
  });

  const RichSpan.text(String text) : this._(text);
  const RichSpan.bold(String text) : this._(text, bold: true);
  const RichSpan.italic(String text) : this._(text, italic: true);

  /// [href] is a Theta path (`/indstillinger`) or a full URL; it opens with
  /// `openHref`, so a Theta page opens in the app.
  const RichSpan.link(String text, String href) : this._(text, href: href);

  /// Several spans as one argument (a JSX fragment passed in).
  const RichSpan.group(List<RichSpan> children)
    : this._('', children: children);

  final String text;
  final bool bold;
  final bool italic;
  final String? href;
  final List<RichSpan>? children;

  String get plain =>
      children == null ? text : children!.map((c) => c.plain).join();
}

class RichMsg {
  const RichMsg(this.spans);

  /// A plain string as a rich message.
  RichMsg.plainText(String text) : spans = [RichSpan.text(text)];

  final List<RichSpan> spans;

  String get plain => spans.map((s) => s.plain).join();

  @override
  String toString() => plain;
}

/// Renders a [RichMsg]: bold and italic spans styled, links tappable.
class RichMessageText extends StatefulWidget {
  const RichMessageText(this.message, {super.key, this.style, this.textAlign});

  final RichMsg message;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<RichMessageText> createState() => _RichMessageTextState();
}

class _RichMessageTextState extends State<RichMessageText> {
  final _recognizers = <TapGestureRecognizer>[];

  void _clear() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  InlineSpan _span(RichSpan s, ColorScheme scheme) {
    if (s.children != null) {
      return TextSpan(
        children: [for (final c in s.children!) _span(c, scheme)],
      );
    }
    TapGestureRecognizer? r;
    if (s.href != null) {
      final href = s.href!;
      r = TapGestureRecognizer()..onTap = () => openHref(context, href);
      _recognizers.add(r);
    }
    return TextSpan(
      text: s.text,
      recognizer: r,
      style: TextStyle(
        fontWeight: s.bold ? FontWeight.w700 : null,
        fontStyle: s.italic ? FontStyle.italic : null,
        color: s.href != null ? scheme.primary : null,
        decoration: s.href != null ? TextDecoration.underline : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final scheme = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [for (final s in widget.message.spans) _span(s, scheme)],
      ),
      textAlign: widget.textAlign,
    );
  }
}
