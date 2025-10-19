import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/song.dart';
import '../../../core/utils/duration_formatter.dart';
import '../common/album_art_widget.dart';
import '../../providers/song_provider.dart';

/// 曲のリストタイル
class SongListTile extends ConsumerWidget {
  final Song song;
  final VoidCallback? onTap;

  const SongListTile({
    super.key,
    required this.song,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // お気に入り状態を監視
    final isFavorite = ref.watch(isSongFavoriteProvider(song.id));
    final toggleFavorite = ref.read(toggleFavoriteProvider(song.id));

    return ListTile(
      leading: _buildAlbumArt(context),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${song.artist} • ${song.album}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DurationFormatter.format(song.duration),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: toggleFavorite,
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildAlbumArt(BuildContext context) {
    return AlbumArtWidget(
      albumArtUri: song.albumArtUri,
      size: 56,
    );
  }
}
