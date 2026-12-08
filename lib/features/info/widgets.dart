import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/app/links.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// The address the info pages' full text lives at on the web.
String thetaWebUrl(String path) => 'https://app.theta.dk$path';

/// An info page: a title bar and a readable column of [children]. Works
/// signed out (these pages are public).
class InfoPage extends StatelessWidget {
  const InfoPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: barTitle(context, Text(title))),
      body: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: listPadding(context, constraints.maxWidth),
          children: [SkinPageHeading(title), ...children],
        ),
      ),
    );
  }
}

/// A box on an info page (`Card` upstream), with an optional heading.
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, this.heading, required this.children});

  final String? heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return PanelCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (heading != null) ...[
              Semantics(
                header: true,
                child: Text(
                  heading!,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// A link line ending in "›": a Theta path opens in the app, anything else
/// in the browser (`LinkList` upstream).
class InfoLink extends StatelessWidget {
  const InfoLink(this.label, this.href, {super.key});

  final String label;
  final String href;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.centerLeft,
        ),
        onPressed: () => openHref(context, href),
        child: Text('$label ›', textAlign: TextAlign.start),
      ),
    );
  }
}

/// A short intro and a button to the full text on the web, for the pages
/// whose text is not in Theta's message modules (legal and static pages).
class WebOnlyInfoPage extends StatelessWidget {
  const WebOnlyInfoPage({
    super.key,
    required this.title,
    required this.intro,
    required this.path,
  });

  final String title;
  final String intro;

  /// The page's path on the web, e.g. `/privatlivspolitik`.
  final String path;

  @override
  Widget build(BuildContext context) {
    final app = SettingsAppMessages.of(context);
    return InfoPage(
      title: title,
      children: [
        InfoBox(
          children: [
            Text(intro, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(app.infoFullTextOnWeb),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => openLink(thetaWebUrl(path)),
                icon: const Icon(Icons.open_in_new),
                label: Text(app.openOnWeb),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Theta's small text format in the FAQ, the user guide and the app guide
/// (`FaqText` upstream): blank-line paragraphs, `- ` and `1. ` lists, `## `
/// headings, `**bold**`, `*italic*` and `[links](/path)`.
class FaqText extends StatelessWidget {
  const FaqText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    final blocks = text.split('\n\n');
    final children = <Widget>[];
    for (final block in blocks) {
      final lines = block.split('\n');
      if (children.isNotEmpty) children.add(const SizedBox(height: 10));
      if (lines.every((l) => l.startsWith('- '))) {
        children.add(
          _List(
            items: [for (final l in lines) l.substring(2)],
            markers: [for (final _ in lines) '•'],
            style: base,
          ),
        );
      } else if (lines.every((l) => RegExp(r'^\d+\. ').hasMatch(l))) {
        children.add(
          _List(
            items: [
              for (final l in lines) l.replaceFirst(RegExp(r'^\d+\. '), ''),
            ],
            markers: [for (var i = 0; i < lines.length; i++) '${i + 1}.'],
            style: base,
          ),
        );
      } else if (block.startsWith('## ')) {
        children.add(
          InlineText(
            block.substring(3),
            style: base?.copyWith(fontWeight: FontWeight.w600),
          ),
        );
      } else {
        children.add(InlineText(block, style: base));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items, required this.markers, this.style});

  final List<String> items;
  final List<String> markers;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 24, child: Text(markers[i], style: style)),
                Expanded(child: InlineText(items[i], style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

/// One line or paragraph with `**bold**`, `*italic*` and `[text](href)`.
class InlineText extends StatefulWidget {
  const InlineText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<InlineText> createState() => _InlineTextState();
}

class _InlineTextState extends State<InlineText> {
  static final _pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|\[(.+?)\]\((.+?)\)');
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

  List<InlineSpan> _spans(String text, ColorScheme scheme) {
    final out = <InlineSpan>[];
    var last = 0;
    for (final m in _pattern.allMatches(text)) {
      if (m.start > last) {
        out.add(TextSpan(text: text.substring(last, m.start)));
      }
      if (m.group(1) != null) {
        out.add(
          TextSpan(
            style: const TextStyle(fontWeight: FontWeight.w600),
            children: _spans(m.group(1)!, scheme),
          ),
        );
      } else if (m.group(2) != null) {
        out.add(
          TextSpan(
            style: const TextStyle(fontStyle: FontStyle.italic),
            children: _spans(m.group(2)!, scheme),
          ),
        );
      } else {
        final href = m.group(4)!;
        final r = TapGestureRecognizer()
          ..onTap = () => href.startsWith('mailto:')
              ? openLink(href)
              : openHref(context, href);
        _recognizers.add(r);
        out.add(
          TextSpan(
            text: m.group(3),
            recognizer: r,
            style: TextStyle(
              color: scheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        );
      }
      last = m.end;
    }
    if (last < text.length) out.add(TextSpan(text: text.substring(last)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final scheme = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(style: widget.style, children: _spans(widget.text, scheme)),
    );
  }
}
