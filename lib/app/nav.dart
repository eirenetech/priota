import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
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
    return IconButton(
      tooltip: 'Profil',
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
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log ud'),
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
