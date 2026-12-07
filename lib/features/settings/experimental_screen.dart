import 'package:material_ui/material_ui.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/settings/models.dart';
import 'package:priota/features/settings/settings_api.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings.dart';
import 'package:priota/ui/states.dart';

/// `/indstillinger/eksperimentelt` (upstream `EksperimenteltPage`): a card
/// for each experiment a site admin granted this person (`me.experiments`),
/// switched on by the person (`PUT /me/experiments/{feature}`), on every
/// device (`me.enabledExperiments`).
///
/// Channel mode is left out, as in Theta's app: its screens are native there
/// (and here) and would not follow the switch.
class ExperimentalScreen extends StatefulWidget {
  const ExperimentalScreen({super.key});

  @override
  State<ExperimentalScreen> createState() => _ExperimentalScreenState();
}

class _ExperimentalScreenState extends State<ExperimentalScreen> {
  final _pending = <String>{};
  final _failed = <String>{};

  Future<void> _set(String feature, bool enabled) async {
    final auth = AppScope.read(context);
    setState(() {
      _pending.add(feature);
      _failed.remove(feature);
    });
    try {
      await auth.api.setExperiment(feature, enabled);
    } catch (_) {
      if (mounted) setState(() => _failed.add(feature));
    }
    // Shows the server's answer: it flips once `/me` has been read again.
    await auth.refreshMe();
    if (mounted) setState(() => _pending.remove(feature));
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsMessages.of(context);
    final a = SettingsAppMessages.of(context);
    final tc = CommonMessages.of(context);
    final me = AppScope.of(context).me;
    if (me == null) {
      return const SettingsScaffold(
        section: SettingsSection.experimental,
        body: LoadingView(),
      );
    }
    final granted = me.experiments.toSet();
    final active = me.enabledExperiments.toSet();

    Widget card(
      String feature, {
      required String heading,
      required String intro,
      required String toggle,
      String? scope,
    }) => SettingsCard(
      heading: heading,
      intro: intro,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(toggle),
          subtitle: scope == null ? null : Text(scope),
          value: active.contains(feature),
          onChanged: _pending.contains(feature)
              ? null
              : (v) => _set(feature, v ?? false),
        ),
        if (_failed.contains(feature))
          SettingsAlert(tc.somethingWentWrongTryAgain),
      ],
    );

    final hasCards = granted.contains('news') || granted.contains('calls');
    return SettingsScaffold(
      section: SettingsSection.experimental,
      body: SettingsList(
        onRefresh: AppScope.read(context).refreshMe,
        children: [
          Text(t.experimentalIntro),
          if (granted.contains('news'))
            card(
              'news',
              heading: t.newsExperimentHeading,
              intro: t.newsExperimentIntro,
              toggle: t.newsExperimentToggle,
              scope: t.newsExperimentScope,
            ),
          if (granted.contains('calls'))
            card(
              'calls',
              heading: a.experimentCallsTitle,
              intro: a.experimentCallsIntro,
              toggle: a.experimentCallsTitle,
            ),
          if (!hasCards) Text(t.experimentalNone),
        ],
      ),
    );
  }
}
