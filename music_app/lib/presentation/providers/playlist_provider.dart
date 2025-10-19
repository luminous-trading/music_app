import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/playlist/get_all_playlists_usecase.dart';
import '../../domain/usecases/song/get_all_songs_usecase.dart';
import 'repository_providers.dart';

// ======= ユースケース Providers =======

final getAllPlaylistsUseCaseProvider = Provider<GetAllPlaylistsUseCase>((ref) {
  return GetAllPlaylistsUseCase(ref.watch(playlistRepositoryProvider));
});

// ======= データ Providers =======

/// 全プレイリスト一覧
final allPlaylistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final useCase = ref.watch(getAllPlaylistsUseCaseProvider);
  return await useCase();
});

/// 特定のプレイリストの曲一覧
final playlistSongsProvider =
    FutureProvider.family<List<Song>, int>((ref, playlistId) async {
  final playlistRepo = ref.watch(playlistRepositoryProvider);
  final songRepo = ref.watch(songRepositoryProvider);

  // プレイリストの曲IDを取得
  final songIds = await playlistRepo.getPlaylistSongIds(playlistId);

  // 曲IDから曲情報を取得
  final List<Song> songs = [];
  for (final songId in songIds) {
    final song = await songRepo.getSongById(songId);
    if (song != null) {
      songs.add(song);
    }
  }

  return songs;
});

// ======= アクション Providers =======

/// プレイリスト作成アクション
final createPlaylistActionProvider =
    Provider<Future<int?> Function(String, String?)>((ref) {
  return (String name, String? description) async {
    try {
      final repo = ref.read(playlistRepositoryProvider);
      final id = await repo.createPlaylist(name, description: description);

      // プレイリスト一覧を更新
      ref.invalidate(allPlaylistsProvider);
      return id;
    } catch (e) {
      return null;
    }
  };
});

/// プレイリスト削除アクション
final deletePlaylistActionProvider =
    Provider<Future<bool> Function(int)>((ref) {
  return (int playlistId) async {
    try {
      final repo = ref.read(playlistRepositoryProvider);
      await repo.deletePlaylist(playlistId);

      // プレイリスト一覧を更新
      ref.invalidate(allPlaylistsProvider);
      return true;
    } catch (e) {
      return false;
    }
  };
});

/// プレイリストに曲を追加するアクション
final addSongToPlaylistActionProvider =
    Provider<Future<bool> Function(int, int)>((ref) {
  return (int playlistId, int songId) async {
    try {
      final repo = ref.read(playlistRepositoryProvider);
      await repo.addSongToPlaylist(playlistId, songId);

      // プレイリストの曲一覧を更新
      ref.invalidate(playlistSongsProvider(playlistId));
      ref.invalidate(allPlaylistsProvider);
      return true;
    } catch (e) {
      return false;
    }
  };
});

/// プレイリストから曲を削除するアクション
final removeSongFromPlaylistActionProvider =
    Provider<Future<bool> Function(int, int)>((ref) {
  return (int playlistId, int songId) async {
    try {
      final repo = ref.read(playlistRepositoryProvider);
      await repo.removeSongFromPlaylist(playlistId, songId);

      // プレイリストの曲一覧を更新
      ref.invalidate(playlistSongsProvider(playlistId));
      ref.invalidate(allPlaylistsProvider);
      return true;
    } catch (e) {
      return false;
    }
  };
});

/// プレイリストの曲順を並び替えるアクション
final reorderPlaylistSongsActionProvider =
    Provider<Future<bool> Function(int, int, int)>((ref) {
  return (int playlistId, int oldIndex, int newIndex) async {
    try {
      final repo = ref.read(playlistRepositoryProvider);
      await repo.reorderPlaylistSongs(playlistId, oldIndex, newIndex);

      // プレイリストの曲一覧を更新
      ref.invalidate(playlistSongsProvider(playlistId));
      return true;
    } catch (e) {
      return false;
    }
  };
});
