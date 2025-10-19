import 'dart:async';
import 'package:on_audio_query/on_audio_query.dart' as query;
import 'package:sqflite/sqflite.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/song_repository.dart';
import '../../core/constants/db_constants.dart';
import '../datasources/local/database/app_database.dart';
import '../models/song_model.dart';
import '../../core/utils/metadata_utils.dart';

/// 曲リポジトリの実装
class SongRepositoryImpl implements SongRepository {
  final AppDatabase _database;
  final query.OnAudioQuery _audioQuery;

  SongRepositoryImpl(this._database, this._audioQuery);

  @override
  Future<List<Song>> getAllSongs(
      {String? sortBy, bool ascending = true}) async {
    final db = await _database.database;
    final orderBy = _buildOrderBy(sortBy, ascending);

    final maps = await db.query(
      DbConstants.tableSongs,
      orderBy: orderBy,
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }

  @override
  Future<Song?> getSongById(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return SongModel.fromMap(maps.first).toEntity();
  }

  @override
  Future<Song?> getSongByFilePath(String filePath) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnFilePath} = ?',
      whereArgs: [filePath],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return SongModel.fromMap(maps.first).toEntity();
  }

  @override
  Future<Song?> getSongByAudioId(int audioId) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnAudioId} = ?',
      whereArgs: [audioId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return SongModel.fromMap(maps.first).toEntity();
  }

  @override
  Future<List<Song>> searchSongs(String query) async {
    final db = await _database.database;
    final searchPattern = '%$query%';

    final maps = await db.query(
      DbConstants.tableSongs,
      where: '''
        ${DbConstants.columnTitle} LIKE ? OR 
        ${DbConstants.columnArtist} LIKE ? OR 
        ${DbConstants.columnAlbum} LIKE ?
      ''',
      whereArgs: [searchPattern, searchPattern, searchPattern],
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }

  @override
  Future<List<Song>> getSongsByArtist(String artist) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnArtist} = ?',
      whereArgs: [artist],
      orderBy: '${DbConstants.columnAlbum} ASC, '
          'CASE WHEN ${DbConstants.columnTrackNumber} IS NULL THEN 1 ELSE 0 END, '
          '${DbConstants.columnTrackNumber} ASC, '
          '${DbConstants.columnTitle} ASC',
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }

  @override
  Future<List<Song>> getSongsByAlbum(String album) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnAlbum} = ?',
      whereArgs: [album],
      orderBy:
          'CASE WHEN ${DbConstants.columnTrackNumber} IS NULL THEN 1 ELSE 0 END, '
          '${DbConstants.columnTrackNumber} ASC, '
          '${DbConstants.columnTitle} ASC',
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }

  @override
  Future<void> updateSong(Song song) async {
    final db = await _database.database;
    final model = SongModel.fromEntity(song);

    await db.update(
      DbConstants.tableSongs,
      model.toMap(),
      where: '${DbConstants.columnId} = ?',
      whereArgs: [song.id],
    );
  }

  @override
  Future<void> toggleFavorite(int songId) async {
    final db = await _database.database;

    final song = await getSongById(songId);
    if (song == null) return;

    final newFavoriteValue = song.isFavorite ? 0 : 1;
    await db.update(
      DbConstants.tableSongs,
      {
        DbConstants.columnIsFavorite: newFavoriteValue,
        DbConstants.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${DbConstants.columnId} = ?',
      whereArgs: [songId],
    );
  }

  @override
  Future<List<Song>> getFavoriteSongs() async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnIsFavorite} = ?',
      whereArgs: [1],
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }

  @override
  Future<void> scanMusicLibrary() async {
    // 権限チェック
    final hasPermission = await _audioQuery.checkAndRequest();
    if (!hasPermission) {
      throw Exception('ストレージ権限が許可されていません');
    }

    // 音楽ファイルをクエリ
    final audioList = await _audioQuery.querySongs(
      sortType: query.SongSortType.TITLE,
      orderType: query.OrderType.ASC_OR_SMALLER,
      uriType: query.UriType.EXTERNAL,
      ignoreCase: true,
    );

    print('検出された音楽ファイル数: ${audioList.length}');

    if (audioList.isEmpty) {
      print('音楽ファイルが見つかりませんでした');
      return;
    }

    final db = await _database.database;

    // バッチ処理でデータベースに保存
    await db.transaction((txn) async {
      for (final audio in audioList) {
        try {
          // 既存の曲をチェック（ファイルパスで判定）
          final existing = await txn.query(
            DbConstants.tableSongs,
            where: '${DbConstants.columnFilePath} = ?',
            whereArgs: [audio.data],
            limit: 1,
          );

          if (existing.isEmpty) {
            // ファイルパスまたはURIを取得
            // Android 10以降はuri、それ以前はdataを使用
            String filePath = audio.uri ?? audio.data;

            // アルバムアートURIを取得（実ファイルパスを保存）
            String? albumArtUri = await MetadataUtils.getAlbumArtUri(audio.id);

            // 新規曲として追加
            final songModel = SongModel(
              id: null,
              audioId: audio.id,
              title: audio.title,
              artist: audio.artist ?? 'Unknown Artist',
              album: audio.album ?? 'Unknown Album',
              duration: audio.duration ?? 0,
              filePath: filePath,
              albumArtUri: albumArtUri, // audio IDを保存
              year: null, // AudioModelにはyearプロパティがない
              trackNumber: audio.track, // int?型で直接取得可能
              isFavorite: 0,
              playCount: 0,
              lastPlayedAt: null,
              addedAt: audio.dateAdded != null
                  ? audio.dateAdded! * 1000
                  : DateTime.now().millisecondsSinceEpoch,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
            );

            await txn.insert(
              DbConstants.tableSongs,
              songModel.toMap(),
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );

            print('追加: ${audio.title}, AudioID: ${audio.id}, URI: $filePath');
          } else {
            // 既存の曲をスキップ
            print('スキップ（既存）: ${audio.title}');
          }
        } catch (e) {
          print('曲の追加に失敗: ${audio.title}, エラー: $e');
        }
      }
    });

    print('スキャン完了');
  }

  @override
  Future<void> updatePlayCount(int songId) async {
    final db = await _database.database;

    await db.rawUpdate('''
      UPDATE ${DbConstants.tableSongs} 
      SET ${DbConstants.columnPlayCount} = ${DbConstants.columnPlayCount} + 1,
          ${DbConstants.columnUpdatedAt} = ?
      WHERE ${DbConstants.columnId} = ?
    ''', [DateTime.now().millisecondsSinceEpoch, songId]);
  }

  @override
  Future<void> updateLastPlayedAt(int songId, DateTime dateTime) async {
    final db = await _database.database;

    await db.update(
      DbConstants.tableSongs,
      {
        DbConstants.columnLastPlayedAt: dateTime.millisecondsSinceEpoch,
        DbConstants.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${DbConstants.columnId} = ?',
      whereArgs: [songId],
    );
  }

  String? _buildOrderBy(String? sortBy, bool ascending) {
    if (sortBy == null) return null;

    final order = ascending ? 'ASC' : 'DESC';
    return '$sortBy $order';
  }
}
