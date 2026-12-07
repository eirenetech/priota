import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/reports/widgets.dart' show MsgText;
import 'package:priota/features/settings/privacy_api.dart';
import 'package:priota/features/settings/privacy_models.dart';
import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/c_data_export.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/l10n/theta/settings_privacy.dart';
import 'package:priota/l10n/theta/stranger_dms.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/states.dart';

/// `/indstillinger/privatliv`: who can message you, the people you blocked,
/// and "Download dine data" (upstream `app/indstillinger/privatliv`).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = SettingsPrivacyMessages.of(context);
    final theme = Theme.of(context);
    return SettingsScaffold(
      section: SettingsSection.privacy,
      body: SettingsList(
        children: [
          MsgText(
            m.intro((String text) => RichSpan.link(text, '/privatlivspolitik')),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const WhoCanMessageCard(),
          const BlockedPeopleCard(),
          SettingsCard(
            heading: m.dataHeading,
            children: const [DataExportSection()],
          ),
        ],
      ),
    );
  }
}

/// "Hvem kan skrive til dig": `me.dmSharedGroupsOnly`, written with
/// `PATCH /me`. The choice follows the write while it is in flight and falls
/// back to the account, with a message, if it fails.
class WhoCanMessageCard extends StatefulWidget {
  const WhoCanMessageCard({super.key});

  @override
  State<WhoCanMessageCard> createState() => _WhoCanMessageCardState();
}

class _WhoCanMessageCardState extends State<WhoCanMessageCard> {
  bool? _pending;
  bool _failed = false;

  Future<void> _choose(bool sharedGroupsOnly) async {
    final auth = AppScope.read(context);
    setState(() {
      _pending = sharedGroupsOnly;
      _failed = false;
    });
    try {
      await auth.api.setDmSharedGroupsOnly(sharedGroupsOnly);
      await auth.refreshMe();
      if (mounted) setState(() => _pending = null);
    } catch (_) {
      if (mounted) {
        setState(() {
          _pending = null;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrangerDmsMessages.of(context);
    final tc = CommonMessages.of(context);
    final me = AppScope.of(context).me;
    if (me == null) return const SizedBox.shrink();
    final value = _pending ?? (me.raw['dmSharedGroupsOnly'] == true);
    return SettingsCard(
      heading: t.whoCanMessageHeading,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(t.whoCanMessageEveryone)),
            ButtonSegment(
              value: true,
              label: Text(t.whoCanMessageSharedGroups),
            ),
          ],
          selected: {value},
          showSelectedIcon: false,
          onSelectionChanged: (s) {
            if (s.first != value) _choose(s.first);
          },
        ),
        const SizedBox(height: 12),
        Text(t.whoCanMessageHelp, style: Theme.of(context).textTheme.bodySmall),
        if (_failed) SettingsAlert(tc.somethingWentWrongTryAgain),
      ],
    );
  }
}

/// The people the viewer has blocked, each with "Fjern blokering".
class BlockedPeopleCard extends StatefulWidget {
  const BlockedPeopleCard({super.key});

  @override
  State<BlockedPeopleCard> createState() => _BlockedPeopleCardState();
}

class _BlockedPeopleCardState extends State<BlockedPeopleCard> {
  final _blocks = <BlockedUser>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  Object? _error;
  final _removing = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await AppScope.api(
        context,
      ).blocks(cursor: more ? _cursor : null);
      if (!mounted) return;
      setState(() {
        if (!more) _blocks.clear();
        _blocks.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  Future<void> _unblock(BlockedUser b) async {
    final failed = DmsMenuMessages.of(context).unblockFailed;
    setState(() => _removing.add(b.user.id));
    try {
      await AppScope.api(context).unblockUser(b.user.id);
      if (mounted) setState(() => _blocks.remove(b));
    } catch (_) {
      if (mounted) showToast(context, failed);
    } finally {
      if (mounted) setState(() => _removing.remove(b.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = SettingsAppMessages.of(context);
    final tm = DmsMenuMessages.of(context);
    final tc = CommonMessages.of(context);
    return SettingsCard(
      heading: t.privacyBlockedHeading,
      intro: t.privacyBlockedIntro,
      children: [
        for (final b in _blocks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UserAvatar(
              avatar: b.user.avatar,
              name: b.user.name,
              size: 36,
            ),
            title: Text(b.user.displayName),
            onTap: () => context.push('/profil/${b.user.id}'),
            trailing: OutlinedButton(
              onPressed: _removing.contains(b.user.id)
                  ? null
                  : () => _unblock(b),
              child: Text(tm.unblock),
            ),
          ),
        if (_loading)
          const LoadingView()
        else if (_error != null)
          ErrorView(error: _error!, onRetry: () => _load())
        else if (_blocks.isEmpty)
          Text(t.privacyBlockedEmpty)
        else if (_hasMore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _load(more: true),
              child: Text(tc.showMore),
            ),
          ),
      ],
    );
  }
}

/// "Download dine data" (upstream `DataExportRow`): choose the files, ask,
/// wait, download. The NEWEST export says what is happening now; the newest
/// READY one is what can be downloaded.
class DataExportSection extends StatefulWidget {
  const DataExportSection({super.key});

  @override
  State<DataExportSection> createState() => _DataExportSectionState();
}

class _DataExportSectionState extends State<DataExportSection> {
  List<DataExport>? _exports;
  bool _loading = true;
  bool _requesting = false;
  bool _downloading = false;
  String? _requestError;
  DataExportInclude _include = const DataExportInclude();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await AppScope.api(context).dataExports();
      if (mounted) setState(() => _exports = list);
    } catch (_) {
      // Upstream shows the request button anyway; a failed read is not an
      // error the person can act on.
      if (mounted) setState(() => _exports ??= const []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _request() async {
    final t = CDataExportMessages.of(context);
    setState(() {
      _requesting = true;
      _requestError = null;
    });
    try {
      final created = await AppScope.api(context).requestDataExport(_include);
      if (!mounted) return;
      setState(() => _exports = [created, ...?_exports]);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _requestError = e.code == 'conflict' || e.status == 409
              ? t.conflict
              : t.requestFailed,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _requestError = t.requestFailed);
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Future<void> _download(DataExport e) async {
    final app = SettingsAppMessages.of(context);
    final tc = CommonMessages.of(context);
    final api = AppScope.api(context);
    setState(() => _downloading = true);
    try {
      final dir =
          await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/theta-data-${e.id}.zip');
      await api.downloadDataExport(e.id, file);
      if (mounted) showToast(context, app.privacyExportSaved(file.path));
    } on ApiException catch (err) {
      if (mounted) showError(context, err);
    } catch (_) {
      if (mounted) showToast(context, tc.somethingWentWrongTryAgain);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  String _size(int? bytes, CDataExportMessages t, String tag) {
    if (bytes == null) return '';
    final mb = bytes / 1024 / 1024;
    if (mb < 1) return t.sizeUnder1;
    final f = NumberFormat.decimalPattern(tag)
      ..maximumFractionDigits = mb < 10 ? 1 : 0;
    return t.sizeMb(f.format(mb));
  }

  @override
  Widget build(BuildContext context) {
    final t = CDataExportMessages.of(context);
    final tag = appLocaleOf(context).intlTag;
    final theme = Theme.of(context);
    final exports = _exports ?? const <DataExport>[];
    final latest = exports.isEmpty ? null : exports.first;
    final pending = latest?.isPending ?? false;
    final now = DateTime.now();
    final ready = exports.where((e) => e.isDownloadable(now)).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.heading, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(t.intro, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        if (!pending) ...[
          Text(t.filesLegend, style: theme.textTheme.labelMedium),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.images),
            value: _include.images,
            onChanged: (v) =>
                setState(() => _include = _include.copyWith(images: v)),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.videos),
            value: _include.videos,
            // Unticking videos clears originals too.
            onChanged: (v) => setState(
              () => _include = _include.copyWith(
                videos: v,
                videoOriginals: v == true ? null : false,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(t.videoOriginals),
              subtitle: Text(t.videoOriginalsHint),
              value: _include.videoOriginals,
              onChanged: _include.videos
                  ? (v) => setState(
                      () => _include = _include.copyWith(videoOriginals: v),
                    )
                  : null,
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(t.otherFiles),
            subtitle: Text(t.otherFilesHint),
            value: _include.files,
            onChanged: (v) =>
                setState(() => _include = _include.copyWith(files: v)),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _requesting || _loading ? null : _request,
            child: Text(
              _requesting
                  ? t.requesting
                  : ready != null
                  ? t.requestNew
                  : t.requestExport,
            ),
          ),
        ],
        if (pending)
          Semantics(
            liveRegion: true,
            child: Text(t.pending, style: theme.textTheme.bodyMedium),
          ),
        if (ready != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t.ready(
                      _size(ready.filesize, t, tag),
                      DateFormat.MMMMd(tag).add_Hm().format(ready.expiresAt!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _downloading ? null : () => _download(ready),
                  child: Text(t.download),
                ),
              ],
            ),
          ),
        ],
        if ((latest?.isFailed ?? false) && !_requesting)
          SettingsAlert(t.failed),
        if (_requestError != null) SettingsAlert(_requestError!),
      ],
    );
  }
}
