// Hand-ported function messages (i18n-a half), checked against the output of
// the upstream TypeScript in next-app/lib/i18n/messages.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/about.dart';
import 'package:priota/l10n/theta/admin.dart';
import 'package:priota/l10n/theta/admin_feedback.dart';
import 'package:priota/l10n/theta/admin_verification.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_attachments.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/c_dms.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/c_group.dart';
import 'package:priota/l10n/theta/c_group_header.dart';
import 'package:priota/l10n/theta/c_polls.dart';
import 'package:priota/l10n/theta/c_reactions.dart';
import 'package:priota/l10n/theta/c_search.dart';
import 'package:priota/l10n/theta/c_sub_group_tree.dart';
import 'package:priota/l10n/theta/decisions.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/dms.dart';

const da = AppLocale.da;
const en = AppLocale.en;
const kl = AppLocale.kl;

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });

  group('plurals', () {
    test('cComments.gapComments', () {
      final d = CCommentsMessages.forLocale(da),
          e = CCommentsMessages.forLocale(en);
      final k = CCommentsMessages.forLocale(kl);
      expect(d.gapComments(0), '0 kommentarer');
      expect(d.gapComments(1), '1 kommentar');
      expect(d.gapComments(2), '2 kommentarer');
      expect(e.gapComments(0), '0 comments');
      expect(e.gapComments(1), '1 comment');
      expect(e.gapComments(2), '2 comments');
      expect(k.gapComments(1), 'oqaaseqaat 1');
      expect(k.gapComments(2), 'oqaaseqaatit 2');
    });

    test('cPolls.votes and cReactions.showMoreReactions', () {
      expect(CPollsMessages.forLocale(en).votes(0), '0 votes');
      expect(CPollsMessages.forLocale(en).votes(1), '1 vote');
      expect(CPollsMessages.forLocale(da).votes(2), '2 stemmer');
      expect(
        CReactionsMessages.forLocale(da).showMoreReactions(1),
        'Vis 1 reaktion mere',
      );
      expect(
        CReactionsMessages.forLocale(da).showMoreReactions(2),
        'Vis 2 flere reaktioner',
      );
      expect(
        CReactionsMessages.forLocale(en).showMoreReactions(1),
        'Show 1 more reaction',
      );
    });

    test('adminVerification.unverified', () {
      final d = AdminVerificationMessages.forLocale(da);
      expect(d.unverified(1), '1 aktiv konto er ikke verificeret.');
      expect(d.unverified(2), '2 aktive konti er ikke verificeret.');
      expect(
        AdminVerificationMessages.forLocale(en).announceSent('today', 1),
        'The announcement was sent today to 1 person.',
      );
    });

    test('adminFeedback.syncResult', () {
      expect(
        AdminFeedbackMessages.forLocale(da).syncResult(1, 0, 0),
        'Tjekkede 1 sag i Linear — ingen ændringer.',
      );
      expect(
        AdminFeedbackMessages.forLocale(da).syncResult(2, 1, 2),
        'Tjekkede 2 sager i Linear — opdaterede 1. 2 sager kunne ikke læses og blev sprunget over.',
      );
      expect(
        AdminFeedbackMessages.forLocale(en).syncResult(3, 2, 1),
        "Checked 3 items in Linear — updated 2. 1 item couldn't be read and was skipped.",
      );
      expect(
        AdminFeedbackMessages.forLocale(en).replySent('5 Dec', null, 'Hi'),
        'Reply sent 5 Dec · Hi',
      );
      expect(
        AdminFeedbackMessages.forLocale(da).markSolvedFor('Anders'),
        "Markér Anders' feedback som løst",
      );
    });

    test('cAttachments.describeMedia', () {
      final d = CAttachmentsMessages.forLocale(da);
      expect(d.describeMedia(2, 1), 'Beskriv dine billeder og din video');
      expect(d.describeMedia(2, 2), 'Beskriv dine billeder og videoer');
      expect(d.describeMedia(1, 0), 'Beskriv dit billede');
      expect(
        CAttachmentsMessages.forLocale(en).describeMedia(1, 0),
        'Describe your image',
      );
      expect(
        CAttachmentsMessages.forLocale(en).describeMedia(0, 2),
        'Describe your videos',
      );
    });

    test('cSubGroupTree.flipWithdrawn and lists', () {
      final d = CSubGroupTreeMessages.forLocale(da);
      expect(
        d.flipWithdrawn(2, 1),
        '2 ansøgninger og 1 invitation trækkes også tilbage.',
      );
      expect(
        CSubGroupTreeMessages.forLocale(en).flipWithdrawn(0, 3),
        '3 invitations will also be withdrawn.',
      );
      expect(d.alsoLeaves(['A', 'B', 'C']), 'Du forlader også A, B og C.');
      expect(d.whoMembers(null), 'Medlemmer af overgruppen');
    });

    test('dms.tenureYears', () {
      expect(DmsMessages.forLocale(en).tenureYears(1, 0), 'Member for 1 year');
      expect(
        DmsMessages.forLocale(da).tenureYears(2, 1),
        'Medlem i 2 år og 1 måned',
      );
      expect(
        DmsMessages.forLocale(kl).tenureYears(2, 3),
        'Ukiut 2-t qaammatillu 3-t ilaasortaavoq',
      );
    });

    test('about.tally', () {
      expect(
        AboutMessages.forLocale(
          da,
        ).tally((tilfoejet: 3, aendret: 0, fikset: 4)),
        '3 ting tilføjet og 4 ting fikset',
      );
      expect(
        AboutMessages.forLocale(
          en,
        ).tally((tilfoejet: 1, aendret: 2, fikset: 3)),
        '1 added, 2 changed and 3 fixed',
      );
      expect(
        AboutMessages.forLocale(
          kl,
        ).tally((tilfoejet: 1, aendret: 0, fikset: 2)),
        'ilanngussaq 1 aamma aaqqitat 2',
      );
      expect(
        AboutMessages.forLocale(
          da,
        ).tally((tilfoejet: 0, aendret: 0, fikset: 0)),
        '',
      );
    });
  });

  group('Greenlandic', () {
    test('klCase endings', () {
      expect(AdminMessages.forLocale(kl).invitedBy('Anna'), 'Anna-p qaaqquaa');
      expect(AdminMessages.forLocale(kl).invitedBy('Kor'), 'Kor-ip qaaqquaa');
      expect(
        CGroupMessages.forLocale(kl).welcomeTo('Naboerne'),
        'Naboerne-mut tikilluarit',
      );
      expect(
        CSearchMessages.forLocale(kl).commentOn('Kor'),
        '“Kor”-imut oqaaseqaat',
      );
    });

    test('klNum endings', () {
      expect(
        CEventsMessages.forLocale(kl).repeatCapped(50),
        'Nangeqattaartoq 50-ip ulluini unissaaq.',
      );
      expect(
        CEventsMessages.forLocale(kl).repeatCapped(20),
        'Nangeqattaartoq 20-p ulluini unissaaq.',
      );
    });

    test('an unreviewed Greenlandic function message is the Danish one', () {
      expect(
        CGroupMessages.forLocale(kl).withoutLocation(2, '2'),
        '2 har ingen placering',
      );
      expect(
        DmInviteMessages.forLocale(kl).invitedToChat('Anna', null),
        'Anna har inviteret dig til en gruppesamtale',
      );
    });

    test('a ReactNode with a Greenlandic ending after it', () {
      final msg = DmsMessages.forLocale(
        kl,
      ).groupChatFor(const RichSpan.link('Kor', '/grupper/kor'), 'Kor');
      expect(
        msg.plain,
        'Eqimattatut oqaloqatigiinneq Kor-ip ilaasortaanut tamanut',
      );
    });
  });

  group('choices', () {
    test('cEvents', () {
      expect(CEventsMessages.forLocale(en).monthShort(4), 'MAY');
      expect(CEventsMessages.forLocale(kl).monthShort(7), 'AGG');
      expect(
        CEventsMessages.forLocale(da).seriesRepeats('biweekly', '1. dec.'),
        'Gentages hver 2. uge til 1. dec.',
      );
      expect(CEventsMessages.forLocale(en).posts(1), '1 post');
    });

    test('decisions.heading', () {
      expect(
        DecisionsMessages.forLocale(da).heading(true, 'hidden'),
        'Din kommentar er skjult',
      );
      expect(
        DecisionsMessages.forLocale(en).heading(false, null),
        'Your post was removed by a moderator',
      );
    });

    test('cGroupHeader.privacy', () {
      expect(
        CGroupHeaderMessages.forLocale(en).privacy('restricted'),
        'Restricted',
      );
      expect(CGroupHeaderMessages.forLocale(en).privacy('unknown'), isNull);
    });
  });

  test('a date message, with the date formatted as Theta does', () {
    final when = DateTime(2026, 10, 2);
    expect(
      CPollsMessages.forLocale(
        da,
      ).closesOn(DateFormat('d. MMM y', da.intlTag).format(when)),
      'Lukker 2. okt. 2026',
    );
    expect(
      CPollsMessages.forLocale(
        en,
      ).closesOn(DateFormat('d MMM y', en.intlTag).format(when)),
      'Closes 2 Oct 2026',
    );
  });

  group('RichMsg', () {
    test('auth.privacyNote', () {
      RichSpan terms(String t) => RichSpan.link(t, '/vilkaar-for-brug');
      RichSpan policy(String t) => RichSpan.link(t, '/privatlivspolitik');
      final msg = AuthMessages.forLocale(da).privacyNote(policy, terms);
      expect(
        msg.plain,
        'Når du opretter en konto, accepterer du vores vilkår for brug, og vi behandler dine oplysninger som beskrevet i vores privatlivspolitik.',
      );
      expect(msg.spans.where((s) => s.href != null).map((s) => s.href), [
        '/vilkaar-for-brug',
        '/privatlivspolitik',
      ]);
    });

    test('auth.confirmationSent joins JSX lines with a space', () {
      expect(
        AuthMessages.forLocale(
          en,
        ).confirmationSent(const RichSpan.bold('a@b.dk')).plain,
        "We've sent a confirmation email to a@b.dk. Click the link to activate your account.",
      );
    });

    test('cDms.handledBy leaves out a missing time', () {
      expect(
        CDmsMessages.forLocale(en).handledBy('Ann', null).plain,
        'Handled by Ann',
      );
      expect(
        CDmsMessages.forLocale(
          en,
        ).handledBy('Ann', const RichSpan.text('today')).plain,
        'Handled by Ann today',
      );
    });

    test('cComposer.submitHint', () {
      final msg = CComposerMessages.forLocale(
        en,
      ).submitHint((k) => RichSpan.bold(k), 'Ctrl');
      expect(msg.plain, 'Ctrl + Enter to send · Enter for a new line');
      expect(msg.spans.first.bold, isTrue);
    });
  });
}
