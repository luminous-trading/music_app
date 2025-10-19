import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/artist_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import 'artist_detail_page.dart';

/// アーティスト一覧ページ
class ArtistsPage extends ConsumerWidget {
  const ArtistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistsAsync = ref.watch(allArtistsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('アーティスト'),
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
      body: artistsAsync.when(
        data: (artists) {
          if (artists.isEmpty) {
            return const EmptyStateView(
              icon: Icons.person_off,
              title: 'アーティストが見つかりません',
              message: '音楽ライブラリをスキャンしてください',
            );
          }

          return ListView.builder(
            itemCount: artists.length,
            itemBuilder: (context, index) {
              final artist = artists[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${artist.songCount} 曲 • ${artist.albumCount} アルバム',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ArtistDetailPage(artist: artist),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const LoadingIndicator(message: 'アーティストを読み込み中...'),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(allArtistsProvider);
          },
        ),
      ),
    );
  }
}
