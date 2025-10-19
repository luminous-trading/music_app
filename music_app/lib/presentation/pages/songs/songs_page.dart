import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/song_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/scan_provider.dart';
import '../../providers/audio_player_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/song/song_list_tile.dart';
import '../../../core/utils/permission_utils.dart';
import '../../../domain/entities/song.dart';
import '../search/search_page.dart';

/// 曲一覧ページ
class SongsPage extends ConsumerStatefulWidget {
  const SongsPage({super.key});

  @override
  ConsumerState<SongsPage> createState() => _SongsPageState();
}

class _SongsPageState extends ConsumerState<SongsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissionAsync = ref.watch(storagePermissionProvider);
    final scanState = ref.watch(scanNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('曲'),
        actions: [
          // 検索ボタン
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SearchPage(),
                ),
              );
            },
            tooltip: '検索',
          ),
          // スキャンボタン
          IconButton(
            icon: scanState.isScanning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: scanState.isScanning
                ? null
                : () async {
                    await ref.read(scanNotifierProvider.notifier).scanLibrary();
                  },
            tooltip: scanState.isScanning ? 'スキャン中...' : '音楽を再スキャン',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'すべて', icon: Icon(Icons.music_note)),
            Tab(text: 'お気に入り', icon: Icon(Icons.favorite)),
          ],
        ),
      ),
      body: permissionAsync.when(
        data: (hasPermission) {
          if (!hasPermission) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, size: 64),
                  const SizedBox(height: 16),
                  const Text('ストレージへのアクセス許可が必要です'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      final granted =
                          await PermissionUtils.requestStoragePermission();
                      if (granted) {
                        ref.invalidate(storagePermissionProvider);
                        ref.read(scanNotifierProvider.notifier).scanLibrary();
                      }
                    },
                    child: const Text('許可する'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildSongList(showOnlyFavorites: false),
              _buildSongList(showOnlyFavorites: true),
            ],
          );
        },
        loading: () => const LoadingIndicator(message: '権限を確認中...'),
        error: (error, stack) => ErrorView(
          message: '権限の確認に失敗しました',
          onRetry: () => ref.invalidate(storagePermissionProvider),
        ),
      ),
    );
  }

  Widget _buildSongList({required bool showOnlyFavorites}) {
    final songsAsync = ref.watch(allSongsProvider);

    return songsAsync.when(
      data: (allSongs) {
        if (allSongs.isEmpty) {
          return EmptyStateView(
            icon: Icons.music_note,
            title: '曲が見つかりません',
            message: '音楽をスキャンしてください',
            action: ElevatedButton.icon(
              onPressed: () async {
                await ref.read(scanNotifierProvider.notifier).scanLibrary();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('音楽をスキャン'),
            ),
          );
        }

        // フィルター適用
        final songs = showOnlyFavorites
            ? allSongs.where((song) => song.isFavorite).toList()
            : allSongs;

        if (songs.isEmpty && showOnlyFavorites) {
          return EmptyStateView(
            icon: Icons.favorite_border,
            title: 'お気に入りがありません',
            message: 'ハートアイコンをタップして\nお気に入りに追加してください',
            action: TextButton(
              onPressed: () => _tabController.animateTo(0),
              child: const Text('すべての曲を見る'),
            ),
          );
        }

        return ListView.builder(
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return SongListTile(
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
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
                }
              },
            );
          },
        );
      },
      loading: () => const LoadingIndicator(message: '曲を読み込み中...'),
      error: (error, stack) => ErrorView(
        message: '曲の読み込みに失敗しました',
        onRetry: () => ref.invalidate(allSongsProvider),
      ),
    );
  }
}
