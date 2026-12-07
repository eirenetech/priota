import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/theta/c_site_header.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/ui/net_image.dart';

/// Pushes `/opslag/{id}`; [initial] shows at once while the full post loads.
Future<void> openPost(BuildContext context, int postId, {PostCard? initial}) =>
    context.push('/opslag/$postId', extra: initial);

/// Pushes `/grupper/{ref}` (id or slug).
Future<void> openGroup(BuildContext context, String ref, {String? title}) =>
    context.push('/grupper/${Uri.encodeComponent(ref)}');

/// The signed-in user's avatar in each tab's app bar; opens a sheet with
/// their name and "Log ud".
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final me = auth.me;
    final m = CSiteHeaderMessages.of(context);
    final common = CommonMessages.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: common.search,
          icon: const Icon(Icons.search),
          onPressed: () => context.push('/soeg'),
        ),
        _accountButton(context, auth, me, m, common),
      ],
    );
  }

  Widget _accountButton(
    BuildContext context,
    AuthController auth,
    Me? me,
    CSiteHeaderMessages m,
    CommonMessages common,
  ) {
    return IconButton(
      tooltip: m.accountMenu,
      icon: UserAvatar(avatar: me?.avatar, name: me?.name, size: 30),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (sheet) => SafeArea(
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
              if (me != null)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(m.myProfile),
                  onTap: () {
                    Navigator.pop(sheet);
                    context.push('/profil/${me.id}');
                  },
                ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(m.settings),
                onTap: () {
                  Navigator.pop(sheet);
                  context.push('/indstillinger');
                },
              ),
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(m.events),
                onTap: () {
                  Navigator.pop(sheet);
                  context.push('/begivenheder');
                },
              ),
              ListTile(
                leading: const Icon(Icons.feedback_outlined),
                title: Text(m.giveFeedback),
                onTap: () {
                  Navigator.pop(sheet);
                  context.push('/feedback');
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(m.aboutTheta),
                onTap: () {
                  Navigator.pop(sheet);
                  context.push('/om');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(common.signOut),
                onTap: () {
                  Navigator.pop(sheet);
                  auth.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
