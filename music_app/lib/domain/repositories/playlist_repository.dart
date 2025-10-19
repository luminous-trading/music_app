import '../entities/playlist.dart';

/// プレイリストに関するデータアクセスのインターフェース
abstract class PlaylistRepository {
  /// すべてのプレイリストを取得
  Future<List<Playlist>> getAllPlaylists();

  /// IDでプレイリストを取得
  Future<Playlist?> getPlaylistById(int id);

  /// プレイリストを作成
  Future<int> createPlaylist(String name, {String? description});

  /// プレイリストを更新
  Future<void> updatePlaylist(Playlist playlist);

  /// プレイリストを削除
  Future<void> deletePlaylist(int id);

  /// プレイリストに曲を追加
  Future<void> addSongToPlaylist(int playlistId, int songId);

  /// プレイリストから曲を削除
  Future<void> removeSongFromPlaylist(int playlistId, int songId);

  /// プレイリスト内の曲順を変更
  Future<void> reorderPlaylistSongs(int playlistId, int oldIndex, int newIndex);

  /// プレイリスト内の曲IDリストを取得
  Future<List<int>> getPlaylistSongIds(int playlistId);
}
