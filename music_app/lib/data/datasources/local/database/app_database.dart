import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/db_constants.dart';

/// アプリケーションのデータベース管理クラス
class AppDatabase {
  static Database? _database;

  /// データベースインスタンスを取得
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// データベースを初期化
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// データベースを作成
  Future<void> _onCreate(Database db, int version) async {
    // songs テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tableSongs} (
        ${DbConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.columnAudioId} INTEGER UNIQUE NOT NULL,
        ${DbConstants.columnTitle} TEXT NOT NULL,
        ${DbConstants.columnArtist} TEXT NOT NULL,
        ${DbConstants.columnAlbum} TEXT NOT NULL,
        ${DbConstants.columnDuration} INTEGER NOT NULL,
        ${DbConstants.columnFilePath} TEXT NOT NULL UNIQUE,
        ${DbConstants.columnAlbumArtUri} TEXT,
        ${DbConstants.columnYear} INTEGER,
        ${DbConstants.columnTrackNumber} INTEGER,
        ${DbConstants.columnIsFavorite} INTEGER DEFAULT 0,
        ${DbConstants.columnPlayCount} INTEGER DEFAULT 0,
        ${DbConstants.columnLastPlayedAt} INTEGER,
        ${DbConstants.columnAddedAt} INTEGER NOT NULL,
        ${DbConstants.columnCreatedAt} INTEGER NOT NULL,
        ${DbConstants.columnUpdatedAt} INTEGER NOT NULL
      )
    ''');

    // インデックス作成
    await db.execute('''
      CREATE INDEX idx_songs_title ON ${DbConstants.tableSongs}(${DbConstants.columnTitle})
    ''');
    await db.execute('''
      CREATE INDEX idx_songs_artist ON ${DbConstants.tableSongs}(${DbConstants.columnArtist})
    ''');
    await db.execute('''
      CREATE INDEX idx_songs_album ON ${DbConstants.tableSongs}(${DbConstants.columnAlbum})
    ''');
    await db.execute('''
      CREATE INDEX idx_songs_is_favorite ON ${DbConstants.tableSongs}(${DbConstants.columnIsFavorite})
    ''');

    // playlists テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tablePlaylists} (
        ${DbConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.columnName} TEXT NOT NULL,
        ${DbConstants.columnDescription} TEXT,
        ${DbConstants.columnCoverImagePath} TEXT,
        ${DbConstants.columnCreatedAt} INTEGER NOT NULL,
        ${DbConstants.columnUpdatedAt} INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_playlists_name ON ${DbConstants.tablePlaylists}(${DbConstants.columnName})
    ''');

    // playlist_songs テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tablePlaylistSongs} (
        ${DbConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.columnPlaylistId} INTEGER NOT NULL,
        ${DbConstants.columnSongId} INTEGER NOT NULL,
        ${DbConstants.columnPosition} INTEGER NOT NULL,
        ${DbConstants.columnAddedAt} INTEGER NOT NULL,
        FOREIGN KEY (${DbConstants.columnPlaylistId}) REFERENCES ${DbConstants.tablePlaylists}(${DbConstants.columnId}) ON DELETE CASCADE,
        FOREIGN KEY (${DbConstants.columnSongId}) REFERENCES ${DbConstants.tableSongs}(${DbConstants.columnId}) ON DELETE CASCADE,
        UNIQUE(${DbConstants.columnPlaylistId}, ${DbConstants.columnSongId})
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_playlist_songs_playlist_id ON ${DbConstants.tablePlaylistSongs}(${DbConstants.columnPlaylistId})
    ''');
    await db.execute('''
      CREATE INDEX idx_playlist_songs_song_id ON ${DbConstants.tablePlaylistSongs}(${DbConstants.columnSongId})
    ''');
    await db.execute('''
      CREATE INDEX idx_playlist_songs_position ON ${DbConstants.tablePlaylistSongs}(${DbConstants.columnPlaylistId}, ${DbConstants.columnPosition})
    ''');

    // lyrics テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tableLyrics} (
        ${DbConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.columnSongId} INTEGER NOT NULL UNIQUE,
        ${DbConstants.columnContent} TEXT NOT NULL,
        ${DbConstants.columnIsTimestamped} INTEGER DEFAULT 0,
        ${DbConstants.columnSource} TEXT,
        ${DbConstants.columnCreatedAt} INTEGER NOT NULL,
        ${DbConstants.columnUpdatedAt} INTEGER NOT NULL,
        FOREIGN KEY (${DbConstants.columnSongId}) REFERENCES ${DbConstants.tableSongs}(${DbConstants.columnId}) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_lyrics_song_id ON ${DbConstants.tableLyrics}(${DbConstants.columnSongId})
    ''');

    // search_history テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tableSearchHistory} (
        ${DbConstants.columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.columnQuery} TEXT NOT NULL,
        ${DbConstants.columnSearchedAt} INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_search_history_searched_at ON ${DbConstants.tableSearchHistory}(${DbConstants.columnSearchedAt} DESC)
    ''');

    // app_settings テーブル
    await db.execute('''
      CREATE TABLE ${DbConstants.tableAppSettings} (
        ${DbConstants.columnKey} TEXT PRIMARY KEY,
        ${DbConstants.columnValue} TEXT NOT NULL,
        ${DbConstants.columnUpdatedAt} INTEGER NOT NULL
      )
    ''');
  }

  /// データベースをアップグレード
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 将来的なスキーマ変更時の処理
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE ...');
    // }
  }

  /// データベースを閉じる
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
