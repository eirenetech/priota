import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/studio/studio_chrome.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/theta/c_site_header.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/ui/net_image.dart';

const homeTabPaths = ['/feed', '/grupper', '/beskeder', '/notifikationer'];

/// Goes back through the app router, including across nested navigators.
/// A directly opened page returns to [fallback].
BackButton? routeBackButton(BuildContext context, String fallback) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return null;
  return BackButton(
    onPressed: () {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(fallback);
      }
    },
  );
}

/// Pushes `/opslag/{id}`; [initial] shows at once while the full post loads.
Future<void> openPost(BuildContext context, int postId, {PostCard? initial}) =>
    context.push('/opslag/$postId', extra: initial);

/// Pushes `/grupper/{ref}` (id or slug).
Future<void> openGroup(BuildContext context, String ref, {String? title}) =>
    context.push('/grupper/${Uri.encodeComponent(ref)}');

/// The signed-in user's avatar in each tab's app bar, with a search button;
/// the avatar opens the account menu ([AccountMenuButton]).
///
/// Inside the studio shell of the glass and paper skins, whose top bar has
/// search and the account menu already, it shows nothing ([StudioChrome]).
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (StudioChrome.of(context)) return const SizedBox.shrink();
    final common = CommonMessages.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: common.search,
          icon: const Icon(Icons.search),
          onPressed: () => context.push('/soeg'),
        ),
        const AccountMenuButton(),
      ],
    );
  }
}

/// The signed-in user's avatar; opens their name, the account's pages and
/// "Log ud" (and Udseende, where skins are chosen): a bottom sheet in
/// Klassisk, a menu under the avatar in the glass and paper skins.
class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final me = auth.me;
    final m = CSiteHeaderMessages.of(context);
    final common = CommonMessages.of(context);
    final skin = context.skin;
    final entries = <(IconData, String, VoidCallback)>[
      if (me != null)
        (
          Icons.person_outline,
          m.myProfile,
          () => context.push('/profil/${me.id}'),
        ),
      (
        Icons.settings_outlined,
        m.settings,
        () => context.push('/indstillinger'),
      ),
      (
        Icons.palette_outlined,
        SettingsMessages.of(context).appearanceHeading,
        () => context.push('/indstillinger/udseende'),
      ),
      (Icons.event_outlined, m.events, () => context.push('/begivenheder')),
      (
        Icons.feedback_outlined,
        m.giveFeedback,
        () => context.push('/feedback'),
      ),
      (Icons.info_outline, m.aboutTheta, () => context.push('/om')),
      (Icons.logout, common.signOut, auth.logout),
    ];

    if (skin.isClassic) {
      return IconButton(
        tooltip: m.accountMenu,
        icon: UserAvatar(avatar: me?.avatar, name: me?.name, size: size),
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          // Seven entries are taller than the sheet's usual 9/16 of a short
          // window: let it grow, and scroll when even that is too little.
          isScrollControlled: true,
          builder: (sheet) => SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: UserAvatar(
                      avatar: me?.avatar,
                      name: me?.name,
                      size: 44,
                    ),
                    title: Text(me?.name ?? ''),
                    subtitle: Text(me?.email ?? ''),
                  ),
                  const Divider(),
                  for (final (icon, label, action) in entries)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(label),
                      onTap: () {
                        Navigator.pop(sheet);
                        action();
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final p = skin.palette;
    return PopupMenuButton<VoidCallback>(
      tooltip: m.accountMenu,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem<VoidCallback>(
          enabled: false,
          child: Row(
            children: [
              UserAvatar(avatar: me?.avatar, name: me?.name, size: 36),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      me?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      me?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        for (final (icon, label, action) in entries)
          PopupMenuItem<VoidCallback>(
            value: action,
            child: Row(
              children: [
                Icon(icon, size: 19, color: p.muted),
                const SizedBox(width: 10),
                Flexible(child: Text(label)),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: skin.isPaper ? p.line : p.accent.withValues(alpha: .55),
              width: skin.isPaper ? 1.8 : 1.2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(1.5),
            child: UserAvatar(avatar: me?.avatar, name: me?.name, size: size),
          ),
        ),
      ),
    );
  }
}
