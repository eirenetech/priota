import 'package:material_ui/material_ui.dart';

import 'package:priota/modules/modules.dart';
import 'package:priota/features/posts/composer/composer_controller.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/common.dart';

/// The "Aa" row: bold, italic, underline, heading, lists and links, written
/// as the markdown Theta's editor writes (`**b**`, `*i*`, `<ins>u</ins>`,
/// `## `, `- `, `1. `, `[text](url)`).
class FormattingBar extends StatelessWidget {
  const FormattingBar({super.key, required this.controller, this.lists = true});

  final ComposerController controller;

  /// Headings and lists are for posts only.
  final bool lists;

  @override
  Widget build(BuildContext context) {
    final m = CComposerMessages.of(context);
    Widget b(String tip, IconData icon, VoidCallback onTap) =>
        IconButton(tooltip: tip, icon: Icon(icon), onPressed: onTap);
    return Wrap(
      children: [
        b(
          '${m.bold} (${m.boldShortcut})',
          Icons.format_bold,
          () => controller.wrapSelection('**', '**'),
        ),
        b(
          '${m.italic} (${m.italicShortcut})',
          Icons.format_italic,
          () => controller.wrapSelection('*', '*'),
        ),
        b(
          '${m.underline} (${m.underlineShortcut})',
          Icons.format_underline,
          () => controller.wrapSelection('<ins>', '</ins>'),
        ),
        if (lists) ...[
          b(m.heading, Icons.title, () => controller.prefixLine('## ')),
          b(
            m.bulletList,
            Icons.format_list_bulleted,
            () => controller.prefixLine('- '),
          ),
          b(
            m.numberedList,
            Icons.format_list_numbered,
            () => controller.prefixLine('1. '),
          ),
        ],
        b(
          '${m.link} (${m.linkShortcut})',
          Icons.link,
          () => insertLink(context, controller),
        ),
        // Tools from the enabled modules (dictation, later).
        ModuleComposerTools(host: TextEditingComposerHost(controller)),
      ],
    );
  }
}

/// Normalises a typed link: a bare domain gets `https://`, an e-mail
/// address `mailto:`; anything else not http(s)/mailto is refused.
String? normaliseLink(String input) {
  final v = input.trim();
  if (v.isEmpty) return null;
  if (RegExp(r'^(https?://|mailto:)', caseSensitive: false).hasMatch(v)) {
    return v;
  }
  if (RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) return 'mailto:$v';
  if (RegExp(r'^[^\s/]+\.[^\s]+$').hasMatch(v)) return 'https://$v';
  return null;
}

/// Asks for a link's text and address and inserts `[text](url)`.
Future<void> insertLink(
  BuildContext context,
  ComposerController controller,
) async {
  final m = CComposerMessages.of(context);
  final common = CommonMessages.of(context);
  final sel = controller.selection;
  final textCtl = TextEditingController(
    text: sel.isValid ? sel.textInside(controller.text) : '',
  );
  final urlCtl = TextEditingController();
  String? error;
  final result = await showDialog<(String, String)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(m.link),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtl,
              decoration: InputDecoration(labelText: m.linkText),
            ),
            TextField(
              controller: urlCtl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: m.linkUrl,
                errorText: error,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(common.cancel),
          ),
          FilledButton(
            onPressed: () {
              final url = normaliseLink(urlCtl.text);
              if (url == null) {
                setState(() => error = m.linkInvalid);
                return;
              }
              Navigator.pop(ctx, (textCtl.text.trim(), url));
            },
            child: Text(m.insertLink),
          ),
        ],
      ),
    ),
  );
  textCtl.dispose();
  urlCtl.dispose();
  if (result == null) return;
  final (text, url) = result;
  final label = (text.isEmpty ? url : text).replaceAllMapped(
    RegExp(r'[\[\]\\]'),
    (x) => '\\${x.group(0)}',
  );
  final safeUrl = url
      .replaceAll(' ', '%20')
      .replaceAll('(', '%28')
      .replaceAll(')', '%29');
  final at = sel.isValid ? sel.start : controller.text.length;
  final end = sel.isValid ? sel.end : controller.text.length;
  controller.replaceRange(at, end, '[$label]($safeUrl)');
}
