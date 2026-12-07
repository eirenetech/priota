import 'package:flutter/widgets.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/group_admin/admin_frame.dart';
import 'package:priota/features/group_admin/group_admin_api.dart';

/// AN ADMIN PAGE'S SWITCHES, SAVED AS THEY ARE FLIPPED (upstream
/// `useSettingSaves`). A change shows at once ([pending] over the group),
/// each PATCH's answer then replaces the group, and [failed] says a save of
/// this page's fields did not go through.
mixin SettingSaves<T extends StatefulWidget> on State<T> {
  AdminGroupScope get saveScope;

  /// Every save still out, laid over each other in the order sent.
  final Json pending = {};
  bool failed = false;
  int _out = 0;

  /// A field as it will be once the saves land: `pending[key] ?? group`.
  V shown<V>(String key, V saved) =>
      pending.containsKey(key) ? pending[key] as V : saved;

  Future<void> save(Json body) async {
    final api = AppScope.api(context);
    setState(() {
      if (_out == 0) failed = false;
      pending.addAll(body);
      _out++;
    });
    try {
      final g = await api.updateGroup(saveScope.slug, body);
      saveScope.replace(g);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      _out--;
      if (mounted && _out == 0) setState(pending.clear);
    }
  }
}
