import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/util/format.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/invitations/models.dart';
import 'package:priota/l10n/theta/c_link_preview.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/ui/net_image.dart';

/// The invitation pages' column (upstream `InvitationShell`), for every
/// state of a page, so a loading page and the loaded one are one frame.
class InvitationShell extends StatelessWidget {
  const InvitationShell({
    super.key,
    required this.children,
    this.askLanguage = false,
  });

  final List<Widget> children;

  /// Offer the language question (signed-out sign-up pages only).
  final bool askLanguage;

  @override
  Widget build(BuildContext context) => AuthPage(
    back: '/feed',
    maxWidth: 420,
    actions: askLanguage ? const [LanguageMenuButton()] : null,
    children: [if (askLanguage) const LanguageQuestionCard(), ...children],
  );
}

/// A state that is a heading and a sentence: welcome, declined, a dead link.
class InvitationMessage extends StatelessWidget {
  const InvitationMessage({super.key, required this.heading, this.body});

  final Object? heading;
  final Object? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: msgText(
            heading,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        if (body != null) ...[
          gap12,
          msgText(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        gap24,
      ],
    );
  }
}

/// The group, as an invitation shows it (upstream `InvitationHero`): its
/// picture, "Du er blevet inviteret til {gruppe}", who invited, and what
/// the group says about itself.
class InvitationHero extends StatelessWidget {
  const InvitationHero({
    super.key,
    required this.name,
    this.coverUrl,
    this.inviter,
    this.descriptionHtml,
    this.icon,
    this.extra = const [],
  });

  final String name;
  final String? coverUrl;
  final Inviter? inviter;
  final String? descriptionHtml;

  /// In the picture's place (a chat's speech bubbles).
  final IconData? icon;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final theme = Theme.of(context);
    final description = descriptionHtml == null
        ? ''
        : stripHtml(descriptionHtml!).trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 64,
              child: coverUrl != null
                  ? NetImage(coverUrl)
                  : ColoredBox(
                      color: theme.colorScheme.primaryContainer,
                      child: Center(
                        child: icon != null
                            ? Icon(icon, size: 32)
                            : Text(
                                name.isEmpty ? '?' : name.characters.first,
                                style: theme.textTheme.headlineSmall,
                              ),
                      ),
                    ),
            ),
          ),
        ),
        gap16,
        Semantics(
          header: true,
          child: Text(
            '${t.youAreInvitedTo}\n$name',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        if (inviter != null) ...[
          gap8,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(t.invitedBy, style: theme.textTheme.bodySmall),
              const SizedBox(width: 6),
              UserAvatar(
                avatar: inviter!.avatar,
                name: inviter!.name,
                size: 18,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  inviter!.name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (description.isNotEmpty) ...[gap16, Text(description)],
        for (final w in extra) ...[gap12, w],
        gap24,
      ],
    );
  }
}

/// The two ways in for a guest: sign in and come back, or make an account.
class InvitationGuestActions extends StatelessWidget {
  const InvitationGuestActions({
    super.key,
    required this.signInHref,
    required this.signUpHref,
  });

  final String signInHref;
  final String signUpHref;

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label: t.signInToTheta,
          onPressed: () => context.push(signInHref),
        ),
        gap12,
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
          onPressed: () => context.push(signUpHref),
          child: Text(t.newToTheta),
        ),
      ],
    );
  }
}

/// The groups a personal link or the welcome recommends (upstream
/// `RecommendedGroups`). Signed in, each opens its group, where joining
/// (and an application's questions) is the group page's.
class RecommendedGroupsList extends StatelessWidget {
  const RecommendedGroupsList({
    super.key,
    required this.groups,
    required this.signedIn,
  });

  final List<RecommendedGroup> groups;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final tp = CLinkPreviewMessages.of(context);
    final t = InvitationsMessages.of(context);
    return Column(
      children: [
        for (final g in groups)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 40,
                child: g.coverImageUrl != null
                    ? NetImage(g.coverImageUrl)
                    : ColoredBox(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Center(
                          child: Text(
                            g.name.isEmpty ? '?' : g.name.characters.first,
                          ),
                        ),
                      ),
              ),
            ),
            title: Text(g.name, overflow: TextOverflow.ellipsis),
            subtitle: Text(switch (g.privacyLevel) {
              'private_group' => tp.privateGroup,
              'secret_group' => tp.secretGroup,
              _ => tp.publicGroup,
            }),
            trailing: signedIn
                ? (g.privacyLevel == 'public_group'
                      ? FilledButton(
                          onPressed: () =>
                              openGroup(context, g.slug, title: g.name),
                          child: Text(t.join),
                        )
                      : OutlinedButton(
                          onPressed: () =>
                              openGroup(context, g.slug, title: g.name),
                          child: Text(t.apply),
                        ))
                : null,
          ),
      ],
    );
  }
}
