import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../providers/audio_player_provider.dart';
import '../../providers/song_provider.dart';
import '../../providers/album_art_provider.dart';
import '../../widgets/common/scrolling_text.dart';
import '../../../domain/services/audio_player_service.dart';

/// プレイヤー画面（フルスクリーン）
class PlayerPage extends ConsumerWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSongAsync = ref.watch(currentSongProvider);
    final playerStateAsync = ref.watch(playerStateProvider);
    final positionAsync = ref.watch(positionProvider);
    final durationAsync = ref.watch(durationProvider);
    final shuffleAsync = ref.watch(shuffleStateProvider);
    final repeatModeAsync = ref.watch(repeatModeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.expand_more),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: currentSongAsync.maybeWhen(
          data: (song) => song != null
              ? ScrollingText(
                  text: song.album,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                )
              : null,
          orElse: () => null,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: メニューを表示
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('メニュー機能は今後実装予定です')),
              );
            },
          ),
        ],
      ),
      body: currentSongAsync.when(
        data: (song) {
          if (song == null) {
            return Center(
              child: Text(
                '曲が選択されていません',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }

          final playerState = playerStateAsync.value;
          final position = positionAsync.value ?? Duration.zero;
          final duration = durationAsync.value ?? Duration.zero;
          final isPlaying = playerState?.playing ?? false;
          final isShuffled = shuffleAsync.value ?? false;
          final repeatMode = repeatModeAsync.value ?? RepeatMode.off;

          // 画面の向きを取得
          final isLandscape =
              MediaQuery.of(context).orientation == Orientation.landscape;
          // 向きに応じたスペースを調整
          final verticalSpacing = isLandscape ? 16.0 : 40.0;
          final smallSpacing = isLandscape ? 8.0 : 20.0;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // アルバムアート
                  _AlbumArtWidget(
                    song: song,
                    size: isLandscape ? 200.0 : 400.0,
                    isLandscape: isLandscape,
                  ),
                  SizedBox(height: verticalSpacing),
                  // 曲情報とお気に入りボタン
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ScrollingText(
                              text: song.title,
                              style: Theme.of(context).textTheme.headlineSmall,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 8),
                            ScrollingText(
                              text: song.artist,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.7),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      // お気に入りボタン
                      Builder(
                        builder: (context) {
                          final isFavorite =
                              ref.watch(isSongFavoriteProvider(song.id));
                          return IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite ? Colors.red : null,
                            ),
                            iconSize: 32,
                            onPressed: () async {
                              final toggleAction =
                                  ref.read(toggleFavoriteProvider(song.id));
                              await toggleAction();
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: verticalSpacing),
                  // シークバー
                  Column(
                    children: [
                      Slider(
                        value: duration.inMilliseconds > 0
                            ? position.inMilliseconds.toDouble()
                            : 0,
                        max: duration.inMilliseconds > 0
                            ? duration.inMilliseconds.toDouble()
                            : 1,
                        onChanged: (value) {
                          ref
                              .read(audioPlayerActionsProvider)
                              .seek(Duration(milliseconds: value.toInt()));
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DurationFormatter.format(position),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              DurationFormatter.format(duration),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: smallSpacing),
                  // コントロールボタン
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.shuffle,
                          color: isShuffled
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        iconSize: 28,
                        onPressed: () {
                          ref.read(audioPlayerActionsProvider).toggleShuffle();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous),
                        iconSize: 40,
                        onPressed: () {
                          ref.read(audioPlayerActionsProvider).skipToPrevious();
                        },
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        child: IconButton(
                          icon: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                          iconSize: 48,
                          onPressed: () {
                            ref
                                .read(audioPlayerActionsProvider)
                                .togglePlayPause();
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next),
                        iconSize: 40,
                        onPressed: () {
                          ref.read(audioPlayerActionsProvider).skipToNext();
                        },
                      ),
                      IconButton(
                        icon: _getRepeatModeIcon(repeatMode),
                        iconSize: 28,
                        onPressed: () {
                          ref
                              .read(audioPlayerActionsProvider)
                              .toggleRepeatMode();
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: verticalSpacing),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('エラー: $error'),
        ),
      ),
    );
  }

  /// リピートモードアイコンを取得
  Widget _getRepeatModeIcon(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return const Icon(Icons.repeat);
      case RepeatMode.one:
        return const Icon(Icons.repeat_one, color: Colors.blue);
      case RepeatMode.all:
        return const Icon(Icons.repeat, color: Colors.blue);
    }
  }
}

/// アルバムアート表示ウィジェット
class _AlbumArtWidget extends ConsumerWidget {
  final dynamic song;
  final double size;
  final bool isLandscape;

  const _AlbumArtWidget({
    required this.song,
    required this.size,
    required this.isLandscape,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // アーティスト情報がない場合（unknown等）はローカルアルバムアートのみ表示
    final isUnknownArtist = song.artist.toLowerCase() == 'unknown' ||
        song.artist.toLowerCase() == '<unknown>';

    return Container(
      width: size,
      height: size,
      constraints: BoxConstraints(
        maxWidth: size,
        maxHeight: size,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: isUnknownArtist
            ? _buildLocalAlbumArt(context)
            : _buildAlbumArtWithNetwork(context, ref),
      ),
    );
  }

  /// ネットワークからアルバムアートを取得して表示
  Widget _buildAlbumArtWithNetwork(BuildContext context, WidgetRef ref) {
    final params = AlbumArtParams(
      artist: song.artist,
      album: song.album,
      track: song.title,
    );

    final albumArtAsync = ref.watch(albumArtUrlProvider(params));

    return albumArtAsync.when(
      data: (albumArtUrl) {
        // インターネットから取得したアルバムアートを表示
        if (albumArtUrl != null && albumArtUrl.isNotEmpty) {
          return CachedNetworkImage(
            imageUrl: albumArtUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            errorWidget: (context, url, error) {
              print('❌ CachedNetworkImage error: $error');
              // エラーの場合、ローカルのアルバムアートにフォールバック
              return _buildLocalAlbumArt(context);
            },
          );
        }
        // URLが取得できなかった場合、ローカルのアルバムアートにフォールバック
        return _buildLocalAlbumArt(context);
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      error: (error, stack) {
        print('❌ アルバムアート取得エラー: $error');
        // エラーの場合、ローカルのアルバムアートにフォールバック
        return _buildLocalAlbumArt(context);
      },
    );
  }

  /// ローカルのアルバムアートを表示（フォールバック）
  Widget _buildLocalAlbumArt(BuildContext context) {
    final albumArtUri = song.albumArtUri as String?;

    if (albumArtUri == null || albumArtUri.isEmpty) {
      return _buildDefaultIcon(context);
    }

    // audio_XXX 形式の場合、on_audio_queryのartworkを使用
    if (albumArtUri.startsWith('audio_')) {
      final audioId = int.tryParse(albumArtUri.substring(6));
      if (audioId != null) {
        return QueryArtworkWidget(
          id: audioId,
          type: ArtworkType.AUDIO,
          artworkBorder: BorderRadius.zero,
          nullArtworkWidget: _buildDefaultIcon(context),
          keepOldArtwork: true,
          artworkFit: BoxFit.cover,
        );
      }
    }

    // ファイルパスの場合
    if (albumArtUri.startsWith('/')) {
      return Image.file(
        File(albumArtUri),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultIcon(context);
        },
      );
    }

    return _buildDefaultIcon(context);
  }

  /// デフォルトアイコンを表示
  Widget _buildDefaultIcon(BuildContext context) {
    return Center(
      child: Icon(
        Icons.music_note,
        size: isLandscape ? 80 : 120,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
