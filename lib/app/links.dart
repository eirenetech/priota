import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/config.dart';
import 'package:priota/ui/rich_content.dart' show openLink;

/// Opens a link from Theta content (a post body, a notification's `href`, a
/// permalink): a Theta page this app has a screen for is pushed in the app,
/// anything else opens in the browser.
///
/// The app's routes are the web's paths (lib/app/router.dart), so
/// `/grupper/naboer/opslag/42` lands on the same thing it does on the web.
Future<void> openHref(BuildContext context, String href) async {
  final resolved = resolveUrl(href);
  if (resolved == null) return;
  final uri = Uri.parse(resolved);
  if (isThetaUrl(resolved)) {
    final local = Uri(
      path: uri.path.isEmpty ? '/' : uri.path,
      query: uri.hasQuery ? uri.query : null,
    );
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      final match = router.configuration.findMatch(local);
      if (match.isNotEmpty && !match.isError) {
        router.push(local.toString());
        return;
      }
    }
  }
  await openLink(resolved);
}
