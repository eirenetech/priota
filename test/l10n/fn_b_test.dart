// Function messages ported by i18n-b, checked against the exact output of
// the upstream TypeScript (osogdata/theta, next-app/lib/i18n/messages).

import 'package:flutter_test/flutter_test.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/dms_bubble.dart';
import 'package:priota/l10n/theta/dms_compose.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/l10n/theta/dms_report.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/l10n/theta/event_attendance_admin.dart';
import 'package:priota/l10n/theta/event_faq.dart';
import 'package:priota/l10n/theta/event_organizers.dart';
import 'package:priota/l10n/theta/event_signup.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/feed.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/l10n/theta/group_create.dart';
import 'package:priota/l10n/theta/group_documents.dart';
import 'package:priota/l10n/theta/group_report.dart';
import 'package:priota/l10n/theta/group_share.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/l10n/theta/groups_admin.dart';
import 'package:priota/l10n/theta/groups_admin2.dart';
import 'package:priota/l10n/theta/illegal_report.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/l10n/theta/inviter.dart';
import 'package:priota/l10n/theta/launch_create.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/l10n/theta/notification_menu.dart';
import 'package:priota/l10n/theta/recommended.dart';
import 'package:priota/l10n/theta/search.dart';
import 'package:priota/l10n/theta/settings_account.dart';
import 'package:priota/l10n/theta/settings_notifications.dart';
import 'package:priota/l10n/theta/settings_privacy.dart';
import 'package:priota/l10n/theta/staff_verdicts.dart';
import 'package:priota/l10n/theta/tips.dart';
import 'package:priota/l10n/theta/verification.dart';
import 'package:priota/l10n/theta/welcome.dart';
import 'package:priota/l10n/theta/welcome_posts.dart';

void main() {
  test('format: dates and counts', () {
    // A date message: "fredag d. 12. september 2026 kl. 17.00".
    final d = DateTime(2026, 9, 12, 17);
    final da = FormatMessages.da;
    expect(
      da.dateAtTime(
        da.fullDate(
          da.weekday(d.weekday % 7),
          d.day,
          da.month(d.month),
          d.year,
        ),
        '17.00',
      ),
      'lørdag d. 12. september 2026 kl. 17.00',
    );
    final en = FormatMessages.en;
    expect(
      en.fullDate(en.weekday(5), 12, en.month(9), 2026),
      'Friday 12 September 2026',
    );
    expect(en.dateAtTime('12 Sept 2026', '17:00'), '12 Sept 2026 at 17:00');
    final kl = FormatMessages.kl;
    expect(
      kl.fullDate(kl.weekday(0), 11, kl.month(10), 2026),
      'sapaat 11. oktober 2026',
    );
    expect(kl.monthYear(8, 2025), 'aggustimi 2025-mi');
    expect(da.monthYear(8, 2025), 'august 2025');
    expect(kl.count('1.234', kl.member(1234)), 'ilaasortat 1.234');
    expect(da.count('1.234', da.member(1234)), '1.234 medlemmer');
    expect(da.member(1), 'medlem');
    expect(en.interested(2), 'interested');
    // klPending: Greenlandic shows the Danish word.
    expect(kl.comment(2), 'kommentarer');
    expect(
      da.tooLarge(da.fileTooLarge, '12,5 MB', 10),
      'Filen er for stor (12,5 MB). Grænsen er 10 MB.',
    );
    expect(da.municipality('København'), 'Københavns Kommune');
    expect(da.municipality('Aalborg'), 'Aalborg Kommune');
    expect(en.municipality('Aalborg'), 'Aalborg Municipality');
  });

  test('dmsBubble: showMedia plurals and klCase', () {
    expect(DmsBubbleMessages.da.showMedia(1, false), 'Vis billede');
    expect(DmsBubbleMessages.da.showMedia(2, false), 'Vis 2 billeder');
    expect(
      DmsBubbleMessages.en.showMedia(3, true),
      'Show 3 pictures and videos',
    );
    expect(
      DmsBubbleMessages.da.awaitingVideo(2),
      'Sendes, når videoerne er klar',
    );
    expect(
      DmsBubbleMessages.kl.systemNameCleared('Aviaaja'),
      'Aviaaja-p oqaloqatigiinnerup aqqa peerpaa',
    );
    expect(
      DmsBubbleMessages.kl.systemNameCleared('Niels'),
      'Niels-ip oqaloqatigiinnerup aqqa peerpaa',
    );
    // klPending: shown in Danish.
    expect(
      DmsBubbleMessages.kl.systemRemovedBy('Niels', 'Bo'),
      'Niels fjernede Bo fra samtalen',
    );
    expect(
      DmsBubbleMessages.en.systemRenamed('Anna', 'Kor'),
      'Anna renamed the conversation to “Kor”',
    );
  });

  test('dmsCompose and dmsMenu: lists and plurals', () {
    expect(
      DmsComposeMessages.da.groupRequestNotice(['Anna', 'Bo', 'Cecilie']),
      'Anna, Bo og Cecilie får beskeden som en anmodning, fordi I ikke har skrevet sammen før.',
    );
    expect(
      DmsComposeMessages.en.groupRequestNotice(['Anna']),
      "Anna gets the message as a request, because you haven't written together before.",
    );
    expect(
      DmsComposeMessages.kl.groupRequestNotice(['Anna', 'Niels']),
      'Oqariartuut Anna aamma Niels-imi qinnuteqaatitut tiguneqarpoq, siornatigut allaqatigiissimannginnersi pissutigalugu.',
    );
    expect(
      DmsComposeMessages.en.searchFailed('signedOut'),
      "You're signed out of Theta",
    );
    expect(
      DmsComposeMessages.da.postParticipants(0),
      'Opslagets forfatter og dem, der har kommenteret.',
    );
    expect(DmsMenuMessages.da.muteFor(null), 'Indtil jeg slår den til');
    expect(DmsMenuMessages.da.muteFor(1), 'I 1 time');
    expect(DmsMenuMessages.da.muteFor(8), 'I 8 timer');
    expect(DmsMenuMessages.kl.muteFor(8), 'Nalunaaquttap akunnerini 8-ni');
    expect(
      DmsMenuMessages.da.unmuteUntil('14.00', null),
      'Slå lyd til (slået fra til 14.00)',
    );
    expect(
      DmsMenuMessages.en.unmuteUntil('14:00', 'Friday'),
      'Unmute (muted until Friday 14:00)',
    );
    expect(DmsMenuMessages.kl.blockBody(null).startsWith('Inuup '), isTrue);
    expect(DmsMenuMessages.da.blockTitle(null), 'Bloker personen?');
  });

  test('dmsReport and feed: RichMsg', () {
    final msg = DmsReportMessages.da.aboutToReport(const RichSpan.bold('Anna'));
    expect(msg.plain, 'Du er ved at anmelde Anna.');
    expect(msg.spans[1].bold, isTrue);
    expect(
      DmsReportMessages.kl.aboutToReport(const RichSpan.bold('Anna')).plain,
      'Anna nalunaarutigilerpat.',
    );
    expect(
      DmsReportMessages.en.adminsSee(null),
      "The group's admins only see the messages this person has sent you. The rest of the conversation is private.",
    );
    final hint = FeedMessages.en.emptyHint((t) => RichSpan.link(t, '/grupper'));
    expect(hint.plain, 'Explore groups and find communities to follow.');
    expect(hint.spans.first.href, '/grupper');
    expect(FeedMessages.da.newPosts(1), '1 nyt opslag');
    expect(FeedMessages.da.newPosts(0), '0 nye opslag');
    expect(FeedMessages.kl.newPosts(2), 'allagarsiussat nutaat 2');
  });

  test('groups.subGroupCount plurals', () {
    expect(GroupsMessages.da.subGroupCount(0), '0 undergrupper');
    expect(GroupsMessages.da.subGroupCount(1), '1 undergruppe');
    expect(GroupsMessages.en.subGroupCount(2), '2 subgroups');
    expect(GroupsMessages.kl.subGroupCount(1), 'eqimattat ataaniittut 1');
  });
  test('groups.matchCount', () {
    expect(GroupsMessages.da.matchCount(3, true), '3+ match');
    expect(GroupsMessages.en.matchCount(1, false), '1 match');
    expect(GroupsMessages.en.matchCount(1, true), '1+ matches');
    expect(GroupsMessages.kl.matchCount(2, false), 'Naapertuuttut 2');
  });
  test('groups.noSubGroupsMatch kl uses klCase', () {
    expect(
      GroupsMessages.kl.noSubGroupsMatch('Nuuk'),
      '“Nuuk-imi” eqimattat ataaniittunik tulluartoqanngilaq.',
    );
    expect(
      GroupsMessages.kl.noSubGroupsMatch('Aviaaja'),
      '“Aviaaja-mi” eqimattat ataaniittunik tulluartoqanngilaq.',
    );
  });
  test('groupCreate.rulesSummary and tabsSummary', () {
    expect(GroupCreateMessages.da.rulesSummary(0, null), 'Ingen regler');
    expect(
      GroupCreateMessages.da.rulesSummary(1, 0),
      '1 regel, ingen spørgsmål',
    );
    expect(GroupCreateMessages.en.rulesSummary(2, 1), '2 rules, 1 question');
    expect(
      GroupCreateMessages.da.tabsSummary('moderators_only', [
        'Galleri',
        'Begivenheder',
        'Om',
      ], null),
      'Kun gruppeadministrator og ordstyrere lægger dokumenter op. Skjuler Galleri, Begivenheder og Om.',
    );
    expect(
      GroupCreateMessages.en.tabsSummary(null, [], 'members'),
      'Everyone adds emojis. All tabs are shown.',
    );
  });
  test('groupCreate.ruleBody kl uses klNum', () {
    expect(GroupCreateMessages.en.ruleBody(3), 'More about rule 3');
    expect(GroupCreateMessages.da.wizardChangeLabel('Navn'), 'Ændr navn');
  });
  test('groupDocuments.deleteFolderTitle plurals', () {
    expect(
      GroupDocumentsMessages.da.deleteFolderTitle('Referater', 0),
      'Slet mappen Referater?',
    );
    expect(
      GroupDocumentsMessages.da.deleteFolderTitle('Referater', 1),
      'Slet mappen Referater og filen i den?',
    );
    expect(
      GroupDocumentsMessages.en.deleteFolderTitle('Minutes', 2),
      'Delete the folder Minutes and all 2 files?',
    );
  });
  test('groupDocuments.folderUploaded', () {
    expect(GroupDocumentsMessages.da.folderUploaded(1, null), '1 fil lagt op.');
    expect(
      GroupDocumentsMessages.en.folderUploaded(3, 'Minutes'),
      '3 files uploaded to Minutes.',
    );
    expect(
      GroupDocumentsMessages.da.folderSkipped(['a.exe', 'b.bat']),
      '2 filer kunne ikke lægges op, tjek at filtypen er tilladt: a.exe, b.bat.',
    );
  });
  test('groupReport.reason', () {
    expect(GroupReportMessages.da.reason('spam'), 'Spam eller svindel');
    expect(GroupReportMessages.en.reason('other'), 'Something else');
    expect(
      GroupReportMessages.da.reported('Anna', 'Strikkeklubben'),
      'Anna anmeldte Strikkeklubben',
    );
  });
  test('groupShare.draft ends with the name', () {
    final s = GroupShareMessages.en.draft(
      'Knitters',
      'https://theta.dk/g/x',
      'Anna',
    );
    expect(s.startsWith('Hi everyone!\n\nShall we get'), isTrue);
    expect(s.endsWith('Join here: https://theta.dk/g/x\n\nAnna'), isTrue);
    expect(
      GroupShareMessages.da.draft('G', 'u', ''),
      endsWith('Kom med her: u'),
    );
  });

  test('inviter.signups: 0/1/2 in three languages', () {
    expect(InviterMessages.da.signups(0), 'Ingen er kommet med endnu');
    expect(InviterMessages.da.signups(1), '1 er kommet med');
    expect(InviterMessages.da.signups(2), '2 er kommet med');
    expect(InviterMessages.en.signups(0), 'Nobody has joined yet');
    expect(InviterMessages.en.signups(1), '1 has joined');
    expect(InviterMessages.en.signups(2), '2 have joined');
    expect(InviterMessages.kl.signups(2), 'Inuit 2 isersimapput');
  });
  test('groupsAdmin2.joinCount: plurals and a Greenlandic klNum ending', () {
    expect(
      GroupsAdmin2Messages.da.joinCount(0),
      'Ingen er kommet ind via linket endnu.',
    );
    expect(
      GroupsAdmin2Messages.da.joinCount(1),
      '1 person er kommet ind via linket.',
    );
    expect(
      GroupsAdmin2Messages.en.joinCount(2),
      '2 people have joined through the link.',
    );
    expect(
      GroupsAdmin2Messages.kl.joinCount(2),
      '2-t linki atorlugu isersimapput.',
    );
    expect(
      GroupsAdmin2Messages.kl.joinCount(13),
      '13-it linki atorlugu isersimapput.',
    );
  });
  test('groupsAdmin2: English plural on the total, Danish always plural', () {
    expect(GroupsAdmin2Messages.en.groupsProgress(1, 1), '1 of 1 group');
    expect(GroupsAdmin2Messages.en.groupsProgress(0, 2), '0 of 2 groups');
    expect(GroupsAdmin2Messages.da.groupsProgress(1, 1), '1 af 1 grupper');
    expect(GroupsAdmin2Messages.en.sendToGroups(1), 'Send to 1 group');
    expect(GroupsAdmin2Messages.da.sendToGroups(1), 'Send til 1 grupper');
    expect(
      GroupsAdmin2Messages.kl.groupsProgress(3, 10),
      'eqimattat 10-t ilaat 3',
    );
  });
  test('groupsAdmin2.joinedVia: with and without an inviter', () {
    expect(
      GroupsAdmin2Messages.da.joinedVia('Haven', 'Anna'),
      'Kom ind via Haven (inviteret af Anna)',
    );
    expect(
      GroupsAdmin2Messages.en.joinedVia('Haven', null),
      'Joined through Haven',
    );
  });
  test('groupsAdmin2: Greenlandic klCase on a name and an address', () {
    expect(
      GroupsAdmin2Messages.kl.invitationSentTo('Aviaaja'),
      'Aviaaja-mut qaaqqusissut nassiunneqarpoq. Ilaasortanngorniarluni akuersissaaq.',
    );
    expect(
      GroupsAdmin2Messages.kl.sendInvitationTo('niels@example.dk'),
      'niels@example.dk-imut qaaqqusissut nassiuguk',
    );
  });
  test(
    'invitations: Greenlandic klCase, and a klPending key shown in Danish',
    () {
      expect(
        InvitationsMessages.kl.joinTitle('Aviaaja'),
        'Aviaaja-mut ilanngugit',
      );
      expect(
        InvitationsMessages.kl.joinTitle('Niels'),
        'Niels-imut ilanngugit',
      );
      expect(
        InvitationsMessages.kl.recommends('Niels'),
        'Niels-ip eqimattat makku inassutigai',
      );
      expect(
        InvitationsMessages.kl.invitingYou('Niels'),
        'Niels inviterer dig',
      );
    },
  );
  test('invitations.emailSent: a RichMsg with the address in it', () {
    final msg = InvitationsMessages.en.emailSent(
      const RichSpan.bold('a@b.dk'),
      'Haven',
    );
    expect(
      msg.plain,
      "We've sent an email to a@b.dk. Follow the link in it to choose a password and get into Haven.",
    );
    expect(msg.spans[1].bold, isTrue);
    expect(
      InvitationsMessages.da.invitedToGroup(const RichSpan.bold('Haven')).plain,
      'Du er blevet inviteret til gruppen Haven. Vil du acceptere invitationen?',
    );
  });
  test('groupsAdmin.groupChatDeleteFull: number formatted per language', () {
    expect(
      GroupsAdminMessages.da.groupChatDeleteFull(1234),
      'Gruppechatten har 1.234 beskeder. De bliver alle slettet for alle gruppens medlemmer og kan ikke hentes tilbage.',
    );
    expect(
      GroupsAdminMessages.en.groupChatDeleteFull(1),
      "The group chat has 1 message. It is deleted for every member of the group and can't be brought back.",
    );
    expect(
      GroupsAdminMessages.en.groupChatDeleteFull(1234),
      startsWith('The group chat has 1,234 messages. They are all'),
    );
  });
  test('groupsAdmin.deleteGroupWarning: the group name in bold', () {
    final msg = GroupsAdminMessages.en.deleteGroupWarning('Haven');
    expect(
      msg.plain,
      "This permanently deletes Haven — all posts, events, memberships and content will be gone. This can't be undone.",
    );
    expect(msg.spans[1].bold, isTrue);
    expect(
      GroupsAdminMessages.kl.switchToTitle('Offentlig'),
      'Offentlig-imut allanngortinniarpiuk?',
    );
  });
  test('groupsAdmin2.sendingTo and launchCreate.codeSentTo: RichMsg', () {
    expect(
      GroupsAdmin2Messages.da.sendingTo(const RichSpan.bold('3'), 10).plain,
      'Sendes til 3 af 10 undergrupper',
    );
    expect(
      GroupsAdmin2Messages.kl.sendingTo(const RichSpan.bold('3'), 10).plain,
      'Eqimattat ataaniittut 10-t ilaannut 3-nut nassiunneqassaaq',
    );
    expect(
      LaunchCreateMessages.en.codeSentTo(const RichSpan.bold('a@b.dk')).plain,
      "We've sent a code to a@b.dk.",
    );
  });
  test('illegalReport, lib, notificationMenu: lookups and nulls', () {
    expect(IllegalReportMessages.da.category('hate_speech'), 'Hadtale');
    expect(IllegalReportMessages.en.category('fraud'), 'Fraud');
    expect(
      IllegalReportMessages.en.reportedPost('Anna', 'Haven'),
      'Anna reported a post in Haven',
    );
    expect(
      LibMessages.da.deleteFailed('comment'),
      'Kommentaren kunne ikke slettes. Prøv igen.',
    );
    expect(
      LibMessages.en.hideFailed('post'),
      "Couldn't hide the post. Please try again.",
    );
    expect(NotificationMenuMessages.da.thisPost(null), 'Dette opslag');
    expect(NotificationMenuMessages.da.thisPost(''), 'Dette opslag');
    expect(NotificationMenuMessages.en.thisPost('Hej'), 'This post: “Hej”');
  });

  test('search.resultCount plurals', () {
    expect(SearchMessages.da.resultCount(0), '0 resultater');
    expect(SearchMessages.da.resultCount(1), '1 resultat');
    expect(SearchMessages.da.resultCount(2), '2 resultater');
    expect(SearchMessages.en.resultCount(1), '1 result');
    expect(SearchMessages.en.resultCount(2), '2 results');
    expect(SearchMessages.kl.resultCount(1), 'inerneq 1');
    expect(SearchMessages.kl.resultCount(2), 'inernerit 2');
  });
  test('search.scopedTo: Greenlandic klCase on a name and a number', () {
    expect(SearchMessages.da.scopedTo('Nuuk'), 'Søg i Nuuk');
    expect(SearchMessages.kl.scopedTo('Nuuk'), 'Nuuk-imi ujarlerit');
    expect(SearchMessages.kl.scopedTo('Anna'), 'Anna-mi ujarlerit');
    expect(
      SearchMessages.kl.scopedTo('Budget 2027'),
      'Budget 2027-mi ujarlerit',
    );
    expect(
      SearchMessages.kl.removeScope('Nuuk'),
      'Nuuk-imut killilersuineq peeruk',
    );
  });
  test('welcome.invitedBy (kl genitive)', () {
    expect(WelcomeMessages.da.invitedBy('Niels'), 'Niels inviterede dig');
    expect(WelcomeMessages.kl.invitedBy('Niels'), 'Niels-ip qaaqquaatit');
    expect(
      WelcomeMessages.kl.recommends('Aviaaja'),
      'Aviaaja-p eqimattat makku inassutigai',
    );
  });
  test('welcomePosts.welcomeHello with and without a first name', () {
    expect(
      WelcomePostsMessages.en.welcomeHello('Anna'),
      'Hi Anna - welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily.',
    );
    expect(
      WelcomePostsMessages.en.welcomeHello(null),
      'Hi and welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily.',
    );
    expect(
      WelcomePostsMessages.da.welcomeHello(''),
      'Hej og velkommen til Theta. Vi anbefaler at du udfylder din profil, så andre medlemmer nemmere kan genkende dig.',
    );
  });
  test(
    'recommended: klCase on a day count, klPending wiring, weight names',
    () {
      expect(
        RecommendedMessages.kl.lowerDormant('14'),
        'Ulluni 14-ini allagarsiussaqarnanilu oqaaseqaateqanngilaq.',
      );
      expect(
        RecommendedMessages.kl.lowerDormant('30'),
        'Ulluni 30-ni allagarsiussaqarnanilu oqaaseqaateqanngilaq.',
      );
      expect(
        RecommendedMessages.en.liftJoins('7'),
        'It has gained new members in the last 7 days.',
      );
      // liftKnown is klPending upstream: Greenlandic readers get the Danish.
      expect(
        RecommendedMessages.kl.liftKnown('50'),
        RecommendedMessages.da.liftKnown('50'),
      );
      expect(
        RecommendedMessages.da.weight('nearKommune'),
        'Tillæg for samme kommune',
      );
      expect(RecommendedMessages.en.weight('noSuchWeight'), isNull);
    },
  );
  test('settingsPrivacy.intro is a RichMsg with a link', () {
    final msg = SettingsPrivacyMessages.en.intro(
      (t) => RichSpan.link(t, '/privatlivspolitik'),
    );
    expect(
      msg.plain,
      "Read how we handle your information in Theta's privacy policy.",
    );
    expect(msg.spans[1].href, '/privatlivspolitik');
    expect(
      SettingsPrivacyMessages.kl.intro(RichSpan.text).plain,
      'Paasissutissat ilinnut tunngasut qanoq suliarisarnerivut Theta-p namminermut paasissutissat pillugit politikkiani atuakkit.',
    );
  });
  test('settingsAccount.nameHint (kl pending: Danish)', () {
    expect(
      SettingsAccountMessages.da.nameHint(RichSpan.text).plain,
      'Redigér dit visningsnavn på din profilside.',
    );
    expect(
      SettingsAccountMessages.kl.nameHint(RichSpan.text).plain,
      'Redigér dit visningsnavn på din profilside.',
    );
  });
  test('settingsNotifications.removeOverrideFor with and without a group', () {
    expect(
      SettingsNotificationsMessages.en.removeOverrideFor(null),
      'Remove setting for group',
    );
    expect(
      SettingsNotificationsMessages.da.removeOverrideFor('Haveklubben'),
      'Fjern indstilling for Haveklubben',
    );
    expect(
      SettingsNotificationsMessages.kl.removeOverrideFor(null),
      'Eqimattat: inissiiffik peeruk',
    );
    expect(SettingsNotificationsMessages.da.hourOption('07'), 'kl. 07:00');
  });
  test('staffVerdicts.state and closed', () {
    expect(StaffVerdictsMessages.da.state('staffHidden'), 'Skjult af Theta');
    expect(StaffVerdictsMessages.en.closed('dismissed'), 'Dismissed');
    expect(StaffVerdictsMessages.kl.state('hidden'), 'Skjult af gruppen');
  });
  test('tips: equally long lists, kl is the Danish', () {
    expect(TipsMessages.da.tips().length, 16);
    expect(TipsMessages.en.tips().length, TipsMessages.da.tips().length);
    expect(TipsMessages.kl.tips(), TipsMessages.da.tips());
  });
  test('verification: klCase endings', () {
    expect(
      VerificationMessages.kl.badgeTitle('DN'),
      'DN-imit uppernarsarneqarpoq',
    );
    expect(
      VerificationMessages.kl.andJoined('Haveklubben'),
      ' Haveklubben-imullu ilanngunneqarlutit',
    );
    expect(
      VerificationMessages.en.requiresTitle('DN'),
      'This group requires a DN membership',
    );
  });

  test('eventSignup.seatsLeft plurals and klNum', () {
    expect(EventSignupMessages.da.seatsLeft(0), '0 pladser tilbage');
    expect(EventSignupMessages.da.seatsLeft(1), '1 plads tilbage');
    expect(EventSignupMessages.da.seatsLeft(2), '2 pladser tilbage');
    expect(EventSignupMessages.en.seatsLeft(1), '1 place left');
    expect(EventSignupMessages.kl.seatsLeft(48), '48-t inissat nunngutaat');
    expect(EventSignupMessages.kl.seatsLeft(13), '13-it inissat nunngutaat');
  });
  test('eventAttendanceAdmin.preview plurals', () {
    expect(
      EventAttendanceAdminMessages.da.preview(1, 0, 2),
      '1 gyldig, 0 ugyldige, 2 dubletter',
    );
    expect(
      EventAttendanceAdminMessages.en.preview(2, 1, 1),
      '2 valid, 1 invalid, 1 duplicate',
    );
  });
  test('eventAttendanceAdmin.savedList', () {
    expect(
      EventAttendanceAdminMessages.da.savedList(3, 1, 0),
      'Listen er gemt: 3 tilføjet, 1 fjernet.',
    );
    expect(
      EventAttendanceAdminMessages.da.savedList(3, 1, 1),
      'Listen er gemt: 3 tilføjet, 1 fjernet, 1 anmodning godkendt automatisk.',
    );
    expect(
      EventAttendanceAdminMessages.en.savedList(0, 0, 2),
      'The list is saved: 0 added, 0 removed, 2 requests approved automatically.',
    );
  });
  test('eventAttendanceAdmin.declineTitle and klPending wiring', () {
    expect(
      EventAttendanceAdminMessages.da.declineTitle(1),
      'Afvis anmodningen',
    );
    expect(
      EventAttendanceAdminMessages.da.declineTitle(2),
      'Afvis 2 anmodninger',
    );
    expect(
      EventAttendanceAdminMessages.en.declineTitle(2),
      'Decline 2 requests',
    );
    // klPending: Greenlandic readers get the Danish text.
    expect(
      EventAttendanceAdminMessages.kl.declineTitle(2),
      'Afvis 2 anmodninger',
    );
  });
  test('eventAttendanceAdmin.inviteOffBody', () {
    expect(
      EventAttendanceAdminMessages.en.inviteOffBody(1),
      '1 pending request will be approved (as long as there are places; the rest become “interested”). Declined people stay declined.',
    );
  });
  test('events.alsoJoinGroup klCase', () {
    expect(
      EventsMessages.kl.alsoJoinGroup('Strikkeklubben'),
      'Aamma Strikkeklubben-imut ilaasortanngorit',
    );
    expect(
      EventsMessages.kl.alsoJoinGroup('Kajak'),
      'Aamma Kajak-imut ilaasortanngorit',
    );
    expect(
      EventsMessages.kl.alsoJoinGroup('Nuuk Kajak 2027'),
      'Aamma Nuuk Kajak 2027-mut ilaasortanngorit',
    );
    expect(
      EventsMessages.da.alsoJoinGroup('Kajak'),
      'Bliv også medlem af Kajak',
    );
  });
  test('events.discussionPosts', () {
    expect(EventsMessages.da.discussionPosts('1'), '· 1 opslag');
    expect(EventsMessages.en.discussionPosts('1'), '· 1 post');
    expect(EventsMessages.en.discussionPosts('1.234'), '· 1.234 posts');
    expect(EventsMessages.kl.discussionPosts('2'), '· allagarsiussat 2');
  });
  test('events.seats and eventAttendance.noteCount', () {
    expect(EventsMessages.kl.seats(3, 10), 'inissat 3 / 10');
    expect(EventAttendanceMessages.en.noteCount(12, 500), '12/500');
    expect(EventAttendanceMessages.da.noteLimit(500), 'Højst 500 tegn.');
  });
  test('eventFaq and eventOrganizers', () {
    expect(EventFaqMessages.en.answerOf(2), 'Answer to question 2');
    expect(EventFaqMessages.kl.questionOf(3), 'Apeqqut 3');
    expect(EventOrganizersMessages.en.addEditor('Ida'), 'Make Ida an editor');
  });
}
