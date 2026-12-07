import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/posts/composer/attachments_controller.dart';
import 'package:priota/l10n/theta/c_attachments.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/format.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/net_image.dart';

/// "12,5 MB", as Theta writes sizes in `format.tooLarge`.
String formatMb(num bytes) {
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}

/// The text for an upload error from [AttachmentsController.error].
String uploadErrorText(BuildContext context, Object error) {
  final lib = LibMessages.of(context);
  final f = FormatMessages.of(context);
  if (error is TooLarge) {
    final noun = switch (error.kind) {
      'image' => f.imageTooLarge,
      'video' => f.videoTooLarge,
      _ => f.fileTooLarge,
    };
    return f.tooLarge(noun, formatMb(error.size), error.limitMb);
  }
  if (error is ApiException) {
    if (error.code == 'videoProcessingFailed') return lib.videoProcessingFailed;
    if (error.message.isNotEmpty && error.status != 0) return error.message;
  }
  return lib.uploadFileFailed;
}

/// The composer's tray (Theta's `AttachmentTray`): photos and videos with
/// ← → to reorder and ✕ to remove, files as chips, and a fold to describe
/// the media for people who cannot see them.
class AttachmentTray extends StatelessWidget {
  const AttachmentTray({super.key, required this.controller});

  final AttachmentsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final m = CAttachmentsMessages.of(context);
        final common = CommonMessages.of(context);
        final media = controller.items.where((i) => i.isMedia).toList();
        final files = controller.items.where((i) => !i.isMedia).toList();
        final error = controller.error;
        if (media.isEmpty && files.isEmpty && error == null) {
          return const SizedBox.shrink();
        }
        final images = media.where((i) => i.kind == 'image').length;
        final videos = media.length - images;
        final missing = media
            .where((i) => (i.altText ?? '').trim().isEmpty)
            .length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (media.isNotEmpty)
              SizedBox(
                height: 132,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var i = 0; i < media.length; i++)
                      _MediaTile(
                        item: media[i],
                        index: i,
                        count: media.length,
                        controller: controller,
                      ),
                  ],
                ),
              ),
            if (files.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final f in files)
                    InputChip(
                      avatar: f.uploading
                          ? const SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.insert_drive_file_outlined),
                      label: Text(f.filename),
                      deleteButtonTooltipMessage: m.removeFile(f.filename),
                      onDeleted: f.uploading && f.tus == null
                          ? null
                          : () => controller.remove(f),
                    ),
                ],
              ),
            if (media.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(m.describeMedia(images, videos)),
                subtitle: Text(
                  missing > 0 ? m.describeMissing(missing) : m.describeDone,
                ),
                children: [
                  Text(videos > 0 ? m.describeWhoVideos : m.describeWhoImages),
                  for (var i = 0; i < media.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextFormField(
                        key: ValueKey('alt-${media[i].key}'),
                        initialValue: media[i].altText,
                        maxLength: 1000,
                        minLines: 1,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: media.length > 1
                              ? (media[i].kind == 'video'
                                    ? m.videoNumber(i + 1)
                                    : m.imageNumber(i + 1))
                              : null,
                        ),
                        onChanged: (v) => controller.setAltText(media[i], v),
                      ),
                    ),
                ],
              ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        uploadErrorText(context, error),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: common.close,
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: controller.dismissError,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    required this.item,
    required this.index,
    required this.count,
    required this.controller,
  });

  final TrayItem item;
  final int index;
  final int count;
  final AttachmentsController controller;

  @override
  Widget build(BuildContext context) {
    final m = CAttachmentsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final badge = item.uploading
        ? (item.progress != null
              ? m.uploadingPercent((item.progress! * 100).round())
              : m.uploading)
        : item.status == 'processing'
        ? m.processing
        : item.status == 'failed'
        ? m.failed
        : null;
    final preview = item.previewBytes != null
        ? Image.memory(item.previewBytes!, fit: BoxFit.cover)
        : item.previewUrl != null
        ? NetImage(item.previewUrl)
        : ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: Icon(
              item.kind == 'video' ? Icons.movie_outlined : Icons.image,
            ),
          );
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 120,
        child: Column(
          children: [
            SizedBox(
              height: 96,
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    preview,
                    if (badge != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          color: Colors.black54,
                          width: double.infinity,
                          padding: const EdgeInsets.all(2),
                          child: Text(
                            badge,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  tooltip: m.moveLeft(index + 1),
                  icon: const Icon(Icons.chevron_left),
                  onPressed: index > 0 ? () => controller.move(item, -1) : null,
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  tooltip: m.removeMedia(item.kind, index + 1),
                  icon: const Icon(Icons.close),
                  onPressed: item.uploading && item.tus == null
                      ? null
                      : () => controller.remove(item),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  tooltip: m.moveRight(index + 1),
                  icon: const Icon(Icons.chevron_right),
                  onPressed: index < count - 1
                      ? () => controller.move(item, 1)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
