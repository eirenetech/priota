import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/l10n/theta/connected_apps.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// A connected app's card on a post (Theta's `AppCard`), with its buttons.
class AppCardView extends StatefulWidget {
  const AppCardView({super.key, required this.postId, required this.card});

  final int postId;
  final AppCardData card;

  @override
  State<AppCardView> createState() => _AppCardViewState();
}

class _AppCardViewState extends State<AppCardView> {
  AppCardData? _local;
  String? _running;
  String? _notice;
  bool _noticeIsError = false;

  /// The card a pressed action returned wins while it is at least as new as
  /// the server's copy.
  AppCardData get _card {
    final local = _local;
    if (local == null) return widget.card;
    final a = local.updatedAt, b = widget.card.updatedAt;
    if (a != null && b != null && a.isBefore(b)) return widget.card;
    return local;
  }

  Future<void> _press(AppCardAction action) async {
    final m = ConnectedAppsMessages.of(context);
    if (action.confirm != null) {
      final ok = await showConfirmDialog(
        context,
        title: action.confirm!,
        confirmLabel: action.label,
        destructive: action.style == 'danger',
      );
      if (!ok || !mounted) return;
    }
    setState(() {
      _running = action.id;
      _notice = null;
    });
    try {
      final r = await AppScope.api(context)
          .appCardAction(widget.postId, action.id);
      if (!mounted) return;
      setState(() {
        _local = r.appCard;
        _notice = r.message ?? m.done;
        _noticeIsError = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _notice = RegExp(r'^HTTP \d+$').hasMatch(e.message) || e.message.isEmpty
            ? m.failed
            : e.message;
        _noticeIsError = true;
      });
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ConnectedAppsMessages.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = _card;
    final fields = c.fields.take(6).toList();
    return Semantics(
      label: m.cardLabel(c.appName),
      container: true,
      child: Card(
        margin: const EdgeInsets.only(top: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (c.appLogoUrl != null) ...[
                    NetImage(c.appLogoUrl, width: 20, height: 20),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(c.appName, style: theme.textTheme.labelMedium),
                  ),
                  if (c.badgeText != null)
                    Chip(
                      label: Text(c.badgeText!),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: switch (c.badgeTone) {
                        'success' => Colors.green.shade100,
                        'warning' => Colors.amber.shade100,
                        'danger' => scheme.errorContainer,
                        'info' => scheme.secondaryContainer,
                        _ => null,
                      },
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(c.title, style: theme.textTheme.titleSmall),
              if (c.subtitle != null)
                Text(c.subtitle!, style: theme.textTheme.bodySmall),
              if (fields.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  runSpacing: 6,
                  children: [
                    for (final f in fields)
                      FractionallySizedBox(
                        widthFactor: 0.5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f.key, style: theme.textTheme.labelSmall),
                            Text(f.value),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (c.body != null) ...[const SizedBox(height: 8), Text(c.body!)],
              if (c.actions.isNotEmpty || c.linkUrl != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final a in c.actions.take(3)) _button(a),
                    if (c.linkUrl != null)
                      Tooltip(
                        message: m.opensInNewTab,
                        child: TextButton.icon(
                          onPressed: () => openLink(c.linkUrl!),
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: Text(c.linkLabel ?? c.linkUrl!),
                        ),
                      ),
                  ],
                ),
              ],
              if (_notice != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _notice!,
                        style: TextStyle(
                          color: _noticeIsError ? scheme.error : null,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: m.dismiss,
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => setState(() => _notice = null),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(AppCardAction a) {
    final busy = _running == a.id;
    final onPressed = _running != null ? null : () => _press(a);
    final child = busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(a.label);
    return switch (a.style) {
      'primary' => FilledButton(onPressed: onPressed, child: child),
      'danger' => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        onPressed: onPressed,
        child: child,
      ),
      _ => OutlinedButton(onPressed: onPressed, child: child),
    };
  }
}
