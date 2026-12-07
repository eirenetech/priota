import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/app/links.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/info/info_api.dart';
import 'package:priota/features/info/models.dart';
import 'package:priota/features/info/widgets.dart';
import 'package:priota/features/reports/widgets.dart' show MsgText;
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/about.dart';
import 'package:priota/l10n/theta/about_faq.dart';
import 'package:priota/l10n/theta/get_the_app.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// om.theta.dk, the project's own site, for what the page only sums up.
const _projectSite = 'https://om.theta.dk';

/// The day the page's text last changed upstream (app/om/page.tsx UPDATED).
final _updated = DateTime.utc(2026, 12, 6, 12);

/// The public group the help box sends people to (prod's).
const _welcomeGroupPath = '/grupper/316305051440143';

/// The group's own name, the same in every language (data, not UI text).
const _welcomeGroupName = 'Velkommen til Theta';
const _supportEmail = 'admin@theta.dk';
const _pressEmail = 'tine@osogdata.dk';

/// `/om`: what Theta is and who is behind it, the questions asked most, and
/// the practical things: getting the app, the versions and help
/// (app/om/page.tsx upstream). Public.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  /// A failure is null, not an error: the version rows then say "ukendt".
  late final Future<PlatformInfo?> _meta = AppScope.api(
    context,
  ).platformInfo().then<PlatformInfo?>((m) => m, onError: (_) => null);

  @override
  Widget build(BuildContext context) {
    final t = AboutMessages.of(context);
    final tag = appLocaleOf(context).intlTag;
    return InfoPage(
      title: t.heading,
      children: [
        _platform(t),
        _project(t),
        _questions(context, t),
        _getTheApp(context, t),
        FutureBuilder<PlatformInfo?>(
          future: _meta,
          builder: (context, snap) => _versions(
            context,
            t,
            snap.connectionState == ConnectionState.done,
            snap.data,
          ),
        ),
        _help(context, t),
        Center(
          child: Text(
            t.lastUpdated(DateFormat.yMMMMd(tag).format(_updated)),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _platform(AboutMessages t) => InfoBox(
    heading: t.platformHeading,
    children: [
      Text(t.platformMission),
      const SizedBox(height: 10),
      Text(t.platformFeatures),
      const SizedBox(height: 10),
      Text(t.beta),
      const SizedBox(height: 8),
      InfoLink(t.guideLink, '/om/brugervejledning'),
      InfoLink(t.privacyLink, '/privatlivspolitik'),
      InfoLink(t.termsLink, '/vilkaar-for-brug'),
      InfoLink(t.accessibilityLink, '/tilgaengelighed'),
      InfoLink(t.linkInterop, '$_projectSite/interoperabilitet/'),
    ],
  );

  Widget _project(AboutMessages t) => InfoBox(
    heading: t.projectHeading,
    children: [
      Text(t.projectOwners),
      const SizedBox(height: 10),
      Text(t.projectStart),
      const SizedBox(height: 8),
      InfoLink(t.linkTeam, '$_projectSite/holdet/'),
      InfoLink(t.linkSupport, '$_projectSite/tilkendegivelser/'),
      InfoLink(t.linkDescription, '$_projectSite/projektbeskrivelse/'),
    ],
  );

  Widget _questions(BuildContext context, AboutMessages t) {
    final topics = faqTopics(AboutFaqMessages.of(context));
    return InfoBox(
      heading: t.faqHeading,
      children: [
        if (t.faqIntro.isNotEmpty) Text(t.faqIntro),
        const SizedBox(height: 8),
        Semantics(
          label: t.faqTopics,
          child: Column(
            children: [
              for (final topic in topics)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(topic.name),
                  subtitle: Text(t.questionCount(topic.questions.length)),
                  children: [
                    for (final (q, a) in topic.questions)
                      ExpansionTile(
                        title: Text(q),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          12,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [FaqText(a)],
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _getTheApp(BuildContext context, AboutMessages t) => InfoBox(
    heading: t.appHeading,
    children: [
      Text(GetTheAppMessages.of(context).aboutBody),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          onPressed: () => openHref(context, '/hent-appen'),
          child: Text(t.appButton),
        ),
      ),
    ],
  );

  Widget _versions(
    BuildContext context,
    AboutMessages t,
    bool loaded,
    PlatformInfo? meta,
  ) {
    String version(String? v) {
      if (v == null || v.isEmpty) return t.unknown;
      final parts = v.split('.');
      return parts.length >= 2 ? '${parts[0]}.${parts[1]}' : v;
    }

    final built = meta?.serverBuiltAt;
    final tag = appLocaleOf(context).intlTag;
    return InfoBox(
      heading: t.versionHeading,
      children: [
        if (!loaded)
          const LinearProgressIndicator()
        else ...[
          _row(
            t.versionServer,
            version(meta?.serverVersion),
            built == null
                ? null
                : t.updated(DateFormat.yMMMMd(tag).format(built.toLocal())),
          ),
          if (meta?.latestIos != null)
            _row(t.versionIphone, meta!.latestIos!, null),
          if (meta?.latestAndroid != null)
            _row(t.versionAndroid, meta!.latestAndroid!, null),
        ],
        const SizedBox(height: 4),
        InfoLink(t.whatsNew, '/om/nyheder'),
      ],
    );
  }

  Widget _row(String label, String value, String? note) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 90, child: Text(label)),
        Expanded(child: Text(note == null ? value : '$value · $note')),
      ],
    ),
  );

  Widget _help(BuildContext context, AboutMessages t) {
    final bold = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    Widget line(String lead, String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(lead, style: bold),
          TextButton(onPressed: onTap, child: Text(label)),
        ],
      ),
    );
    return InfoBox(
      heading: t.helpHeading,
      children: [
        MsgText(t.helpBulb(const RichSpan.text('💡'))),
        line(
          t.getStarted,
          t.guideShort,
          () => openHref(context, '/om/brugervejledning'),
        ),
        line(t.mailUs, _supportEmail, () => openLink('mailto:$_supportEmail')),
        line(
          t.askUsers,
          _welcomeGroupName,
          () => openHref(context, _welcomeGroupPath),
        ),
        line(t.press, _pressEmail, () => openLink('mailto:$_pressEmail')),
      ],
    );
  }
}

/// One FAQ topic: its name and its questions with their answers.
class FaqTopic {
  const FaqTopic(this.name, this.questions);
  final String name;
  final List<(String, String)> questions;
}

/// `FAQ_TOPICS` upstream (lib/i18n/messages/aboutFaq.ts), in order.
List<FaqTopic> faqTopics(AboutFaqMessages f) => [
  FaqTopic(f.t1, [
    (f.t1q1, f.t1q1a),
    (f.t1q2, f.t1q2a),
    (f.t1q3, f.t1q3a),
    (f.t1q4, f.t1q4a),
  ]),
  FaqTopic(f.t2, [
    (f.t2q1, f.t2q1a),
    (f.t2q2, f.t2q2a),
    (f.t2q3, f.t2q3a),
    (f.t2q4, f.t2q4a),
    (f.t2q5, f.t2q5a),
    (f.t2q6, f.t2q6a),
    (f.t2q7, f.t2q7a),
  ]),
  FaqTopic(f.t3, [(f.t3q1, f.t3q1a), (f.t3q2, f.t3q2a), (f.t3q3, f.t3q3a)]),
  FaqTopic(f.t4, [
    (f.t4q1, f.t4q1a),
    (f.t4q2, f.t4q2a),
    (f.t4q3, f.t4q3a),
    (f.t4q4, f.t4q4a),
    (f.t4q5, f.t4q5a),
  ]),
  FaqTopic(f.t5, [
    (f.t5q1, f.t5q1a),
    (f.t5q2, f.t5q2a),
    (f.t5q3, f.t5q3a),
    (f.t5q4, f.t5q4a),
    (f.t5q5, f.t5q5a),
  ]),
  FaqTopic(f.t6, [
    (f.t6q1, f.t6q1a),
    (f.t6q2, f.t6q2a),
    (f.t6q3, f.t6q3a),
    (f.t6q4, f.t6q4a),
    (f.t6q5, f.t6q5a),
    (f.t6q6, f.t6q6a),
    (f.t6q7, f.t6q7a),
    (f.t6q8, f.t6q8a),
    (f.t6q9, f.t6q9a),
  ]),
  FaqTopic(f.t7, [(f.t7q1, f.t7q1a), (f.t7q2, f.t7q2a)]),
];
