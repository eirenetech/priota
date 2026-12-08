import 'package:material_ui/material_ui.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/features/settings/settings_api.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/features/settings/skin_picker.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/settings.dart';
import 'package:priota/ui/net_image.dart';

const themeValues = ['light', 'dark', 'system'];
const textSizes = ['small', 'normal', 'large', 'larger'];

/// `/indstillinger/udseende`: Priota's skin (this device only, above the
/// rest), then theme, text size, bold text, high contrast and language
/// (upstream `UdseendePage`).
///
/// Each choice is written to the account (`PATCH /me`), which every device
/// adopts; a write that fails is put back and the card says so. Priota does
/// not apply theme, size, bold or contrast to its own look yet
/// (docs/dev/requests/settings.md).
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  /// The choices on screen; null means "as the account says".
  String? _theme;
  String? _textSize;
  bool? _boldText;
  bool? _highContrast;

  /// Which setting's account write failed, if one did.
  String? _failed;

  Future<void> _choose(String key, Object value) async {
    final auth = AppScope.read(context);
    final me = auth.me;
    final previous = switch (key) {
      'theme' => _theme,
      'textSize' => _textSize,
      'boldText' => _boldText,
      _ => _highContrast,
    };
    setState(() {
      _failed = null;
      _set(key, value);
    });
    // `key in me`: a server older than the field would refuse it. The theme
    // is always written: `me` may be stale after a quick tap away and back.
    if (me == null || (key != 'theme' && !me.raw.containsKey(key))) return;
    try {
      await auth.api.updateMe({key: value});
      await auth.refreshMe();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _set(key, previous);
        _failed = key;
      });
    }
  }

  void _set(String key, Object? value) {
    switch (key) {
      case 'theme':
        _theme = value as String?;
      case 'textSize':
        _textSize = value as String?;
      case 'boldText':
        _boldText = value as bool?;
      default:
        _highContrast = value as bool?;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsMessages.of(context);
    final tc = CommonMessages.of(context);
    final me = AppScope.of(context).me;
    final theme = _theme ?? me?.theme ?? 'system';
    final size = _textSize ?? me?.textSize ?? 'normal';
    final bold = _boldText ?? me?.boldText ?? false;
    final contrast = _highContrast ?? me?.highContrast ?? false;
    Widget? notSaved(String key) =>
        _failed == key ? SettingsAlert(tc.somethingWentWrongTryAgain) : null;

    return SettingsScaffold(
      section: SettingsSection.appearance,
      body: SettingsList(
        children: [
          // Priota's skins, chosen on this device (lib/theme/).
          const SkinPickerCard(),
          SettingsCard(
            heading: t.themeHeading,
            intro: t.themeIntro,
            children: [
              _Choice(
                values: themeValues,
                labels: [t.themeLight, t.themeDark, t.themeSystem],
                value: theme,
                onChanged: (v) => _choose('theme', v),
              ),
              ?notSaved('theme'),
            ],
          ),
          SettingsCard(
            heading: t.textSizeHeading,
            intro: t.textSizeIntro,
            children: [
              _Choice(
                values: textSizes,
                labels: [
                  t.textSizeSmall,
                  t.textSizeNormal,
                  t.textSizeLarge,
                  t.textSizeLarger,
                ],
                value: size,
                onChanged: (v) => _choose('textSize', v),
              ),
              ?notSaved('textSize'),
            ],
          ),
          SettingsCard(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.boldTextHeading),
                subtitle: Text(t.boldTextIntro),
                value: bold,
                onChanged: (v) => _choose('boldText', v),
              ),
              ?notSaved('boldText'),
            ],
          ),
          SettingsCard(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.highContrastHeading),
                subtitle: Text(t.highContrastIntro),
                value: contrast,
                onChanged: (v) => _choose('highContrast', v),
              ),
              ?notSaved('highContrast'),
            ],
          ),
          const _LanguageCard(),
          const _Sample(),
        ],
      ),
    );
  }
}

/// A row of choices, one picked (upstream `Segmented radio wrap`).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.values,
    required this.labels,
    required this.value,
    required this.onChanged,
  });

  final List<String> values;
  final List<String> labels;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < values.length; i++)
        ChoiceChip(
          label: Text(labels[i]),
          selected: values[i] == value,
          onSelected: (_) {
            if (values[i] != value) onChanged(values[i]);
          },
        ),
    ],
  );
}

/// Sprog · Language (upstream `LanguageSetting`): the device at once, and
/// the account through [LocaleController.setLocale].
class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context) {
    final t = CommonMessages.of(context);
    final controller = LocaleScope.of(context);
    String label(AppLocale l) => switch (l) {
      AppLocale.da => t.languageDanish,
      AppLocale.en => t.languageEnglish,
      AppLocale.kl => t.languageGreenlandic,
    };
    return SettingsCard(
      heading: t.languageHeading,
      intro: t.languageIntro,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in AppLocale.values)
              ChoiceChip(
                label: Text(label(l)),
                selected: controller.locale == l,
                onSelected: (_) {
                  final me = AppScope.read(context).me;
                  // Chosen again: still saved when the account never stored it.
                  if (controller.locale == l && me?.locale == l.name) return;
                  controller.setLocale(l);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// How text and colours look with the choices above (upstream
/// `AppearanceSample`); a picture, so it is hidden from screen readers.
class _Sample extends StatelessWidget {
  const _Sample();

  @override
  Widget build(BuildContext context) {
    final t = SettingsMessages.of(context);
    final theme = Theme.of(context);
    return SettingsCard(
      heading: t.sampleHeading,
      children: [
        ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(name: t.sampleName, size: 32),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.sampleName, style: theme.textTheme.titleSmall),
                      Text(t.sampleTime, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${t.sampleText} '),
                    TextSpan(
                      text: t.sampleLink,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
