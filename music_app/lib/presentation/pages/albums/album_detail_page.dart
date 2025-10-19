import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/album.dart';
import '../../providers/album_provider.dart';
import '../../providers/audio_player_provider.dart';
import '../../providers/song_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/song/song_list_tile.dart';
import '../../widgets/player/mini_player.dart';

/// アルバム詳細ページ
class AlbumDetailPage extends ConsumerWidget {
  final Album album;

  const AlbumDetailPage({
    super.key,
    required this.album,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(albumSongsProvider(album.name));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ヘッダー
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                album.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // アルバムアート背景（ぼかし）
                  if (album.albumArtUri != null &&
                      album.albumArtUri!.isNotEmpty)
                    _buildAlbumArtBackground(album.albumArtUri!)
                  else
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primaryContainer,
                          ],
                        ),
                      ),
                    ),
                  // グラデーションオーバーレイ
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // アルバムアートアイコン
                  Center(
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: album.albumArtUri != null &&
                                album.albumArtUri!.isNotEmpty
                            ? _buildAlbumArtImage(album.albumArtUri!)
                            : Icon(
                                Icons.album,
                                size: 80,
                                color: Colors.white.withOpacity(0.5),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // アルバム情報
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.artist,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.music_note,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${album.songCount} 曲',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (album.year != null) ...[
                        const SizedBox(width: 16),
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${album.year}年',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Divider(),
          ),
          // 曲リスト
          songsAsync.when(
            data: (songs) {
              if (songs.isEmpty) {
                return const SliverFillRemaining(
                  child: EmptyStateView(
                    icon: Icons.music_off,
                    title: '曲が見つかりません',
                    message: 'このアルバムの曲がありません',
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final song = songs[index];
                    return SongListTile(
                      song: song,
                      onTap: () async {
                        try {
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
                          print('UI: 再生エラーをキャッチ: $e');
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('再生できませんでした: ${song.title}'),
                                backgroundColor:
                                    Theme.of(context).colorScheme.error,
                                duration: const Duration(seconds: 3),
                                action: SnackBarAction(
                                  label: '次へ',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    if (index < songs.length - 1) {
                                      ref
                                          .read(audioPlayerActionsProvider)
                                          .skipToNext();
                                    }
                                  },
                                ),
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                  childCount: songs.length,
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: LoadingIndicator(message: '曲を読み込み中...'),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: ErrorView(
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(albumSongsProvider(album.name));
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: songsAsync.maybeWhen(
        data: (songs) => songs.isNotEmpty
            ? FloatingActionButton.extended(
                onPressed: () async {
                  await ref
                      .read(audioPlayerActionsProvider)
                      .playPlaylist(songs);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('アルバムを再生中')),
                    );
                  }
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('すべて再生'),
              )
            : null,
        orElse: () => null,
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  Widget _buildAlbumArtBackground(String albumArtUri) {
    if (albumArtUri.startsWith('/')) {
      return Image.file(
        File(albumArtUri),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    } else if (albumArtUri.startsWith('http')) {
      return Image.network(
        albumArtUri,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildAlbumArtImage(String albumArtUri) {
    if (albumArtUri.startsWith('/')) {
      return Image.file(
        File(albumArtUri),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.album,
          size: 80,
          color: Colors.white54,
        ),
      );
    } else if (albumArtUri.startsWith('http')) {
      return Image.network(
        albumArtUri,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.album,
          size: 80,
          color: Colors.white54,
        ),
      );
    }
    return const Icon(
      Icons.album,
      size: 80,
      color: Colors.white54,
    );
  }
}
