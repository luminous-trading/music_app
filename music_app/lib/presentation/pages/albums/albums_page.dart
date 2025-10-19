import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/album_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/common/album_art_widget.dart';
import 'album_detail_page.dart';

/// アルバム一覧ページ
class AlbumsPage extends ConsumerWidget {
  const AlbumsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumsAsync = ref.watch(allAlbumsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('アルバム'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('検索機能は今後実装予定です')),
              );
            },
          ),
        ],
      ),
      body: albumsAsync.when(
        data: (albums) {
          if (albums.isEmpty) {
            return const EmptyStateView(
              icon: Icons.album_outlined,
              title: 'アルバムが見つかりません',
              message: '音楽ライブラリをスキャンしてください',
            );
          }

          return ListView.builder(
            itemCount: albums.length,
            itemBuilder: (context, index) {
              final album = albums[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: AlbumArtWidget(
                    albumArtUri: album.albumArtUri,
                    size: 56,
                    defaultIcon: Icons.album,
                  ),
                  title: Text(
                    album.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        album.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${album.songCount} 曲${album.year != null ? ' • ${album.year}年' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AlbumDetailPage(album: album),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const LoadingIndicator(message: 'アルバムを読み込み中...'),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(allAlbumsProvider);
          },
        ),
      ),
    );
  }
}
