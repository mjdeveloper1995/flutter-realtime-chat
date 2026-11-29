import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/media/network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/message.dart';
import '../pages/image_viewer_page.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.isMine,
    this.isRead = false,
    super.key,
  });

  final Message message;
  final bool isMine;

  /// Only meaningful for my messages.
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = message.sentAt == null
        ? 'Sending…'
        : DateFormat.jm().format(message.sentAt!);
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft: Radius.circular(isMine ? 20 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 20),
    );
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          decoration: BoxDecoration(
            gradient: isMine ? AppColors.brandGradient : null,
            color: isMine ? null : scheme.surfaceContainerHighest,
            borderRadius: radius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (message.isImage)
                _Photo(url: message.imageUrl!)
              else
                Text(
                  message.text,
                  style: TextStyle(
                    color: isMine ? Colors.white : scheme.onSurface,
                    fontSize: 15,
                  ),
                ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11,
                      color: isMine ? Colors.white70 : scheme.onSurfaceVariant,
                    ),
                  ),
                  if (isMine && message.sentAt != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      isRead ? Icons.done_all : Icons.done,
                      key: Key(isRead ? 'readTick' : 'sentTick'),
                      size: 14,
                      color: isRead ? Colors.white : Colors.white70,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      key: const Key('photoMessage'),
      onTap: () => ImageViewerPage.open(context, url),
      child: Hero(
        tag: url,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image(
            image: networkImageProvider(url),
            width: 220,
            height: 220,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const SizedBox.square(
                    dimension: 220,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            errorBuilder: (context, error, stack) => Container(
              width: 220,
              height: 220,
              color: scheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined, size: 40),
            ),
          ),
        ),
      ),
    );
  }
}
