// Priota-only texts for the messages area (Beskeder, Ny besked, Om samtalen,
// gruppechat). Theta's own texts come from lib/l10n/theta/ (dms, dmsBubble,
// dmsCompose, dmsMenu, dmsReport, dmInvite, …); only what Theta has no
// imported text for lives here.
//
// Each text is one getter or method: `_t(da, en)` or `_t(da, en, kl)`.
// Without `kl` the Danish text is shown in Greenlandic, as Theta does for
// unreviewed keys.
//
// The call lines come from Theta's calls experiment
// (next-app/experiments/calls/messages.ts, AGPL-3.0, © Os & Data FMBA), which
// the i18n import does not cover: Priota does not place calls, but a call
// in the history must still read right.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class MessagesAppMessages {
  const MessagesAppMessages._(this.locale);

  final AppLocale locale;

  static const da = MessagesAppMessages._(AppLocale.da);
  static const en = MessagesAppMessages._(AppLocale.en);
  static const kl = MessagesAppMessages._(AppLocale.kl);

  static MessagesAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static MessagesAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  String _t(String da, String en, [String? kl]) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl ?? da,
  };

  // ---- composer ----

  /// Under the composer on a desktop (SubmitOnEnter).
  String get enterSends => _t(
    'Enter sender · Shift+Enter giver ny linje',
    'Enter sends · Shift+Enter for a new line',
  );

  String get loadingSentMessage => _t(
    'Beskeden er sendt. Åbner samtalen…',
    'Message sent. Opening the conversation…',
    'Oqariartuut nassiunneqarpoq. Oqaloqatigiinneq aaneqarpoq…',
  );

  String get sentThreadUnavailable => _t(
    'Beskeden er sendt, men samtalen kunne ikke hentes endnu.',
    'Message sent, but the conversation could not be loaded yet.',
    'Oqariartuut nassiunneqarpoq. Oqaloqatigiinneq aaneqarsinnaanngilaq.',
  );

  /// The thread's ⋮ on a message: copy its words.
  String get copyText => _t('Kopiér tekst', 'Copy text');

  /// Who reacted, with what (`GET /messages/{id}/reactions`).
  String get whoReacted => _t('Reaktioner', 'Reactions');

  // ---- calls (from the calls experiment; Priota places no calls) ----

  String _daMedia(String media) =>
      media == 'video' ? 'videoopkald' : 'taleopkald';
  String _enMedia(String media) =>
      media == 'video' ? 'video call' : 'voice call';
  String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  String callOutgoing(String media) =>
      _t('Udgående ${_daMedia(media)}', _cap('outgoing ${_enMedia(media)}'));
  String callIncoming(String media) =>
      _t('Indgående ${_daMedia(media)}', _cap('incoming ${_enMedia(media)}'));
  String callUnanswered(String media) =>
      _t('Ubesvaret ${_daMedia(media)}', _cap('unanswered ${_enMedia(media)}'));
  String callMissed(String media) =>
      _t('Mistet ${_daMedia(media)}', _cap('missed ${_enMedia(media)}'));
  String callYouDeclined(String media) => _t(
    'Du afviste et ${_daMedia(media)}',
    'You declined a ${_enMedia(media)}',
  );
  String get callGroupEnded =>
      _t('Gruppeopkaldet er slut', 'The group call is over');
  String get callYouStarted =>
      _t('Du startede et opkald', 'You started a call');
  String callSomeoneStarted(String name) =>
      _t('$name startede et opkald', '$name started a call');
  String get missedCallPreview => _t('📞 Mistet opkald', '📞 Missed call');
  String get unansweredCallPreview =>
      _t('📞 Ubesvaret opkald', '📞 Unanswered call');

  /// Under a call line: Priota cannot join or place calls.
  String get callsOnWeb => _t(
    'Opkald kan kun besvares på theta.dk eller i Thetas app.',
    'Calls can only be answered on theta.dk or in Theta\'s app.',
  );

  // ---- gruppechat (/gruppe-kanal) ----

  String get noGroups => _t(
    'Du er ikke medlem af nogen grupper endnu.',
    'You are not a member of any groups yet.',
  );

  String get groupHasNoChat => _t(
    'Gruppen har ingen chat. En administrator kan slå den til.',
    'The group has no chat. An admin can turn it on.',
  );

  String get notAMember => _t(
    'Kun gruppens medlemmer kan se gruppens chat.',
    'Only the group\'s members can see its chat.',
  );
}
