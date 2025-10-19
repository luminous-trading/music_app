import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/song.dart';
import '../../../domain/entities/artist.dart';
import '../../../domain/entities/album.dart';
import '../../providers/song_provider.dart';
import '../../providers/artist_provider.dart';
import '../../providers/album_provider.dart';
import '../../providers/audio_player_provider.dart';
import '../../widgets/song/song_list_tile.dart';
import '../../widgets/common/album_art_widget.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state_view.dart';
import '../artists/artist_detail_page.dart';
import '../albums/album_detail_page.dart';

/// 検索ページ
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: '曲、アーティスト、アルバムを検索...',
            border: InputBorder.none,
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                : null,
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '曲'),
            Tab(text: 'アーティスト'),
            Tab(text: 'アルバム'),
          ],
        ),
      ),
      body: _searchQuery.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    '曲、アーティスト、アルバムを検索',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSongsTab(),
                _buildArtistsTab(),
                _buildAlbumsTab(),
              ],
            ),
    );
  }

  /// 曲タブ
  Widget _buildSongsTab() {
    final songsAsync = ref.watch(allSongsProvider);

    return songsAsync.when(
      data: (songs) {
        final filteredSongs = songs
            .where((song) =>
                song.title.toLowerCase().contains(_searchQuery) ||
                song.artist.toLowerCase().contains(_searchQuery) ||
                song.album.toLowerCase().contains(_searchQuery))
            .toList();

        if (filteredSongs.isEmpty) {
          return EmptyStateView(
            icon: Icons.music_off,
            title: '曲が見つかりません',
            message: '「$_searchQuery」に一致する曲がありません',
          );
        }

        return ListView.builder(
          itemCount: filteredSongs.length,
          itemBuilder: (context, index) {
            final song = filteredSongs[index];
            return SongListTile(
              song: song,
              onTap: () async {
                try {
                  await ref.read(audioPlayerActionsProvider).playSong(
                        song,
                        playlist: filteredSongs,
                        startIndex: index,
                      );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${song.title} を再生中')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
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
      loading: () => const LoadingIndicator(message: '検索中...'),
      error: (error, stack) => Center(child: Text('エラー: $error')),
    );
  }

  /// アーティストタブ
  Widget _buildArtistsTab() {
    final artistsAsync = ref.watch(allArtistsProvider);

    return artistsAsync.when(
      data: (artists) {
        final filteredArtists = artists
            .where((artist) => artist.name.toLowerCase().contains(_searchQuery))
            .toList();

        if (filteredArtists.isEmpty) {
          return EmptyStateView(
            icon: Icons.person_off,
            title: 'アーティストが見つかりません',
            message: '「$_searchQuery」に一致するアーティストがありません',
          );
        }

        return ListView.builder(
          itemCount: filteredArtists.length,
          itemBuilder: (context, index) {
            final artist = filteredArtists[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.person),
              ),
              title: Text(artist.name),
              subtitle: Text('${artist.songCount} 曲'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ArtistDetailPage(artist: artist),
                  ),
                );
              },
            );
          },
        );
      },
      loading: () => const LoadingIndicator(message: '検索中...'),
      error: (error, stack) => Center(child: Text('エラー: $error')),
    );
  }

  /// アルバムタブ
  Widget _buildAlbumsTab() {
    final albumsAsync = ref.watch(allAlbumsProvider);

    return albumsAsync.when(
      data: (albums) {
        final filteredAlbums = albums
            .where((album) =>
                album.name.toLowerCase().contains(_searchQuery) ||
                album.artist.toLowerCase().contains(_searchQuery))
            .toList();

        if (filteredAlbums.isEmpty) {
          return EmptyStateView(
            icon: Icons.album_outlined,
            title: 'アルバムが見つかりません',
            message: '「$_searchQuery」に一致するアルバムがありません',
          );
        }

        return ListView.builder(
          itemCount: filteredAlbums.length,
          itemBuilder: (context, index) {
            final album = filteredAlbums[index];
            return ListTile(
              leading: AlbumArtWidget(
                albumArtUri: album.albumArtUri,
                size: 48,
              ),
              title: Text(album.name),
              subtitle: Text('${album.artist} • ${album.songCount} 曲'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AlbumDetailPage(album: album),
                  ),
                );
              },
            );
          },
        );
      },
      loading: () => const LoadingIndicator(message: '検索中...'),
      error: (error, stack) => Center(child: Text('エラー: $error')),
    );
  }
}
