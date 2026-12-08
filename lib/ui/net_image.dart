import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/theme/skin.dart';

/// An image from Theta. Relative URLs are resolved against the instance, and
/// images on the Theta host get the session token, since uploads in private
/// groups are not public.
class NetImage extends StatelessWidget {
  const NetImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveUrl(url);
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
    if (resolved == null) return placeholder;
    final image = CachedNetworkImage(
      imageUrl: resolved,
      httpHeaders: isThetaUrl(resolved)
          ? AppScope.api(context).imageHeaders
          : null,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.broken_image_outlined, size: 20),
      ),
    );
    return semanticLabel == null
        ? image
        : Semantics(label: semanticLabel, image: true, child: image);
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.avatar, this.name, this.size = 36});

  final Avatar? avatar;
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    String? usable(String? u) => (u == null || u.isEmpty) ? null : u;
    // An empty URL is no picture: show the initial.
    final url = size > 48
        ? (usable(avatar?.large) ?? usable(avatar?.medium))
        : (usable(avatar?.medium) ?? usable(avatar?.small));
    final trimmed = (name ?? '').trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    final face = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? ColoredBox(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Center(
                  child: Text(initial, style: TextStyle(fontSize: size * 0.42)),
                ),
              )
            : NetImage(url, width: size, height: size),
      ),
    );
    if (!context.skin.isPaper) return face;
    // Paper skins draw faces with an ink outline, like the prototype.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: context.skinPalette.line,
          width: size < 30 ? 1.2 : 1.6,
        ),
      ),
      child: face,
    );
  }
}
