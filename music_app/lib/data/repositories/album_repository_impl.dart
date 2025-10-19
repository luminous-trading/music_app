import 'dart:async';
import '../../domain/entities/album.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/album_repository.dart';
import '../../core/constants/db_constants.dart';
import '../datasources/local/database/app_database.dart';
import '../models/song_model.dart';

/// アルバムリポジトリの実装
class AlbumRepositoryImpl implements AlbumRepository {
  final AppDatabase _database;

  AlbumRepositoryImpl(this._database);

  @override
  Future<List<Album>> getAllAlbums(
      {String? sortBy, bool ascending = true}) async {
    final db = await _database.database;

    String orderByClause = 'name ASC';
    if (sortBy != null) {
      final direction = ascending ? 'ASC' : 'DESC';
      orderByClause = '$sortBy $direction';
    }

    // アルバムごとに曲数とアーティスト名を集計
    // 複数アーティストがいる場合は「Various Artists」として表示
    final result = await db.rawQuery('''
      SELECT 
        ${DbConstants.columnAlbum} as name,
        CASE 
          WHEN COUNT(DISTINCT ${DbConstants.columnArtist}) > 1 THEN 'Various Artists'
          ELSE MAX(${DbConstants.columnArtist})
        END as artist,
        COUNT(*) as song_count,
        MIN(${DbConstants.columnYear}) as year,
        MIN(${DbConstants.columnAlbumArtUri}) as album_art_uri
      FROM ${DbConstants.tableSongs}
      GROUP BY ${DbConstants.columnAlbum}
      ORDER BY $orderByClause
    ''');

    return result.map((map) {
      return Album(
        name: map['name'] as String,
        artist: map['artist'] as String,
        songCount: map['song_count'] as int,
        year: map['year'] as int?,
        albumArtUri: map['album_art_uri'] as String?,
      );
    }).toList();
  }

  @override
  Future<List<Album>> searchAlbums(String query) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        ${DbConstants.columnAlbum} as name,
        CASE 
          WHEN COUNT(DISTINCT ${DbConstants.columnArtist}) > 1 THEN 'Various Artists'
          ELSE MAX(${DbConstants.columnArtist})
        END as artist,
        COUNT(*) as song_count,
        MIN(${DbConstants.columnYear}) as year,
        MIN(${DbConstants.columnAlbumArtUri}) as album_art_uri
      FROM ${DbConstants.tableSongs}
      WHERE ${DbConstants.columnAlbum} LIKE ? OR ${DbConstants.columnArtist} LIKE ?
      GROUP BY ${DbConstants.columnAlbum}
      ORDER BY name ASC
    ''', ['%$query%', '%$query%']);

    return result.map((map) {
      return Album(
        name: map['name'] as String,
        artist: map['artist'] as String,
        songCount: map['song_count'] as int,
        year: map['year'] as int?,
        albumArtUri: map['album_art_uri'] as String?,
      );
    }).toList();
  }

  @override
  Future<List<Album>> getAlbumsByArtist(String artist) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        ${DbConstants.columnAlbum} as name,
        MAX(${DbConstants.columnArtist}) as artist,
        COUNT(*) as song_count,
        MIN(${DbConstants.columnYear}) as year,
        MIN(${DbConstants.columnAlbumArtUri}) as album_art_uri
      FROM ${DbConstants.tableSongs}
      WHERE ${DbConstants.columnArtist} = ?
      GROUP BY ${DbConstants.columnAlbum}
      ORDER BY name ASC
    ''', [artist]);

    return result.map((map) {
      return Album(
        name: map['name'] as String,
        artist: map['artist'] as String,
        songCount: map['song_count'] as int,
        year: map['year'] as int?,
        albumArtUri: map['album_art_uri'] as String?,
      );
    }).toList();
  }

  @override
  Future<List<Song>> getSongsByAlbum(String albumName) async {
    final db = await _database.database;

    // トラック番号がある場合はそれでソート、ない場合はタイトルでソート
    // NULLは最後に配置
    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnAlbum} = ?',
      whereArgs: [albumName],
      orderBy:
          'CASE WHEN ${DbConstants.columnTrackNumber} IS NULL THEN 1 ELSE 0 END, '
          '${DbConstants.columnTrackNumber} ASC, '
          '${DbConstants.columnTitle} ASC',
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }
}
