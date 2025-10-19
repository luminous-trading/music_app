/// データベースのテーブル名とカラム名の定数
class DbConstants {
  // テーブル名
  static const String tableSongs = 'songs';
  static const String tablePlaylists = 'playlists';
  static const String tablePlaylistSongs = 'playlist_songs';
  static const String tableLyrics = 'lyrics';
  static const String tableSearchHistory = 'search_history';
  static const String tableAppSettings = 'app_settings';

  // songs テーブルのカラム
  static const String columnId = 'id';
  static const String columnAudioId = 'audio_id';
  static const String columnTitle = 'title';
  static const String columnArtist = 'artist';
  static const String columnAlbum = 'album';
  static const String columnDuration = 'duration';
  static const String columnFilePath = 'file_path';
  static const String columnAlbumArtUri = 'album_art_uri';
  static const String columnYear = 'year';
  static const String columnTrackNumber = 'track_number';
  static const String columnIsFavorite = 'is_favorite';
  static const String columnPlayCount = 'play_count';
  static const String columnLastPlayedAt = 'last_played_at';
  static const String columnAddedAt = 'added_at';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // playlists テーブルのカラム
  static const String columnName = 'name';
  static const String columnDescription = 'description';
  static const String columnCoverImagePath = 'cover_image_path';

  // playlist_songs テーブルのカラム
  static const String columnPlaylistId = 'playlist_id';
  static const String columnSongId = 'song_id';
  static const String columnPosition = 'position';

  // lyrics テーブルのカラム
  static const String columnContent = 'content';
  static const String columnIsTimestamped = 'is_timestamped';
  static const String columnSource = 'source';

  // search_history テーブルのカラム
  static const String columnQuery = 'query';
  static const String columnSearchedAt = 'searched_at';

  // app_settings テーブルのカラム
  static const String columnKey = 'key';
  static const String columnValue = 'value';
}
