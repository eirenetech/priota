import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'package:priota/features/info/widgets.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/l10n/theta/get_the_app.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

const appStoreUrl = 'https://apps.apple.com/dk/app/id6815147326';
const playStoreUrl =
    'https://play.google.com/store/apps/details?id=dk.theta.app';
const apkUrl = 'https://cdn.theta.dk/theta-app-uploads/app/theta.apk';

enum DeviceKind { ios, android, desktop }

DeviceKind get thisDevice => kIsWeb
    ? DeviceKind.desktop
    : Platform.isIOS
    ? DeviceKind.ios
    : Platform.isAndroid
    ? DeviceKind.android
    : DeviceKind.desktop;

enum _Way { appStore, googlePlay, apk, webApp }

/// This device's ways first, the rest folded below.
const _order = {
  DeviceKind.ios: ([_Way.appStore, _Way.webApp], [_Way.googlePlay, _Way.apk]),
  DeviceKind.android: (
    [_Way.googlePlay, _Way.apk],
    [_Way.webApp, _Way.appStore],
  ),
  DeviceKind.desktop: (
    [_Way.webApp],
    [_Way.appStore, _Way.googlePlay, _Way.apk],
  ),
};

/// `/hent-appen`: every way to get Theta (GetTheAppGuide.tsx upstream).
/// Public.
class GetTheAppScreen extends StatelessWidget {
  const GetTheAppScreen({super.key, this.device});

  /// This device, unless a test says otherwise.
  final DeviceKind? device;

  @override
  Widget build(BuildContext context) {
    final t = GetTheAppMessages.of(context);
    final d = device ?? thisDevice;
    final (first, rest) = _order[d]!;
    return InfoPage(
      title: t.title,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(t.intro),
        ),
        for (final way in first)
          InfoBox(
            heading: _title(way, t),
            children: [_WaySection(way: way, device: d)],
          ),
        if (rest.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Text(
              t.otherWays,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        for (final way in rest)
          PanelCard(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(_title(way, t)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [_WaySection(way: way, device: d)],
            ),
          ),
      ],
    );
  }
}

String _title(_Way way, GetTheAppMessages t) => switch (way) {
  _Way.appStore => t.appStoreTitle,
  _Way.googlePlay => t.googlePlayTitle,
  _Way.apk => t.apkTitle,
  _Way.webApp => t.webAppTitle,
};

class _WaySection extends StatelessWidget {
  const _WaySection({required this.way, required this.device});

  final _Way way;
  final DeviceKind device;

  @override
  Widget build(BuildContext context) {
    final t = GetTheAppMessages.of(context);
    final ti = InvitationsMessages.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    Widget button(String label, String url) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FilledButton(onPressed: () => openLink(url), child: Text(label)),
    );
    final children = <Widget>[
      Text(switch (way) {
        _Way.appStore => t.appStoreFor,
        _Way.googlePlay => t.googlePlayFor,
        _Way.apk => t.apkFor,
        _Way.webApp => t.webAppFor,
      }, style: muted),
    ];
    switch (way) {
      case _Way.appStore:
        children.add(button(ti.appStore, appStoreUrl));
      case _Way.googlePlay:
        children.add(button(ti.googlePlay, playStoreUrl));
      case _Way.apk:
        children.addAll([
          button(t.apkButton, apkUrl),
          const SizedBox(height: 12),
          _Steps(t.apkSteps),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.apkHasPlay, style: muted),
                Text(t.apkPush, style: muted),
                Text(t.apkUpdates, style: muted),
              ],
            ),
          ),
        ]);
      case _Way.webApp:
        final platforms = switch (device) {
          DeviceKind.ios => ['iphone', 'android', 'computer'],
          DeviceKind.android => ['android', 'iphone', 'computer'],
          DeviceKind.desktop => ['computer', 'iphone', 'android'],
        };
        for (final p in platforms) {
          final (name, steps) = switch (p) {
            'iphone' => (t.webAppIphone, t.webAppIphoneSteps),
            'android' => (t.webAppAndroid, t.webAppAndroidSteps),
            _ => (t.webAppComputer, t.webAppComputerSteps),
          };
          children.addAll([
            const SizedBox(height: 12),
            Text(name, style: Theme.of(context).textTheme.titleSmall),
            _Steps(steps),
          ]);
        }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

/// Numbered steps, one per line, with `**bold**` (`Emphasis` upstream).
class _Steps extends StatelessWidget {
  const _Steps(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, l) in lines.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 24, child: Text('${i + 1}.')),
                Expanded(child: InlineText(l)),
              ],
            ),
          ),
      ],
    );
  }
}
