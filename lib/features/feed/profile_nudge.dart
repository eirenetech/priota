// The profile-completion card at the top of the feed (upstream
// ProfileCompletionNudge): shown while the name or picture is missing, or the
// reader is not verified; dismissed for good with its X.

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/l10n/theta/c_profile.dart';
import 'package:priota/l10n/theta/welcome_posts.dart';
import 'package:priota/ui/skin_parts.dart';

const _dismissedKey = 'profile_card_dismissed';

/// Upstream `isLetterAvatarUrl`: no picture, or the generated letter one.
bool isLetterAvatarUrl(String? url) =>
    url == null || url.isEmpty || RegExp(r'letter[-_]avatar').hasMatch(url);

/// `name`, `avatar` and `bio`, for what the profile lacks.
List<String> profileGaps(Json profile) {
  String s(Object? v) => v is String ? v.trim() : '';
  final avatar = profile['avatar'];
  return [
    if (s(profile['firstName']).isEmpty || s(profile['lastName']).isEmpty)
      'name',
    if (isLetterAvatarUrl(avatar is Json ? avatar['large'] as String? : null))
      'avatar',
    if (s(profile['bioText']).isEmpty) 'bio',
  ];
}

class ProfileNudge extends StatefulWidget {
  const ProfileNudge({super.key});

  @override
  State<ProfileNudge> createState() => _ProfileNudgeState();
}

class _ProfileNudgeState extends State<ProfileNudge> {
  bool _dismissed = true;
  Json? _profile;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final dismissed = prefs.getBool(_dismissedKey) ?? false;
    setState(() => _dismissed = dismissed);
    final me = AppScope.read(context).me;
    if (dismissed || me == null) return;
    try {
      final p = await AppScope.api(context).fetchUserProfile(me.id);
      if (mounted) setState(() => _profile = p);
    } on ApiException {
      // No card.
    }
  }

  Future<void> _dismiss() async {
    setState(() => _dismissed = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissedKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final me = AppScope.of(context).me;
    if (_dismissed || profile == null || me == null) {
      return const SizedBox.shrink();
    }
    final gaps = profileGaps(profile);
    final verification = me.raw['verification'];
    final verified =
        profile['mitIdVerifiedAt'] != null ||
        profile['thetaVerifiedAt'] != null ||
        (verification is Json && verification['isVerified'] == true);
    if (!gaps.contains('name') && !gaps.contains('avatar') && verified) {
      return const SizedBox.shrink();
    }
    final m = CProfileMessages.of(context);
    final w = WelcomePostsMessages.of(context);
    final theme = Theme.of(context);
    final noPhoto = gaps.contains('avatar');
    final noBio = gaps.contains('bio');
    final ask = noPhoto && noBio
        ? w.profileAddBoth
        : noPhoto
        ? w.profileAddPhoto
        : noBio
        ? w.profileAddBio
        : null;
    return SkinCard(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      skinMargin: skinListInset(context).copyWith(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.nudgeTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(m.nudgeIntro),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: m.hideNudge,
                  icon: const Icon(Icons.close),
                  onPressed: _dismiss,
                ),
              ],
            ),
            if (ask != null) ...[const SizedBox(height: 8), Text(ask)],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: () => context.push('/profil/${me.id}?rediger=1'),
                child: Text(w.editProfile),
              ),
            ),
            if (!verified)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.verified_user_outlined),
                title: Text(w.mitidTitle),
                subtitle: Text(w.mitidBody),
                onTap: () => context.push('/indstillinger/verificering'),
              ),
          ],
        ),
      ),
    );
  }
}
