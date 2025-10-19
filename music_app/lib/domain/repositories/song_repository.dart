import '../entities/song.dart';

/// 曲に関するデータアクセスのインターフェース
abstract class SongRepository {
  /// すべての曲を取得
  Future<List<Song>> getAllSongs({String? sortBy, bool ascending = true});

  /// IDで曲を取得
  Future<Song?> getSongById(int id);

  /// 曲を検索
  Future<List<Song>> searchSongs(String query);

  /// アーティスト別に曲を取得
  Future<List<Song>> getSongsByArtist(String artist);

  /// アルバム別に曲を取得
  Future<List<Song>> getSongsByAlbum(String album);

  /// 曲を更新
  Future<void> updateSong(Song song);

  /// お気に入りを切り替え
  Future<void> toggleFavorite(int songId);

  /// お気に入りの曲を取得
  Future<List<Song>> getFavoriteSongs();

  /// 音楽ライブラリをスキャン
  Future<void> scanMusicLibrary();

  /// 再生回数を更新
  Future<void> updatePlayCount(int songId);

  /// 最終再生日時を更新
  Future<void> updateLastPlayedAt(int songId, DateTime dateTime);

  /// ファイルパスで曲を取得（バックアップ復元用）
  Future<Song?> getSongByFilePath(String filePath);

  /// audioIdで曲を取得（バックアップ復元のフォールバック用）
  Future<Song?> getSongByAudioId(int audioId);
}
