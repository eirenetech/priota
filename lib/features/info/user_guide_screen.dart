import 'package:material_ui/material_ui.dart';

import 'package:priota/features/info/widgets.dart';
import 'package:priota/l10n/theta/user_guide.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

typedef _K = String Function(UserGuideMessages t);

/// A step: its text and the screenshot beside it; or a heading that starts
/// a second list under the same guide (guides.ts upstream).
class _Step {
  const _Step(this.text, [this.shot]) : heading = null;
  const _Step.heading(_K this.heading) : text = null, shot = null;
  final _K? text;
  final String? shot;
  final _K? heading;
}

class _Guide {
  const _Guide({
    required this.id,
    required this.title,
    required this.intro,
    required this.web,
    required this.app,
    this.notes = const [],
    this.why = false,
  });
  final String id;
  final _K title;
  final _K intro;
  final List<_Step> web;
  final List<_Step> app;
  final List<_K> notes;
  final bool why;
}

/// THE SEVEN GUIDES, in the order a newcomer needs them (guides.ts).
final _guides = <_Guide>[
  _Guide(
    id: 'find-grupper',
    title: (t) => t.findTitle,
    intro: (t) => t.findIntro,
    web: [
      _Step((t) => t.findWeb1, 'find-1'),
      _Step((t) => t.findStep2, 'find-2'),
      _Step((t) => t.findWeb3, 'find-3'),
    ],
    app: [
      _Step((t) => t.findApp1, 'find-1'),
      _Step((t) => t.findStep2, 'find-2'),
      _Step((t) => t.findApp3, 'find-3'),
    ],
    notes: [(t) => t.findNote],
  ),
  _Guide(
    id: 'opret-gruppe',
    title: (t) => t.createTitle,
    intro: (t) => t.createIntro,
    web: [
      _Step((t) => t.createWeb1, 'opret-0'),
      _Step((t) => t.createWebExplore, 'opret-1'),
      _Step((t) => t.createStep2, 'opret-2'),
      _Step((t) => t.createStep3, 'opret-3'),
      _Step((t) => t.createStep4, 'opret-4'),
      _Step((t) => t.createStep5),
      _Step((t) => t.createStep6),
    ],
    app: [
      _Step((t) => t.createApp1, 'opret-1'),
      _Step((t) => t.createStep2, 'opret-2'),
      _Step((t) => t.createStep3, 'opret-3'),
      _Step((t) => t.createStep4, 'opret-4'),
      _Step((t) => t.createStep5),
      _Step((t) => t.createStep6),
    ],
  ),
  _Guide(
    id: 'inviter',
    title: (t) => t.inviteTitle,
    intro: (t) => t.inviteIntro,
    web: [
      _Step((t) => t.inviteWeb1, 'inviter-1'),
      _Step((t) => t.inviteWeb2, 'inviter-2'),
      _Step((t) => t.inviteWeb3, 'inviter-3'),
      _Step((t) => t.inviteStep4),
    ],
    app: [
      _Step((t) => t.inviteApp1, 'inviter-1'),
      _Step((t) => t.inviteApp2, 'inviter-2'),
      _Step((t) => t.inviteApp3, 'inviter-3'),
      _Step((t) => t.inviteStep4),
    ],
    notes: [(t) => t.inviteNote],
  ),
  _Guide(
    id: 'begivenhed',
    title: (t) => t.eventTitle,
    intro: (t) => t.eventIntro,
    web: [
      _Step((t) => t.eventWeb1, 'begivenhed-0'),
      _Step((t) => t.eventWeb2, 'begivenhed-2'),
      _Step((t) => t.eventWebGroup, 'begivenhed-3'),
      _Step((t) => t.eventStepType, 'begivenhed-4'),
      _Step((t) => t.eventWebLast, 'begivenhed-5'),
    ],
    app: [
      _Step((t) => t.eventApp1, 'begivenhed-1'),
      _Step((t) => t.eventAppGroup, 'begivenhed-2'),
      _Step((t) => t.eventStepType, 'begivenhed-3'),
      _Step((t) => t.eventAppLast, 'begivenhed-4'),
    ],
    notes: [(t) => t.eventNote],
  ),
  _Guide(
    id: 'gruppebesked',
    title: (t) => t.dmTitle,
    intro: (t) => t.dmIntro,
    web: [
      _Step((t) => t.dmWeb1, 'besked-1'),
      _Step((t) => t.dmWeb2, 'besked-2'),
      _Step((t) => t.dmStep3),
      _Step.heading((t) => t.dmInviteHeading),
      _Step((t) => t.dmWebInvite1, 'besked-3'),
      _Step((t) => t.dmWebInvite2, 'besked-4'),
    ],
    app: [
      _Step((t) => t.dmApp1, 'besked-1'),
      _Step((t) => t.dmApp2, 'besked-2'),
      _Step((t) => t.dmStep3),
      _Step.heading((t) => t.dmInviteHeading),
      _Step((t) => t.dmAppInvite1, 'besked-3'),
      _Step((t) => t.dmAppInvite2, 'besked-4'),
      _Step((t) => t.dmAppInvite3, 'besked-5'),
    ],
  ),
  _Guide(
    id: 'gruppechat',
    title: (t) => t.chatTitle,
    intro: (t) => t.chatIntro,
    web: [
      _Step((t) => t.chatWeb1, 'chat-1'),
      _Step((t) => t.chatWeb2, 'chat-2'),
      _Step((t) => t.chatWeb3, 'chat-3'),
      _Step((t) => t.chatStep4, 'chat-4'),
    ],
    app: [
      _Step((t) => t.chatApp1, 'chat-0'),
      _Step((t) => t.chatAppMenu, 'chat-1'),
      _Step((t) => t.chatApp2, 'chat-2'),
      _Step((t) => t.chatApp3, 'chat-3'),
      _Step((t) => t.chatStep4, 'chat-4'),
    ],
    notes: [(t) => t.chatNote1, (t) => t.chatNote2],
  ),
  _Guide(
    id: 'verificering',
    title: (t) => t.verifyTitle,
    intro: (t) => t.verifyIntro,
    web: [
      _Step((t) => t.verifyWeb1, 'verificer-1'),
      _Step((t) => t.verifyWeb2, 'verificer-2'),
      _Step((t) => t.verifyStep3),
    ],
    app: [
      _Step((t) => t.verifyApp1, 'verificer-0'),
      _Step((t) => t.verifyAppTab, 'verificer-1'),
      _Step((t) => t.verifyApp2),
      _Step((t) => t.verifyStep3),
    ],
    notes: [(t) => t.verifyNote],
    why: true,
  ),
];

/// `/om/brugervejledning`: seven short guides with pictures (UserGuide.tsx
/// upstream). The screenshots are Theta's own, from the web; the reader
/// picks the computer's or the app's. Public.
class UserGuideScreen extends StatefulWidget {
  const UserGuideScreen({super.key, this.screenshots = true});

  /// Off in tests, which have no network.
  final bool screenshots;

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> {
  String _platform = 'web';
  final _keys = [for (final _ in _guides) GlobalKey()];

  @override
  Widget build(BuildContext context) {
    final t = UserGuideMessages.of(context);
    final theme = Theme.of(context);
    return InfoPage(
      title: t.title,
      children: [
        InfoBox(
          children: [
            FaqText(t.intro),
            const SizedBox(height: 12),
            Text(t.platformLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'web', label: Text(t.platformWeb)),
                ButtonSegment(value: 'app', label: Text(t.platformApp)),
              ],
              selected: {_platform},
              onSelectionChanged: (s) => setState(() => _platform = s.first),
            ),
            const SizedBox(height: 8),
            Text(t.ringHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Text(t.beforeTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            FaqText(t.beforeBody),
            const SizedBox(height: 16),
            Text(t.contents, style: theme.textTheme.titleMedium),
            for (final (i, g) in _guides.indexed)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    final ctx = _keys[i].currentContext;
                    if (ctx != null) Scrollable.ensureVisible(ctx);
                  },
                  child: Text('${i + 1}. ${g.title(t)}'),
                ),
              ),
          ],
        ),
        for (final (i, g) in _guides.indexed)
          KeyedSubtree(key: _keys[i], child: _section(context, t, g, i + 1)),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    UserGuideMessages t,
    _Guide g,
    int number,
  ) {
    final steps = _platform == 'web' ? g.web : g.app;
    final theme = Theme.of(context);
    final children = <Widget>[FaqText(g.intro(t))];
    var n = 0;
    for (final s in steps) {
      if (s.heading != null) {
        n = 0;
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(s.heading!(t), style: theme.textTheme.titleMedium),
          ),
        );
        continue;
      }
      n++;
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                child: Text('$n.', style: theme.textTheme.titleSmall),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FaqText(s.text!(t)),
                    if (s.shot != null && widget.screenshots)
                      _Screenshot(_platform, s.shot!),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    for (final note in g.notes) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FaqText(note(t)),
        ),
      );
    }
    if (g.why) {
      // The folded "why, and what we keep" (VerificationWhy) is on the web.
      children.add(
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () =>
                openLink(thetaWebUrl('/om/brugervejledning#verificering')),
            icon: const Icon(Icons.open_in_new),
            label: Text(t.verifyWhy),
          ),
        ),
      );
    }
    return InfoBox(heading: '$number. ${g.title(t)}', children: children);
  }
}

/// A screenshot from Theta's site (`/brugervejledning/<platform>/<id>.webp`),
/// at most half its pixels wide; the step beside it says what it shows.
class _Screenshot extends StatelessWidget {
  const _Screenshot(this.platform, this.id);

  final String platform;
  final String id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: NetImage(
            thetaWebUrl('/brugervejledning/$platform/$id.webp'),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
