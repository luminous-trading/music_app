import 'dart:io';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

/// アルバムアート表示ウィジェット
class AlbumArtWidget extends StatelessWidget {
  final String? albumArtUri;
  final double size;
  final IconData defaultIcon;

  const AlbumArtWidget({
    super.key,
    this.albumArtUri,
    this.size = 50,
    this.defaultIcon = Icons.music_note,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (albumArtUri == null || albumArtUri!.isEmpty) {
      return _buildDefaultIcon(context);
    }

    // audio_XXX 形式の場合、on_audio_queryのartworkを使用
    if (albumArtUri!.startsWith('audio_')) {
      final audioId = int.tryParse(albumArtUri!.substring(6));
      if (audioId != null) {
        return QueryArtworkWidget(
          id: audioId,
          type: ArtworkType.AUDIO,
          artworkBorder: BorderRadius.zero,
          nullArtworkWidget: _buildDefaultIcon(context),
          keepOldArtwork: true,
        );
      }
    }

    // ファイルパスの場合
    if (albumArtUri!.startsWith('/')) {
      final file = File(albumArtUri!);
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultIcon(context);
        },
      );
    }

    // HTTPまたはHTTPSの場合
    if (albumArtUri!.startsWith('http://') ||
        albumArtUri!.startsWith('https://')) {
      return Image.network(
        albumArtUri!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultIcon(context);
        },
      );
    }

    // その他の場合はデフォルトアイコンを表示
    return _buildDefaultIcon(context);
  }

  Widget _buildDefaultIcon(BuildContext context) {
    return Center(
      child: Icon(
        defaultIcon,
        size: size * 0.5,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
