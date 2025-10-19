import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../providers/audio_player_provider.dart';
import '../../providers/song_provider.dart';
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

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // アルバムアート
                Expanded(
                  child: Center(
                    child: Container(
                      constraints:
                          const BoxConstraints(maxWidth: 400, maxHeight: 400),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.music_note,
                          size: 120,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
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
                            isFavorite ? Icons.favorite : Icons.favorite_border,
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
                const SizedBox(height: 40),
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
                const SizedBox(height: 20),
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
                        ref.read(audioPlayerActionsProvider).toggleRepeatMode();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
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
