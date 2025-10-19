import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/entities/playlist.dart';
import '../../providers/song_provider.dart';
import '../../providers/playlist_provider.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_state_view.dart';
import '../../widgets/common/album_art_widget.dart';

/// プレイリストに曲を追加する画面
class AddSongsToPlaylistPage extends ConsumerStatefulWidget {
  final Playlist playlist;

  const AddSongsToPlaylistPage({
    super.key,
    required this.playlist,
  });

  @override
  ConsumerState<AddSongsToPlaylistPage> createState() =>
      _AddSongsToPlaylistPageState();
}

class _AddSongsToPlaylistPageState
    extends ConsumerState<AddSongsToPlaylistPage> {
  final Set<int> _selectedSongIds = {};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final allSongsAsync = ref.watch(allSongsProvider);
    final playlistSongsAsync =
        ref.watch(playlistSongsProvider(widget.playlist.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('曲を追加 - ${widget.playlist.name}'),
        actions: [
          if (_selectedSongIds.isNotEmpty)
            TextButton(
              onPressed: () => _addSelectedSongs(),
              child: Text('追加 (${_selectedSongIds.length})'),
            ),
        ],
      ),
      body: Column(
        children: [
          // 検索バー
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: '曲を検索...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          // 曲リスト
          Expanded(
            child: allSongsAsync.when(
              data: (allSongs) {
                return playlistSongsAsync.when(
                  data: (playlistSongs) {
                    // プレイリストに既に追加されている曲を除外
                    final playlistSongIds =
                        playlistSongs.map((s) => s.id).toSet();
                    final availableSongs = allSongs
                        .where((song) => !playlistSongIds.contains(song.id))
                        .where((song) =>
                            _searchQuery.isEmpty ||
                            song.title.toLowerCase().contains(_searchQuery) ||
                            song.artist.toLowerCase().contains(_searchQuery) ||
                            song.album.toLowerCase().contains(_searchQuery))
                        .toList();

                    if (availableSongs.isEmpty) {
                      return EmptyStateView(
                        icon: _searchQuery.isEmpty
                            ? Icons.check_circle
                            : Icons.search_off,
                        title:
                            _searchQuery.isEmpty ? 'すべての曲が追加済みです' : '曲が見つかりません',
                        message: _searchQuery.isEmpty
                            ? 'このプレイリストには全ての曲が追加されています'
                            : '検索条件に一致する曲がありません',
                      );
                    }

                    return ListView.builder(
                      itemCount: availableSongs.length,
                      itemBuilder: (context, index) {
                        final song = availableSongs[index];
                        final isSelected = _selectedSongIds.contains(song.id);

                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (selected) {
                            setState(() {
                              if (selected == true) {
                                _selectedSongIds.add(song.id);
                              } else {
                                _selectedSongIds.remove(song.id);
                              }
                            });
                          },
                          secondary: AlbumArtWidget(
                            albumArtUri: song.albumArtUri,
                            size: 48,
                          ),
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
                        );
                      },
                    );
                  },
                  loading: () =>
                      const LoadingIndicator(message: 'プレイリストを確認中...'),
                  error: (error, stack) => ErrorView(
                    message: error.toString(),
                    onRetry: () {
                      ref.invalidate(playlistSongsProvider(widget.playlist.id));
                    },
                  ),
                );
              },
              loading: () => const LoadingIndicator(message: '曲を読み込み中...'),
              error: (error, stack) => ErrorView(
                message: error.toString(),
                onRetry: () {
                  ref.invalidate(allSongsProvider);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedSongIds.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _addSelectedSongs(),
              icon: const Icon(Icons.add),
              label: Text('${_selectedSongIds.length}曲を追加'),
            )
          : null,
    );
  }

  /// 選択した曲をプレイリストに追加
  Future<void> _addSelectedSongs() async {
    if (_selectedSongIds.isEmpty) return;

    final addSongAction = ref.read(addSongToPlaylistActionProvider);
    int successCount = 0;

    for (final songId in _selectedSongIds) {
      final success = await addSongAction(widget.playlist.id, songId);
      if (success) successCount++;
    }

    if (mounted) {
      if (successCount == _selectedSongIds.length) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$successCount曲を追加しました')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successCount/${_selectedSongIds.length}曲を追加しました'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
