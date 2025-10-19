import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/playlist.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/audio_player_provider.dart';
import '../../providers/song_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/song/song_list_tile.dart';
import '../../widgets/player/mini_player.dart';
import 'add_songs_to_playlist_page.dart';

/// プレイリスト詳細ページ
class PlaylistDetailPage extends ConsumerWidget {
  final Playlist playlist;

  const PlaylistDetailPage({
    super.key,
    required this.playlist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(playlistSongsProvider(playlist.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // 曲選択画面へ遷移
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      AddSongsToPlaylistPage(playlist: playlist),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                _showDeleteConfirmation(context, ref);
              } else if (value == 'edit') {
                // TODO: プレイリスト編集画面へ遷移
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('編集機能は今後実装予定です')),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Text('編集'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('削除', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // プレイリスト情報
          _buildPlaylistHeader(context),
          const Divider(),
          // 曲リスト
          Expanded(
            child: songsAsync.when(
              data: (songs) {
                if (songs.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.queue_music,
                    title: 'このプレイリストには曲がありません',
                    message: '右上の「+」ボタンから曲を追加してください',
                    action: FilledButton.icon(
                      onPressed: () {
                        // 曲選択画面へ遷移
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                AddSongsToPlaylistPage(playlist: playlist),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('曲を追加'),
                    ),
                  );
                }

                return ReorderableListView.builder(
                  itemCount: songs.length,
                  onReorder: (oldIndex, newIndex) async {
                    // インデックスが増える場合は1を引く
                    if (oldIndex < newIndex) {
                      newIndex -= 1;
                    }

                    // 並び替えアクション
                    final reorderAction =
                        ref.read(reorderPlaylistSongsActionProvider);
                    final success =
                        await reorderAction(playlist.id, oldIndex, newIndex);

                    if (!success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('並び替えに失敗しました')),
                      );
                    }
                  },
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return Dismissible(
                      key: Key('song_${song.id}_$index'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await _showRemoveSongConfirmation(
                            context, song.title);
                      },
                      onDismissed: (direction) async {
                        final removeSongAction =
                            ref.read(removeSongFromPlaylistActionProvider);
                        final success =
                            await removeSongAction(playlist.id, song.id);

                        if (context.mounted) {
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('「${song.title}」を削除しました')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('削除に失敗しました')),
                            );
                          }
                        }
                      },
                      child: SongListTile(
                        song: song,
                        onTap: () async {
                          try {
                            // 曲を再生
                            await ref.read(audioPlayerActionsProvider).playSong(
                                  song,
                                  playlist: songs,
                                  startIndex: index,
                                );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${song.title} を再生中')),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('再生に失敗しました: ${song.title}'),
                                  backgroundColor:
                                      Theme.of(context).colorScheme.error,
                                ),
                              );
                            }
                          }
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const LoadingIndicator(message: '曲を読み込み中...'),
              error: (error, stack) => ErrorView(
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(playlistSongsProvider(playlist.id));
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  /// プレイリストヘッダー
  Widget _buildPlaylistHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // プレイリストのカバー画像
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.playlist_play,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          // プレイリスト情報
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.name,
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (playlist.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    playlist.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${playlist.songIds.length} 曲',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// プレイリスト削除の確認ダイアログ
  Future<void> _showDeleteConfirmation(
      BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('プレイリストを削除'),
        content: Text('プレイリスト「${playlist.name}」を削除しますか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final deleteAction = ref.read(deletePlaylistActionProvider);
      final success = await deleteAction(playlist.id);

      if (context.mounted) {
        if (success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('プレイリスト「${playlist.name}」を削除しました')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('削除に失敗しました')),
          );
        }
      }
    }
  }

  /// 曲削除の確認ダイアログ
  Future<bool> _showRemoveSongConfirmation(
      BuildContext context, String songTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('曲を削除'),
        content: Text('「$songTitle」をプレイリストから削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }
}
