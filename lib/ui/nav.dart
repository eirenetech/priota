import 'package:flutter/material.dart';

import '../api/models.dart';
import '../auth/auth_controller.dart';
import '../widgets/net_image.dart';
import 'group_screen.dart';
import 'post_screen.dart';

Future<void> openPost(BuildContext context, int postId, {PostCard? initial}) =>
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PostScreen(postId: postId, initial: initial),
      ),
    );

Future<void> openGroup(BuildContext context, String ref, {String? title}) =>
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GroupScreen(groupRef: ref, title: title),
      ),
    );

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
