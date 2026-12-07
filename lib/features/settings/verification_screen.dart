import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/settings/privacy_api.dart';
import 'package:priota/features/settings/privacy_models.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_mitid.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dm_invite.dart';
import 'package:priota/l10n/theta/settings_verification.dart';
import 'package:priota/l10n/theta/verification.dart';
import 'package:priota/l10n/theta/verification_explained.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/rich_content.dart' show openLink;
import 'package:priota/ui/states.dart';

const _here = '/indstillinger/verificering';

/// `/indstillinger/verificering`: MitID (or Theta) identity verification,
/// what is kept until the person is verified, memberships confirmed by an
/// organisation, and why we ask. MitID and the organisations' sign-ins run
/// on theta.dk in the browser; come back and refresh.
///
/// [query] carries the provider's answer on return: `verificeret`,
/// `verificeringsfejl`, `meldtInd`.
class VerificationSettingsScreen extends StatefulWidget {
  const VerificationSettingsScreen({super.key, this.query = const {}});

  final Map<String, String> query;

  @override
  State<VerificationSettingsScreen> createState() =>
      _VerificationSettingsScreenState();
}

class _VerificationSettingsScreenState
    extends State<VerificationSettingsScreen> {
  IdentityVerification? _identity;
  Object? _error;
  bool _removing = false;
  bool _removeFailed = false;
  bool _withdrawing = false;
  bool _withdrawFailed = false;
  bool _retriedHeld = false;
  final _memberships = GlobalKey<_MembershipsCardState>();
  late bool _showArrival =
      widget.query.containsKey('verificeret') ||
      widget.query.containsKey('verificeringsfejl');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final api = AppScope.api(context);
    try {
      final identity = await api.identityVerification();
      if (!mounted) return;
      setState(() => _identity = identity);
      // Verified, and something is still kept: the first run was
      // interrupted. Run it once.
      if (identity.isVerified && identity.hasHeld && !_retriedHeld) {
        _retriedHeld = true;
        api.completeHeld().then((_) => _load(), onError: (_) {});
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _refresh() async {
    await Future.wait([
      _load(),
      if (_memberships.currentState != null) _memberships.currentState!.load(),
    ]);
  }

  Future<void> _remove() async {
    final t = SettingsVerificationMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.removeConfirmTitle,
      body: t.removeConfirmBody,
      confirmLabel: t.remove,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final auth = AppScope.read(context);
    setState(() {
      _removing = true;
      _removeFailed = false;
    });
    try {
      await auth.api.removeIdentityVerification();
      await auth.refreshMe();
      await _load();
    } catch (_) {
      if (mounted) setState(() => _removeFailed = true);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  Future<void> _withdraw(Future<void> Function() call) async {
    setState(() {
      _withdrawing = true;
      _withdrawFailed = false;
    });
    try {
      await call();
    } catch (_) {
      if (mounted) setState(() => _withdrawFailed = true);
    }
    if (mounted) {
      setState(() => _withdrawing = false);
      await _load();
    }
  }

  void _openMitid() {
    final me = AppScope.read(context).me;
    openLink(mitidHref(me == null ? _here : '/profil/${me.id}?mitid=verified'));
  }

  @override
  Widget build(BuildContext context) {
    final identity = _identity;
    return SettingsScaffold(
      section: SettingsSection.verification,
      actions: [DesktopRefreshButton(onPressed: _refresh)],
      body: identity == null
          ? (_error != null
                ? ErrorView(error: _error!, onRetry: _load)
                : const LoadingView())
          : SettingsList(
              onRefresh: _refresh,
              children: [
                if (_showArrival)
                  _ArrivalNotice(
                    query: widget.query,
                    onDismiss: () => setState(() => _showArrival = false),
                  ),
                _identityCard(context, identity),
                if (identity.hasHeld) _heldCard(context, identity),
                if (identity.requiredFrom != null &&
                    !identity.isVerified &&
                    identity.mitIdVerifiedAt == null &&
                    identity.thetaVerifiedAt == null)
                  _meetingCard(context),
                _MembershipsCard(key: _memberships),
                _explainedCards(context),
              ],
            ),
    );
  }

  String _day(DateTime d) =>
      DateFormat.yMMMMd(appLocaleOf(context).intlTag).format(d);

  Widget _mitidButton(BuildContext context) {
    final t = CMitidMessages.of(context);
    final app = SettingsAppMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // MitID's own colours (upstream `MitidButton`).
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0060E6),
            foregroundColor: Colors.white,
            minimumSize: const Size(220, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          onPressed: _openMitid,
          icon: const Icon(Icons.open_in_new, size: 18),
          // "MitID" is a name, not UI text.
          label: Text('MitID · ${t.verify}'),
        ),
        const SizedBox(height: 8),
        Text(
          app.verifOpensInBrowser,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _status(
    BuildContext context, {
    required bool ok,
    required String title,
    required String body,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ok ? scheme.primaryContainer : scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle : Icons.shield_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _identityCard(BuildContext context, IdentityVerification v) {
    final t = SettingsVerificationMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final mitid = v.mitIdVerifiedAt;
    final theta = v.thetaVerifiedAt;

    if (mitid != null) {
      return SettingsCard(
        heading: t.mitidHeading,
        children: [
          _status(
            context,
            ok: true,
            title: t.verified,
            body: '${t.confirmedWithMitid} · ${_day(mitid)}',
          ),
          const SizedBox(height: 12),
          Text(t.badgeExplained, style: muted),
          const Divider(height: 32),
          Text(t.removeExplained, style: muted),
          if (_removeFailed) SettingsAlert(t.removeFailed),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _removing ? null : _remove,
              child: Text(_removing ? t.removing : t.remove),
            ),
          ),
        ],
      );
    }
    if (theta != null) {
      return SettingsCard(
        heading: t.mitidHeading,
        children: [
          _status(
            context,
            ok: true,
            title: tg.verifiedByTheta,
            body: tg.confirmedByTheta(_day(theta)),
          ),
          const SizedBox(height: 12),
          Text(tg.byThetaExplained, style: muted),
          const SizedBox(height: 12),
          _mitidButton(context),
        ],
      );
    }
    final requiredFrom = v.requiredFrom == null
        ? null
        : DateTime.tryParse('${v.requiredFrom}T00:00:00Z');
    return SettingsCard(
      heading: t.mitidHeading,
      children: [
        _status(
          context,
          ok: false,
          title: t.notVerified,
          body: v.enforced
              ? tg.enforcedBody
              : requiredFrom != null
              ? tg.announcedBody(
                  DateFormat.yMMMMd(
                    appLocaleOf(context).intlTag,
                  ).format(requiredFrom.toUtc()),
                )
              : t.notVerifiedHint,
        ),
        const SizedBox(height: 12),
        Text(t.intro, style: muted),
        const SizedBox(height: 12),
        _mitidButton(context),
      ],
    );
  }

  Widget _heldCard(BuildContext context, IdentityVerification v) {
    final tg = VerificationGateMessages.of(context);
    final ti = DmInviteMessages.of(context);
    final api = AppScope.api(context);
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    Widget row(
      String label,
      String tooltip,
      VoidCallback onWithdraw, {
      VoidCallback? onTap,
    }) => ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label),
      onTap: onTap,
      trailing: Tooltip(
        message: tooltip,
        child: TextButton(
          onPressed: _withdrawing ? null : onWithdraw,
          child: Text(tg.withdraw),
        ),
      ),
    );
    return SettingsCard(
      heading: tg.heldHeading,
      children: [
        if (_withdrawFailed) ...[
          SettingsAlert(tg.withdrawFailed),
          const SizedBox(height: 8),
        ],
        if (v.heldJoins.isNotEmpty) ...[
          Text(tg.heldJoinsIntro, style: muted),
          for (final g in v.heldJoins)
            row(
              g.name,
              tg.withdrawJoin(g.name),
              () => _withdraw(() => api.withdrawHeldJoin(g.slug)),
              onTap: () => openGroup(context, g.slug),
            ),
        ],
        if (v.heldConversationJoins.isNotEmpty) ...[
          Text(ti.heldConversationsIntro, style: muted),
          for (final c in v.heldConversationJoins)
            row(
              c.name ?? ti.aGroupChat,
              ti.withdrawConversation(c.name ?? ti.aGroupChat),
              () => _withdraw(() => api.withdrawHeldConversationJoin(c.id)),
            ),
        ],
        if (v.heldGroupCreations.isNotEmpty) ...[
          Text(tg.heldGroupsIntro, style: muted),
          for (final g in v.heldGroupCreations)
            row(
              g.groupName,
              tg.withdrawGroup(g.groupName),
              () => _withdraw(() => api.withdrawHeldGroupCreation(g.id)),
            ),
        ],
      ],
    );
  }

  /// The meeting with Theta for somebody without MitID: its form is on the
  /// web (not ported).
  Widget _meetingCard(BuildContext context) {
    final tg = VerificationGateMessages.of(context);
    final app = SettingsAppMessages.of(context);
    return SettingsCard(
      heading: tg.meetingHeading,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => openLink(_here),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(app.openOnWeb),
          ),
        ),
      ],
    );
  }

  Widget _explainedCards(BuildContext context) {
    final te = VerificationExplainedMessages.of(context);
    final theme = Theme.of(context);
    Widget points(List<(String, String)> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (title, body) in items)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return Column(
      children: [
        SettingsCard(
          heading: te.whyHeading,
          intro: te.whyIntro,
          children: [
            points([
              (te.why1Title, te.why1Body),
              (te.why2Title, te.why2Body),
              (te.why3Title, te.why3Body),
              (te.why4Title, te.why4Body),
            ]),
          ],
        ),
        const SizedBox(height: 16),
        SettingsCard(
          heading: te.dataHeading,
          children: [
            points([
              (te.data1Title, te.data1Body),
              (te.data2Title, te.data2Body),
              (te.data3Title, te.data3Body),
              (te.data4Title, te.data4Body),
              (te.data5Title, te.data5Body),
              (te.data6Title, te.data6Body),
            ]),
          ],
        ),
      ],
    );
  }
}

/// Back from a provider (upstream `VerificationReturnNotice`): "Du er nu
/// verificeret som DN-medlem og meldt ind i …", or why it failed.
class _ArrivalNotice extends StatelessWidget {
  const _ArrivalNotice({required this.query, required this.onDismiss});

  final Map<String, String> query;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = VerificationMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final slug = query['verificeret'];
    final reason = query['verificeringsfejl'];

    Widget box(String text, {required bool ok}) => Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: ok ? scheme.primaryContainer : scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Semantics(liveRegion: true, child: Text(text))),
          IconButton(
            tooltip: t.dismiss,
            icon: const Icon(Icons.close),
            onPressed: onDismiss,
          ),
        ],
      ),
    );

    if (slug == null) {
      return box(
        reason == 'afbrudt'
            ? t.failedCancelled
            : reason == 'optaget'
            ? t.failedTaken
            : t.failedOther,
        ok: false,
      );
    }
    final joined = (query['meldtInd'] ?? '')
        .split(',')
        .map(int.tryParse)
        .whereType<int>()
        .where((n) => n > 0)
        .toList();
    return FutureBuilder<List<MembershipVerification>>(
      future: AppScope.api(context).myVerifications(),
      builder: (context, snap) {
        final mine = snap.data
            ?.where((v) => v.provider.slug == slug)
            .firstOrNull;
        if (mine == null) return const SizedBox.shrink();
        final groups = [
          for (final id in joined)
            ?mine.groups.where((g) => g.id == id).firstOrNull?.name,
        ];
        final text =
            '${t.verifiedAs(mine.provider.shortName)}'
            '${groups.isEmpty ? '' : t.andJoined(_and(groups, t.and))}.';
        return box(text, ok: true);
      },
    );
  }
}

String _and(List<String> names, String and) => names.length <= 1
    ? names.join()
    : '${names.sublist(0, names.length - 1).join(', ')} $and ${names.last}';

/// Memberships confirmed by an organisation (upstream `MembershipSettings`):
/// nothing at all on an instance with no providers.
class _MembershipsCard extends StatefulWidget {
  const _MembershipsCard({super.key});

  @override
  State<_MembershipsCard> createState() => _MembershipsCardState();
}

class _MembershipsCardState extends State<_MembershipsCard> {
  List<VerificationProvider> _providers = const [];
  List<MembershipVerification>? _mine;
  bool _loadFailed = false;
  bool _removeFailed = false;
  bool _removing = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final api = AppScope.api(context);
    try {
      final providers = await api.verificationProviders();
      if (!mounted) return;
      setState(() => _providers = providers);
      if (providers.isEmpty) return;
      final mine = await api.myVerifications();
      if (mounted) {
        setState(() {
          _mine = mine;
          _loadFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _remove(MembershipVerification v) async {
    final t = VerificationMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: t.removeConfirmTitle(v.provider.name),
      body: t.removeConfirmBody,
      confirmLabel: t.remove,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _removing = true;
      _removeFailed = false;
    });
    try {
      await AppScope.api(context).removeMembershipVerification(v.provider.slug);
      await load();
    } catch (_) {
      if (mounted) setState(() => _removeFailed = true);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_providers.isEmpty) return const SizedBox.shrink();
    final t = VerificationMessages.of(context);
    final tc = CommonMessages.of(context);
    final app = SettingsAppMessages.of(context);
    final theme = Theme.of(context);
    final tag = appLocaleOf(context).intlTag;
    final confirmed = _mine ?? const <MembershipVerification>[];
    // Only once the person's own list is in: before that every provider
    // would look unconfirmed.
    final others = _mine == null
        ? const <VerificationProvider>[]
        : _providers
              .where((p) => !confirmed.any((v) => v.provider.slug == p.slug))
              .toList();
    return SettingsCard(
      heading: t.sectionHeading,
      intro: t.sectionIntro,
      children: [
        if (_loadFailed) ...[
          SettingsAlert(t.loadFailed),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: load, child: Text(tc.tryAgain)),
          ),
        ],
        for (final v in confirmed)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.provider.name,
                          style: theme.textTheme.titleSmall,
                        ),
                        if (v.badge != null)
                          Chip(
                            avatar: const Icon(Icons.verified, size: 16),
                            label: Text(v.badge!),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (v.verifiedAt != null)
                          Text(
                            t.verifiedOn(
                              DateFormat.yMMMd(tag).format(v.verifiedAt!),
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                        if (v.groups.isNotEmpty)
                          Text(
                            t.memberOf(
                              _and([for (final g in v.groups) g.name], t.and),
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _removing ? null : () => _remove(v),
                    child: Text(t.remove),
                  ),
                ],
              ),
            ),
          ),
        if (_removeFailed) SettingsAlert(t.removeFailed),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in others)
                OutlinedButton.icon(
                  onPressed: () =>
                      openLink(verificationStartHref(p.slug, _here)),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(p.verifyLabel),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(app.verifOpensInBrowser, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}
